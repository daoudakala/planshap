"""
Finance de l'organisateur (/business/organizers/{id}/finance) : accès, soldes (en attente puis
disponibles), commission, détail par événement, grand livre, remboursement, moyens de retrait,
retraits, audit. Les ventes viennent de vraies commandes payées (webhook simulé).
"""

import uuid

import pytest
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import OrganizerMemberRole, PayoutMethodStatus
from app.core.exceptions import AppError
from app.modules.audit.models import AuditLog
from app.modules.finance import refund_service
from app.modules.payments.providers.mock import simulated_fee
from app.modules.users.models import User
from tests import factories
from tests.helpers import bearer, error_code, register_user
from tests.purchases import buy

PRICE = 50_000


async def _setup(client: AsyncClient, db: AsyncSession, *, price: int = PRICE):
    """Organisateur (propriétaire, gestionnaire, contrôleur), événement à venir, catégorie de billets."""
    owner = await register_user(client)
    manager = await register_user(client)
    controller = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    await factories.add_organizer_member(db, organizer, manager["user"]["id"], role=OrganizerMemberRole.MANAGER)
    await factories.add_organizer_member(db, organizer, controller["user"]["id"])
    city = await factories.create_city(db)
    event = await factories.create_event(db, organizer=organizer, city=city)
    ticket_type = await factories.create_ticket_type(db, event, price=price)
    return {
        "organizer": organizer,
        "event": event,
        "ticket_type": ticket_type,
        "owner": bearer(owner),
        "owner_id": owner["user"]["id"],
        "manager": bearer(manager),
        "controller": bearer(controller),
        "url": f"/business/organizers/{organizer.id}/finance",
    }


async def _sell(client: AsyncClient, ctx: dict, quantity: int = 2) -> dict:
    buyer = bearer(await register_user(client))
    return await buy(client, buyer, ctx["event"], ctx["ticket_type"], quantity)


async def _balance(client: AsyncClient, ctx: dict) -> dict:
    response = await client.get(f"{ctx['url']}/balance", headers=ctx["owner"])
    assert response.status_code == 200, response.text
    return response.json()


async def _release_funds(db: AsyncSession, ctx: dict) -> None:
    """Événement terminé depuis plus que le délai de blocage des fonds."""
    await factories.end_event(db, ctx["event"], hours_ago=settings.FUNDS_HOLD_HOURS + 1)


# ----------------------------------------------------------------------
# Accès
# ----------------------------------------------------------------------

async def test_finance_reserved_to_owner_and_managers(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    stranger = bearer(await register_user(client))

    for headers in (ctx["owner"], ctx["manager"]):
        assert (await client.get(f"{ctx['url']}/balance", headers=headers)).status_code == 200

    by_controller = await client.get(f"{ctx['url']}/balance", headers=ctx["controller"])
    assert by_controller.status_code == 403
    assert error_code(by_controller) == "insufficient_organizer_role"

    by_stranger = await client.get(f"{ctx['url']}/ledger", headers=stranger)
    assert by_stranger.status_code == 403
    assert error_code(by_stranger) == "not_organizer_member"

    unknown = await client.get(f"/business/organizers/{uuid.uuid4()}/finance/balance", headers=ctx["owner"])
    assert unknown.status_code == 404


# ----------------------------------------------------------------------
# Soldes et commission
# ----------------------------------------------------------------------

async def test_paid_sale_is_pending_until_event_ends(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="5")
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=2)

    subtotal = 2 * PRICE
    commission = subtotal * 5 // 100
    fee = simulated_fee(subtotal)
    net = subtotal - commission - fee

    balance = await _balance(client, ctx)
    assert balance["gross_sales"] == subtotal
    assert balance["commission"] == commission
    assert balance["payment_fees"] == fee
    assert balance["net_earned"] == net
    assert balance["pending"] == net
    assert balance["available"] == 0
    assert balance["funds_hold_hours"] == settings.FUNDS_HOLD_HOURS

    await _release_funds(db, ctx)
    released = await _balance(client, ctx)
    assert released["pending"] == 0
    assert released["available"] == net


async def test_free_order_writes_nothing_to_the_ledger(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db, price=0)
    order = await _sell(client, ctx, quantity=2)
    assert order["is_free"] is True

    balance = await _balance(client, ctx)
    assert balance["gross_sales"] == 0
    assert balance["net_earned"] == 0
    ledger = (await client.get(f"{ctx['url']}/ledger", headers=ctx["owner"])).json()
    assert ledger["total"] == 0


async def test_most_specific_commission_rule_applies(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="10")
    ctx = await _setup(client, db)
    await factories.create_commission_rule(db, percent="4", organizer=ctx["organizer"])

    await _sell(client, ctx, quantity=1)
    assert (await _balance(client, ctx))["commission"] == PRICE * 4 // 100  # organisateur > globale

    await factories.create_commission_rule(db, percent="2", event=ctx["event"])
    await _sell(client, ctx, quantity=1)
    assert (await _balance(client, ctx))["commission"] == PRICE * 4 // 100 + PRICE * 2 // 100  # événement > organisateur


# ----------------------------------------------------------------------
# Détail par événement et grand livre
# ----------------------------------------------------------------------

async def test_event_finances_and_availability(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=3)

    page = (await client.get(f"{ctx['url']}/events", headers=ctx["manager"])).json()
    assert page["total"] == 1
    item = page["items"][0]
    assert item["event_id"] == str(ctx["event"].id)
    assert item["tickets_sold"] == 3
    assert item["gross_sales"] == 3 * PRICE
    assert item["net"] == item["gross_sales"] - item["commission"] - item["payment_fees"] - item["refunds"]
    assert item["is_available"] is False

    await _release_funds(db, ctx)
    item = (await client.get(f"{ctx['url']}/events", headers=ctx["manager"])).json()["items"][0]
    assert item["is_available"] is True


async def test_ledger_lists_entries_with_filters(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="5")
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=1)

    entries = (await client.get(f"{ctx['url']}/ledger", headers=ctx["owner"])).json()
    types = sorted(entry["type"] for entry in entries["items"])
    expected = ["commission", "sale"] + (["payment_fee"] if simulated_fee(PRICE) > 0 else [])
    assert types == sorted(expected)
    assert sum(entry["amount"] for entry in entries["items"]) == (await _balance(client, ctx))["net_earned"]

    sales = (await client.get(f"{ctx['url']}/ledger", params={"type_filter": "sale"}, headers=ctx["owner"])).json()
    assert [entry["amount"] for entry in sales["items"]] == [PRICE]

    other = (
        await client.get(f"{ctx['url']}/ledger", params={"event_id": str(uuid.uuid4())}, headers=ctx["owner"])
    ).json()
    assert other["total"] == 0


# ----------------------------------------------------------------------
# Remboursement (service appelé par l'admin)
# ----------------------------------------------------------------------

async def test_refund_debits_the_organizer_once(client: AsyncClient, db: AsyncSession) -> None:
    await factories.create_commission_rule(db, percent="5")
    ctx = await _setup(client, db)
    order = await _sell(client, ctx, quantity=2)
    subtotal = 2 * PRICE
    fee = simulated_fee(subtotal)
    admin = await db.get(User, uuid.UUID(ctx["owner_id"]))

    result = await refund_service.refund_order(db, admin, uuid.UUID(order["id"]), "Événement reporté")
    assert result.refunded_amount == subtotal
    assert result.tickets_refunded == 2

    balance = await _balance(client, ctx)
    assert balance["refunds"] == subtotal
    if settings.REFUND_RETURNS_COMMISSION:
        assert balance["commission"] == 0
        assert balance["net_earned"] == -fee  # frais du prestataire à la charge de l'organisateur
    else:
        assert balance["commission"] == subtotal * 5 // 100

    with pytest.raises(AppError) as again:
        await refund_service.refund_order(db, admin, uuid.UUID(order["id"]), "Deuxième fois")
    assert again.value.code == "already_refunded"


# ----------------------------------------------------------------------
# Moyens de retrait
# ----------------------------------------------------------------------

async def test_payout_methods_are_owner_only_and_validated(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    url = f"{ctx['url']}/payout-methods"
    mobile = {"type": "mobile_money", "provider_name": "Wave", "account_holder": "Awa Koné", "phone": "+2250701020304"}

    by_manager = await client.post(url, json=mobile, headers=ctx["manager"])
    assert by_manager.status_code == 403
    assert error_code(by_manager) == "insufficient_organizer_role"

    no_phone = await client.post(url, json={**mobile, "phone": None}, headers=ctx["owner"])
    assert no_phone.status_code == 422
    no_account = await client.post(
        url,
        json={"type": "bank_transfer", "provider_name": "SGCI", "account_holder": "Awa Koné"},
        headers=ctx["owner"],
    )
    assert no_account.status_code == 422

    created = await client.post(url, json=mobile, headers=ctx["owner"])
    assert created.status_code == 201, created.text
    body = created.json()
    assert body["status"] == "pending_verification"
    assert "0701020304" not in created.text  # coordonnées toujours masquées
    assert body["masked_details"].endswith("03 04")

    # Le gestionnaire consulte, coordonnées masquées
    listed = await client.get(url, headers=ctx["manager"])
    assert listed.status_code == 200
    assert "0701020304" not in listed.text


async def test_single_default_and_disabled_methods(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    url = f"{ctx['url']}/payout-methods"
    first = (
        await client.post(
            url,
            json={"type": "mobile_money", "provider_name": "Wave", "account_holder": "Awa", "phone": "+2250701020304", "is_default": True},
            headers=ctx["owner"],
        )
    ).json()
    second = (
        await client.post(
            url,
            json={"type": "bank_transfer", "provider_name": "SGCI", "account_holder": "Awa", "account_number": "CI93 1234 5678 9012", "is_default": True},
            headers=ctx["owner"],
        )
    ).json()

    methods = (await client.get(url, headers=ctx["owner"])).json()
    assert [(m["id"], m["is_default"]) for m in methods] == [(second["id"], True), (first["id"], False)]
    assert second["masked_details"] == "•••• 9012"

    after_disable = await client.delete(f"{url}/{second['id']}", headers=ctx["owner"])
    assert after_disable.status_code == 200
    assert [m["id"] for m in after_disable.json()] == [first["id"]]

    again = await client.put(f"{url}/{second['id']}/default", headers=ctx["owner"])
    assert error_code(again) == "method_disabled"

    restored = await client.put(f"{url}/{first['id']}/default", headers=ctx["owner"])
    assert restored.status_code == 200
    assert restored.json()[0]["is_default"] is True


# ----------------------------------------------------------------------
# Retraits
# ----------------------------------------------------------------------

async def _with_available_funds(client: AsyncClient, db: AsyncSession) -> tuple[dict, int]:
    ctx = await _setup(client, db)
    await _sell(client, ctx, quantity=2)
    await _release_funds(db, ctx)
    available = (await _balance(client, ctx))["available"]
    assert available >= settings.MIN_WITHDRAWAL_AMOUNT
    return ctx, available


async def test_withdrawal_refusals(client: AsyncClient, db: AsyncSession) -> None:
    ctx, available = await _with_available_funds(client, db)
    url = f"{ctx['url']}/withdrawals"
    pending_method = await factories.create_payout_method(
        db, ctx["organizer"], status=PayoutMethodStatus.PENDING_VERIFICATION, is_default=False
    )
    method = await factories.create_payout_method(db, ctx["organizer"])

    not_verified = await client.post(
        url, json={"amount": settings.MIN_WITHDRAWAL_AMOUNT, "payout_method_id": str(pending_method.id)}, headers=ctx["owner"]
    )
    assert error_code(not_verified) == "method_not_verified"

    if settings.MIN_WITHDRAWAL_AMOUNT > 1:
        too_low = await client.post(
            url, json={"amount": settings.MIN_WITHDRAWAL_AMOUNT - 1, "payout_method_id": str(method.id)}, headers=ctx["owner"]
        )
        assert error_code(too_low) == "amount_too_low"

    too_much = await client.post(url, json={"amount": available + 1, "payout_method_id": str(method.id)}, headers=ctx["owner"])
    assert error_code(too_much) == "insufficient_balance"
    assert too_much.json()["error"]["details"]["available"] == available

    by_manager = await client.post(
        url, json={"amount": settings.MIN_WITHDRAWAL_AMOUNT, "payout_method_id": str(method.id)}, headers=ctx["manager"]
    )
    assert by_manager.status_code == 403
    assert error_code(by_manager) == "insufficient_organizer_role"

    # Rien n'a été bloqué
    assert (await _balance(client, ctx))["available"] == available


async def test_withdrawal_blocks_then_cancel_restores(client: AsyncClient, db: AsyncSession) -> None:
    ctx, available = await _with_available_funds(client, db)
    method = await factories.create_payout_method(db, ctx["organizer"])
    amount = settings.MIN_WITHDRAWAL_AMOUNT

    created = await client.post(
        f"{ctx['url']}/withdrawals",
        json={"amount": amount, "payout_method_id": str(method.id), "note": "Avance artistes"},
        headers=ctx["owner"],
    )
    assert created.status_code == 201, created.text
    withdrawal = created.json()
    assert withdrawal["status"] == "pending"
    assert withdrawal["reference"].startswith("RET-")
    assert "0701020304" not in created.text  # copie masquée du moyen de retrait

    blocked = await _balance(client, ctx)
    assert blocked["available"] == available - amount
    assert blocked["withdrawals_in_progress"] == amount

    # Le gestionnaire voit l'historique
    history = await client.get(f"{ctx['url']}/withdrawals", headers=ctx["manager"])
    assert history.status_code == 200
    assert [w["id"] for w in history.json()["items"]] == [withdrawal["id"]]

    cancelled = await client.post(f"{ctx['url']}/withdrawals/{withdrawal['id']}/cancel", headers=ctx["owner"])
    assert cancelled.status_code == 200, cancelled.text
    assert cancelled.json()["status"] == "cancelled"
    restored = await _balance(client, ctx)
    assert restored["available"] == available
    assert restored["withdrawals_in_progress"] == 0

    again = await client.post(f"{ctx['url']}/withdrawals/{withdrawal['id']}/cancel", headers=ctx["owner"])
    assert error_code(again) == "invalid_status"


async def test_withdrawal_request_is_audited(client: AsyncClient, db: AsyncSession) -> None:
    ctx, _ = await _with_available_funds(client, db)
    method = await factories.create_payout_method(db, ctx["organizer"])

    response = await client.post(
        f"{ctx['url']}/withdrawals",
        json={"amount": settings.MIN_WITHDRAWAL_AMOUNT, "payout_method_id": str(method.id)},
        headers=ctx["owner"],
    )
    assert response.status_code == 201, response.text

    logs = list(
        await db.scalars(
            select(AuditLog).where(AuditLog.action == "POST /business/organizers/{organizer_id}/finance/withdrawals")
        )
    )
    assert [(log.outcome, log.actor_id) for log in logs] == [("success", uuid.UUID(ctx["owner_id"]))]