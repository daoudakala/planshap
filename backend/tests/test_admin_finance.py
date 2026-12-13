"""
Administration financière (/admin/finance) et vue d'ensemble (/admin/stats/overview) :
moyens de retrait, traitement des retraits, règles de commission, ajustements, remboursements
(commande, événement annulé, paiement tardif sans place), finances d'un organisateur vues
par l'admin. Les ventes viennent de vraies commandes payées (webhook simulé).
"""

import uuid
from datetime import timedelta

from httpx import AsyncClient
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import PayoutMethodStatus, TicketStatus, UserRole
from app.modules.audit.models import AuditLog
from app.modules.payments.providers.mock import MockProvider
from app.modules.ticketing.models import Order, Ticket
from tests import factories
from tests.helpers import bearer, error_code, register_user
from tests.purchases import WEBHOOK_URL, buy

PRICE = 50_000
PHONE = "+2250701020304"


async def _admin(client: AsyncClient, db: AsyncSession) -> dict:
    tokens = await register_user(client, full_name="Admin Finance")
    await factories.make_admin(db, tokens["user"]["id"], role=UserRole.ADMIN)
    return bearer(tokens)


async def _setup(client: AsyncClient, db: AsyncSession, *, price: int = PRICE) -> dict:
    """Admin, organisateur vendeur (propriétaire), événement à venir, catégorie de billets."""
    admin = await _admin(client, db)
    owner = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    city = await factories.create_city(db)
    event = await factories.create_event(db, organizer=organizer, city=city)
    ticket_type = await factories.create_ticket_type(db, event, price=price)
    return {
        "admin": admin,
        "owner": bearer(owner),
        "organizer": organizer,
        "event": event,
        "ticket_type": ticket_type,
        "business": f"/business/organizers/{organizer.id}/finance",
        "admin_org": f"/admin/finance/organizers/{organizer.id}",
    }


async def _sell(client: AsyncClient, ctx: dict, quantity: int = 2) -> dict:
    buyer = bearer(await register_user(client))
    return await buy(client, buyer, ctx["event"], ctx["ticket_type"], quantity)


async def _balance(client: AsyncClient, ctx: dict) -> dict:
    response = await client.get(f"{ctx['admin_org']}/balance", headers=ctx["admin"])
    assert response.status_code == 200, response.text
    return response.json()


async def _funded(client: AsyncClient, db: AsyncSession) -> dict:
    """Ventes libérées (événement terminé) et moyen de retrait vérifié."""
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=2)
    await factories.end_event(db, ctx["event"], hours_ago=settings.FUNDS_HOLD_HOURS + 1)
    ctx["method"] = await factories.create_payout_method(db, ctx["organizer"])
    return ctx


async def _request_withdrawal(client: AsyncClient, ctx: dict, amount: int | None = None) -> dict:
    response = await client.post(
        f"{ctx['business']}/withdrawals",
        json={"amount": amount or settings.MIN_WITHDRAWAL_AMOUNT, "payout_method_id": str(ctx["method"].id)},
        headers=ctx["owner"],
    )
    assert response.status_code == 201, response.text
    return response.json()


async def _process(client: AsyncClient, ctx: dict, withdrawal_id: str, **body):  # noqa: ANN202
    return await client.post(
        f"/admin/finance/withdrawals/{withdrawal_id}/process", json=body, headers=ctx["admin"]
    )


# ----------------------------------------------------------------------
# Accès et audit
# ----------------------------------------------------------------------

async def test_finance_admin_is_reserved_to_admins_and_audited(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _funded(client, db)
    for url in (
        "/admin/finance/withdrawals",
        "/admin/finance/payout-methods",
        "/admin/finance/commission-rules",
        f"{ctx['admin_org']}/balance",
        "/admin/stats/overview",
    ):
        response = await client.get(url, headers=ctx["owner"])
        assert response.status_code == 403, url
        assert error_code(response) == "insufficient_role", url

    withdrawal = await _request_withdrawal(client, ctx)
    started = await _process(client, ctx, withdrawal["id"], action="start")
    assert started.status_code == 200, started.text

    logs = list(
        await db.scalars(
            select(AuditLog).where(AuditLog.action == "POST /admin/finance/withdrawals/{withdrawal_id}/process")
        )
    )
    assert [log.outcome for log in logs] == ["success"]


# ----------------------------------------------------------------------
# Moyens de retrait
# ----------------------------------------------------------------------

async def test_payout_method_verification_queue(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    created = await client.post(
        f"{ctx['business']}/payout-methods",
        json={"type": "mobile_money", "provider_name": "Wave", "account_holder": "Awa Koné", "phone": PHONE},
        headers=ctx["owner"],
    )
    assert created.status_code == 201, created.text
    method_id = created.json()["id"]

    # File par défaut : moyens à vérifier, coordonnées complètes pour l'admin
    queue = (await client.get("/admin/finance/payout-methods", headers=ctx["admin"])).json()
    item = next(m for m in queue["items"] if m["id"] == method_id)
    assert (item["phone"], item["organizer_name"], item["status"]) == (PHONE, ctx["organizer"].name, "pending_verification")
    assert "0701020304" not in (await client.get(f"{ctx['business']}/payout-methods", headers=ctx["owner"])).text

    verified = await client.post(f"/admin/finance/payout-methods/{method_id}/verify", headers=ctx["admin"])
    assert verified.status_code == 200, verified.text
    assert verified.json()["status"] == "verified"
    assert verified.json()["verified_at"] is not None
    assert "0701020304" not in verified.text

    queue = (await client.get("/admin/finance/payout-methods", headers=ctx["admin"])).json()
    assert method_id not in {m["id"] for m in queue["items"]}
    done = (
        await client.get("/admin/finance/payout-methods", params={"status_filter": "verified"}, headers=ctx["admin"])
    ).json()
    assert method_id in {m["id"] for m in done["items"]}

    unknown = await client.post(f"/admin/finance/payout-methods/{uuid.uuid4()}/verify", headers=ctx["admin"])
    assert unknown.status_code == 404


async def test_disabled_payout_method_cannot_be_used_or_reverified(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _funded(client, db)
    method_id = str(ctx["method"].id)

    disabled = await client.post(f"/admin/finance/payout-methods/{method_id}/disable", headers=ctx["admin"])
    assert disabled.status_code == 200, disabled.text
    assert (disabled.json()["status"], disabled.json()["is_default"]) == ("disabled", False)
    assert (await client.get(f"{ctx['business']}/payout-methods", headers=ctx["owner"])).json() == []

    refused = await client.post(
        f"{ctx['business']}/withdrawals",
        json={"amount": settings.MIN_WITHDRAWAL_AMOUNT, "payout_method_id": method_id},
        headers=ctx["owner"],
    )
    assert error_code(refused) == "method_not_verified"

    reverify = await client.post(f"/admin/finance/payout-methods/{method_id}/verify", headers=ctx["admin"])
    assert error_code(reverify) == "method_disabled"
    await db.refresh(ctx["method"])
    assert ctx["method"].status == PayoutMethodStatus.DISABLED


# ----------------------------------------------------------------------
# Retraits
# ----------------------------------------------------------------------

async def test_withdrawal_queue_oldest_first_with_full_details(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _funded(client, db)
    first = await _request_withdrawal(client, ctx)
    second = await _request_withdrawal(client, ctx)

    queue = (
        await client.get("/admin/finance/withdrawals", params={"organizer_id": str(ctx["organizer"].id)}, headers=ctx["admin"])
    ).json()
    assert [w["id"] for w in queue["items"]] == [first["id"], second["id"]]
    item = queue["items"][0]
    assert item["payout_details"]["phone"] == PHONE  # coordonnées complètes pour effectuer le transfert
    assert item["organizer_name"] == ctx["organizer"].name
    assert item["requested_by_name"]

    await _process(client, ctx, first["id"], action="complete", external_reference="WAVE-123456")
    pending = (
        await client.get("/admin/finance/withdrawals", params={"organizer_id": str(ctx["organizer"].id)}, headers=ctx["admin"])
    ).json()
    assert [w["id"] for w in pending["items"]] == [second["id"]]
    completed = (
        await client.get(
            "/admin/finance/withdrawals",
            params={"organizer_id": str(ctx["organizer"].id), "status_filter": "completed"},
            headers=ctx["admin"],
        )
    ).json()
    assert [w["id"] for w in completed["items"]] == [first["id"]]


async def test_withdrawal_start_then_complete(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _funded(client, db)
    available = (await _balance(client, ctx))["available"]
    amount = settings.MIN_WITHDRAWAL_AMOUNT
    withdrawal = await _request_withdrawal(client, ctx, amount)

    started = await _process(client, ctx, withdrawal["id"], action="start")
    assert started.json()["status"] == "processing"
    assert started.json()["processing_at"] is not None
    assert error_code(await _process(client, ctx, withdrawal["id"], action="start")) == "invalid_status"
    cancel = await _process(client, ctx, withdrawal["id"], action="cancel", reason="Erreur de saisie")
    assert error_code(cancel) == "invalid_status"  # en traitement : plus annulable

    no_reference = await _process(client, ctx, withdrawal["id"], action="complete")
    assert no_reference.status_code == 422

    completed = await _process(client, ctx, withdrawal["id"], action="complete", external_reference="WAVE-123456")
    assert completed.status_code == 200, completed.text
    body = completed.json()
    assert (body["status"], body["external_reference"]) == ("completed", "WAVE-123456")
    assert body["completed_at"] is not None

    balance = await _balance(client, ctx)
    assert balance["withdrawn"] == amount
    assert balance["withdrawals_in_progress"] == 0
    assert balance["available"] == available - amount

    closed = await _process(client, ctx, withdrawal["id"], action="fail", reason="Numéro invalide")
    assert error_code(closed) == "invalid_status"


async def test_failed_or_cancelled_withdrawal_restores_the_amount(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _funded(client, db)
    available = (await _balance(client, ctx))["available"]
    failed = await _request_withdrawal(client, ctx)
    cancelled = await _request_withdrawal(client, ctx)

    assert (await _process(client, ctx, failed["id"], action="fail")).status_code == 422  # motif obligatoire
    await _process(client, ctx, failed["id"], action="start")
    response = await _process(client, ctx, failed["id"], action="fail", reason="Numéro Wave inactif")
    assert (response.json()["status"], response.json()["failure_reason"]) == ("failed", "Numéro Wave inactif")

    response = await _process(client, ctx, cancelled["id"], action="cancel", reason="Demande en double")
    assert response.json()["status"] == "cancelled"

    balance = await _balance(client, ctx)
    assert balance["available"] == available
    assert (balance["withdrawals_in_progress"], balance["withdrawn"]) == (0, 0)

    reversals = (
        await client.get(f"{ctx['admin_org']}/ledger", params={"type_filter": "withdrawal_reversal"}, headers=ctx["admin"])
    ).json()
    assert reversals["total"] == 2
    assert (await _process(client, ctx, str(uuid.uuid4()), action="start")).status_code == 404


# ----------------------------------------------------------------------
# Commissions et ajustements
# ----------------------------------------------------------------------

async def test_commission_rules_lifecycle(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    url = "/admin/finance/commission-rules"

    both = await client.post(
        url,
        json={"percent": "5", "organizer_id": str(ctx["organizer"].id), "event_id": str(ctx["event"].id)},
        headers=ctx["admin"],
    )
    assert both.status_code == 422
    assert (await client.post(url, json={"percent": "60"}, headers=ctx["admin"])).status_code == 422
    unknown = await client.post(url, json={"percent": "5", "organizer_id": str(uuid.uuid4())}, headers=ctx["admin"])
    assert unknown.status_code == 404

    global_rule = await client.post(url, json={"percent": "10", "label": "Tarif standard"}, headers=ctx["admin"])
    assert global_rule.status_code == 201, global_rule.text
    assert (global_rule.json()["scope"], global_rule.json()["organizer_name"], global_rule.json()["event_title"]) == (
        "global",
        None,
        None,
    )
    event_rule = (
        await client.post(url, json={"percent": "8", "event_id": str(ctx["event"].id)}, headers=ctx["admin"])
    ).json()
    assert event_rule["scope"] == "event"
    # Noms des cibles pour l'affichage : titre de l'événement et son organisateur
    assert (event_rule["event_title"], event_rule["organizer_name"]) == (ctx["event"].title, ctx["organizer"].name)
    organizer_rule = (
        await client.post(url, json={"percent": "6", "organizer_id": str(ctx["organizer"].id)}, headers=ctx["admin"])
    ).json()
    assert (organizer_rule["scope"], organizer_rule["organizer_name"], organizer_rule["event_title"]) == (
        "organizer",
        ctx["organizer"].name,
        None,
    )
    await client.post(f"{url}/{organizer_rule['id']}/deactivate", headers=ctx["admin"])

    await _sell(client, ctx, quantity=1)
    assert (await _balance(client, ctx))["commission"] == PRICE * 8 // 100  # événement > globale

    deactivated = await client.post(f"{url}/{event_rule['id']}/deactivate", headers=ctx["admin"])
    assert deactivated.json()["is_active"] is False
    await _sell(client, ctx, quantity=1)
    # La commande déjà passée garde sa commission ; la nouvelle prend la règle globale
    assert (await _balance(client, ctx))["commission"] == PRICE * 8 // 100 + PRICE * 10 // 100

    active = (await client.get(url, params={"event_id": str(ctx["event"].id)}, headers=ctx["admin"])).json()
    assert active["total"] == 0
    history = (
        await client.get(url, params={"event_id": str(ctx["event"].id), "active_only": "false"}, headers=ctx["admin"])
    ).json()
    assert [rule["id"] for rule in history["items"]] == [event_rule["id"]]
    assert history["items"][0]["event_title"] == ctx["event"].title
    by_organizer = (
        await client.get(
            url, params={"organizer_id": str(ctx["organizer"].id), "active_only": "false"}, headers=ctx["admin"]
        )
    ).json()
    assert [rule["organizer_name"] for rule in by_organizer["items"]] == [ctx["organizer"].name]


async def test_adjustments_credit_and_debit(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    other = await factories.create_organizer(db)
    other_event = await factories.create_event(db, organizer=other, city=await factories.create_city(db))
    url = "/admin/finance/adjustments"
    base = {"organizer_id": str(ctx["organizer"].id)}

    assert (await client.post(url, json={**base, "amount": 0, "description": "Correction du solde"}, headers=ctx["admin"])).status_code == 422
    assert (await client.post(url, json={**base, "amount": 1000, "description": "Court"}, headers=ctx["admin"])).status_code == 422
    foreign = await client.post(
        url,
        json={**base, "amount": 1000, "description": "Correction du solde", "event_id": str(other_event.id)},
        headers=ctx["admin"],
    )
    assert error_code(foreign) == "invalid_event"

    credit = await client.post(url, json={**base, "amount": 10_000, "description": "Geste commercial février"}, headers=ctx["admin"])
    assert credit.status_code == 201, credit.text
    assert credit.json()["type"] == "adjustment"
    assert credit.json()["description"] == "Ajustement : Geste commercial février"
    await client.post(url, json={**base, "amount": -3_000, "description": "Frais bancaires refacturés"}, headers=ctx["admin"])

    balance = await _balance(client, ctx)
    assert balance["adjustments"] == 7_000
    assert balance["net_earned"] == 7_000
    assert balance["available"] == 7_000  # sans événement : disponible tout de suite
    entries = (await client.get(f"{ctx['admin_org']}/ledger", params={"type_filter": "adjustment"}, headers=ctx["admin"])).json()
    assert sorted(entry["amount"] for entry in entries["items"]) == [-3_000, 10_000]


async def test_admin_sees_the_same_finances_as_the_owner(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="5")
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=3)

    for path in ("balance", "events", "ledger"):
        by_admin = await client.get(f"{ctx['admin_org']}/{path}", headers=ctx["admin"])
        by_owner = await client.get(f"{ctx['business']}/{path}", headers=ctx["owner"])
        assert by_admin.status_code == 200, path
        assert by_admin.json() == by_owner.json(), path

    unknown = await client.get(f"/admin/finance/organizers/{uuid.uuid4()}/balance", headers=ctx["admin"])
    assert unknown.status_code == 404


# ----------------------------------------------------------------------
# Remboursements
# ----------------------------------------------------------------------

async def test_admin_refunds_a_paid_order(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    order = await _sell(client, ctx, quantity=2)
    url = f"/admin/finance/orders/{order['id']}/refund"

    assert (await client.post(url, json={"reason": "Non"}, headers=ctx["admin"])).status_code == 422
    refunded = await client.post(url, json={"reason": "Geste commercial"}, headers=ctx["admin"])
    assert refunded.status_code == 200, refunded.text
    assert (refunded.json()["refunded_amount"], refunded.json()["tickets_refunded"]) == (2 * PRICE, 2)
    assert (await _balance(client, ctx))["refunds"] == 2 * PRICE

    again = await client.post(url, json={"reason": "Geste commercial"}, headers=ctx["admin"])
    assert error_code(again) == "already_refunded"


async def test_refund_refusals(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    used = await _sell(client, ctx, quantity=2)
    await db.execute(
        update(Ticket).where(Ticket.order_id == uuid.UUID(used["id"])).values(status=TicketStatus.USED)
    )
    await db.commit()
    scanned = await client.post(f"/admin/finance/orders/{used['id']}/refund", json={"reason": "Litige client"}, headers=ctx["admin"])
    assert error_code(scanned) == "ticket_used"

    free_type = await factories.create_ticket_type(db, ctx["event"], name="Invitation", price=0)
    free = await buy(client, bearer(await register_user(client)), ctx["event"], free_type, 1)
    gratis = await client.post(f"/admin/finance/orders/{free['id']}/refund", json={"reason": "Litige client"}, headers=ctx["admin"])
    assert error_code(gratis) == "free_order"

    unknown = await client.post(f"/admin/finance/orders/{uuid.uuid4()}/refund", json={"reason": "Litige client"}, headers=ctx["admin"])
    assert unknown.status_code == 404


async def test_event_refund_requires_cancellation(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=2)
    await _sell(client, ctx, quantity=1)
    url = f"/admin/finance/events/{ctx['event'].id}/refund"

    not_cancelled = await client.post(url, json={"reason": "Événement annulé"}, headers=ctx["admin"])
    assert error_code(not_cancelled) == "event_not_cancelled"

    cancel = await client.post(f"/admin/events/{ctx['event'].id}/cancel", json={"reason": "Salle indisponible"}, headers=ctx["admin"])
    assert cancel.status_code == 200, cancel.text
    result = await client.post(url, json={"reason": "Événement annulé"}, headers=ctx["admin"])
    assert result.status_code == 200, result.text
    assert result.json() == {
        "event_id": str(ctx["event"].id),
        "orders_refunded": 2,
        "total_refunded": 3 * PRICE,
        "failures": [],
    }
    assert (await _balance(client, ctx))["refunds"] == 3 * PRICE


async def test_late_payment_without_stock_is_refunded_outside_the_ledger(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    last_seat = await factories.create_ticket_type(db, ctx["event"], name="Carré VIP", price=PRICE, quantity=1)
    items = [{"ticket_type_id": str(last_seat.id), "quantity": 1}]

    # 1. Le premier acheteur réserve la dernière place et lance son paiement
    late_buyer = bearer(await register_user(client))
    order = (
        await client.post(
            "/orders", headers=late_buyer, json={"event_id": str(ctx["event"].id), "items": items, "idempotency_key": uuid.uuid4().hex}
        )
    ).json()
    init = (await client.post(f"/me/orders/{order['id']}/pay", headers=late_buyer)).json()

    # 2. Sa réservation expire ; un second acheteur prend la place
    stored = await db.get(Order, uuid.UUID(order["id"]))
    stored.expires_at = factories.now() - timedelta(minutes=1)
    await db.commit()
    other = await client.post(
        "/orders",
        headers=bearer(await register_user(client)),
        json={"event_id": str(ctx["event"].id), "items": items, "idempotency_key": uuid.uuid4().hex},
    )
    assert other.status_code == 201, other.text

    # 3. Le paiement du premier arrive après coup : remboursement requis
    reference = init["checkout_url"].rstrip("/").rsplit("/", 1)[-1]
    body, headers = MockProvider().build_notification(reference=reference, amount=init["amount"], succeeded=True, method="wave")
    webhook = await client.post(WEBHOOK_URL, content=body, headers=headers)
    assert webhook.json()["status"] == "refund_required", webhook.text

    queue = (await client.get("/admin/orders", params={"refund_required": "true"}, headers=ctx["admin"])).json()
    assert [item["id"] for item in queue["items"]] == [order["id"]]

    refunded = await client.post(
        f"/admin/finance/orders/{order['id']}/refund", json={"reason": "Places épuisées"}, headers=ctx["admin"]
    )
    assert refunded.status_code == 200, refunded.text
    assert (refunded.json()["refunded_amount"], refunded.json()["tickets_refunded"]) == (PRICE, 0)

    ledger = (await client.get(f"{ctx['admin_org']}/ledger", headers=ctx["admin"])).json()
    assert ledger["total"] == 0  # l'organisateur n'a jamais été crédité
    assert (await client.get("/admin/orders", params={"refund_required": "true"}, headers=ctx["admin"])).json()["total"] == 0


# ----------------------------------------------------------------------
# Vue d'ensemble
# ----------------------------------------------------------------------

async def _overview(client: AsyncClient, ctx: dict, days: int = 7) -> dict:
    response = await client.get("/admin/stats/overview", params={"days": days}, headers=ctx["admin"])
    assert response.status_code == 200, response.text
    return response.json()


async def test_admin_overview_counts_activity(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="5")
    admin = await _admin(client, db)
    before = await _overview(client, {"admin": admin})

    ctx = await _funded(client, db)  # nouvel admin, propriétaire, acheteur ; 2 billets payés
    ctx["admin"] = admin
    withdrawal = await _request_withdrawal(client, ctx)
    after = await _overview(client, ctx)

    delta = {key: after[key] - before[key] for key in before if isinstance(before[key], int)}
    assert delta["period_days"] == 0
    assert delta["users_new"] == 3
    assert delta["organizers_selling"] == 1
    assert delta["tickets_sold"] == 2
    assert delta["gross_sales"] == 2 * PRICE
    assert delta["commissions"] == 2 * PRICE * 5 // 100
    assert delta["successful_payments"] == 1
    assert delta["withdrawals_pending"] == 1

    assert len(after["daily"]) == 7
    days = [point["day"] for point in after["daily"]]
    assert days == sorted(days) and len(set(days)) == 7
    assert after["daily"][-1]["tickets_sold"] - before["daily"][-1]["tickets_sold"] == 2
    assert after["daily"][-1]["revenue"] - before["daily"][-1]["revenue"] == 2 * PRICE

    await _process(client, ctx, withdrawal["id"], action="complete", external_reference="WAVE-123456")
    done = await _overview(client, ctx)
    assert done["withdrawals_pending"] == before["withdrawals_pending"]
    assert done["withdrawals_completed"] - before["withdrawals_completed"] == settings.MIN_WITHDRAWAL_AMOUNT

    for days in (0, 366):
        response = await client.get("/admin/stats/overview", params={"days": days}, headers=admin)
        assert response.status_code == 422