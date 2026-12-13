"""
Supervision (/admin/orders, /admin/payments, /admin/audit-logs) : accès, filtres, fiches,
paiements refusés, journal d'audit (ressource, cible, acteur, résultat, période, tentatives refusées).
"""

import uuid
from datetime import datetime, timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import UserRole
from app.core.filters import local_tz
from app.modules.payments.providers.mock import MockProvider
from tests import factories
from tests.helpers import bearer, register_user
from tests.purchases import WEBHOOK_URL, buy


async def _admin(client: AsyncClient, db: AsyncSession) -> tuple[dict, str]:
    tokens = await register_user(client, full_name="Admin Supervision")
    await factories.make_admin(db, tokens["user"]["id"], role=UserRole.ADMIN)
    return bearer(tokens), tokens["user"]["id"]


async def _pending_order(client: AsyncClient, buyer: dict, event, ticket_type) -> dict:  # noqa: ANN001
    response = await client.post(
        "/orders",
        headers=buyer,
        json={
            "event_id": str(event.id),
            "items": [{"ticket_type_id": str(ticket_type.id), "quantity": 1}],
            "idempotency_key": uuid.uuid4().hex,
        },
    )
    assert response.status_code == 201, response.text
    return response.json()


async def _refused_payment(client: AsyncClient, event, ticket_type) -> dict:  # noqa: ANN001
    """Commande dont le paiement est refusé par le prestataire (webhook d'échec)."""
    buyer = bearer(await register_user(client))
    order = await _pending_order(client, buyer, event, ticket_type)
    init = (await client.post(f"/me/orders/{order['id']}/pay", headers=buyer)).json()
    reference = init["checkout_url"].rstrip("/").rsplit("/", 1)[-1]
    body, headers = MockProvider().build_notification(
        reference=reference, amount=init["amount"], succeeded=False, method="wave"
    )
    webhook = await client.post(WEBHOOK_URL, content=body, headers=headers)
    assert webhook.json()["status"] == "failed", webhook.text
    return order


def _ids(response) -> list[str]:  # noqa: ANN001
    assert response.status_code == 200, response.text
    return [item["id"] for item in response.json()["items"]]


# ----------------------------------------------------------------------
# Accès
# ----------------------------------------------------------------------

async def test_supervision_is_reserved_to_admins(client: AsyncClient) -> None:
    visitor = bearer(await register_user(client))
    for url in (
        "/admin/users",
        "/admin/geo/regions",
        "/admin/catalog/categories",
        "/admin/orders",
        "/admin/payments",
        "/admin/audit-logs",
    ):
        assert (await client.get(url, headers=visitor)).status_code == 403, url


# ----------------------------------------------------------------------
# Commandes et paiements
# ----------------------------------------------------------------------

async def test_admin_orders_filters_and_detail(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    await factories.create_commission_rule(db, percent="5")
    event, ticket_type = await factories.create_event_with_tickets(db, price=5000)
    paid = await buy(client, bearer(await register_user(client, full_name="Koffi Acheteur")), event, ticket_type, 2)
    pending = await _pending_order(client, bearer(await register_user(client)), event, ticket_type)
    params = {"event_id": str(event.id)}

    assert set(_ids(await client.get("/admin/orders", params=params, headers=admin))) == {paid["id"], pending["id"]}
    assert _ids(await client.get("/admin/orders", params={**params, "status_filter": "paid"}, headers=admin)) == [paid["id"]]
    assert _ids(await client.get("/admin/orders", params={**params, "status_filter": "pending"}, headers=admin)) == [pending["id"]]
    by_reference = await client.get("/admin/orders", params={"reference": f" {paid['reference'].lower()} "}, headers=admin)
    assert _ids(by_reference) == [paid["id"]]

    detail = await client.get(f"/admin/orders/{paid['id']}", headers=admin)
    assert detail.status_code == 200
    body = detail.json()
    assert body["buyer_name"] == "Koffi Acheteur"
    assert body["subtotal"] == 10_000
    assert body["commission_amount"] == 500
    assert body["commission_amount"] + body["payment_fee_amount"] + body["net_amount"] == body["subtotal"]
    assert [item["quantity"] for item in body["items"]] == [2]
    assert (await client.get(f"/admin/orders/{uuid.uuid4()}", headers=admin)).status_code == 404


async def test_admin_payments_show_refusals(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    event, ticket_type = await factories.create_event_with_tickets(db, price=5000)
    paid = await buy(client, bearer(await register_user(client)), event, ticket_type, 1)
    refused = await _refused_payment(client, event, ticket_type)

    failed = await client.get(
        "/admin/payments", params={"order_reference": refused["reference"].lower()}, headers=admin
    )
    items = failed.json()["items"]
    assert len(items) == 1
    assert (items[0]["status"], items[0]["provider"], items[0]["order_reference"]) == ("failed", "mock", refused["reference"])
    assert items[0]["failure_reason"]

    succeeded = await client.get(
        "/admin/payments",
        params={"order_reference": paid["reference"], "status_filter": "succeeded", "provider": "mock"},
        headers=admin,
    )
    items = succeeded.json()["items"]
    assert [(p["order_id"], p["amount"]) for p in items] == [(paid["id"], 5000)]
    assert items[0]["completed_at"] is not None

    none = await client.get(
        "/admin/payments", params={"order_reference": paid["reference"], "status_filter": "failed"}, headers=admin
    )
    assert none.json()["total"] == 0
    failed_order = (await client.get(f"/admin/orders/{refused['id']}", headers=admin)).json()
    assert failed_order["status"] == "failed"


# ----------------------------------------------------------------------
# Journal d'audit
# ----------------------------------------------------------------------

async def test_audit_log_filters(client: AsyncClient, db: AsyncSession) -> None:
    admin, admin_id = await _admin(client, db)
    target = await register_user(client)
    target_id = target["user"]["id"]
    intruder = await register_user(client)
    intruder_id = intruder["user"]["id"]

    await client.put(f"/admin/users/{target_id}/status", json={"status": "suspended", "reason": "Revente de billets"}, headers=admin)
    created = await client.post("/admin/geo/regions", json={"name": f"Région {uuid.uuid4().hex[:6]}"}, headers=admin)
    assert created.status_code == 201, created.text
    refused = await client.post("/admin/geo/regions", json={"name": "Région pirate"}, headers=bearer(intruder))
    assert refused.status_code == 403

    # Historique d'un compte : ressource + cible
    logs = (
        await client.get("/admin/audit-logs", params={"resource": "users", "target_id": target_id}, headers=admin)
    ).json()["items"]
    assert len(logs) == 1
    log = logs[0]
    assert log["action"] == "PUT /admin/users/{user_id}/status"
    assert (log["actor_id"], log["outcome"]) == (admin_id, "success")
    assert log["payload"] == {"status": "suspended", "reason": "Revente de billets"}
    assert log["path_params"] == {"user_id": target_id}
    assert "admin" in log["actor_roles"]

    # Actions d'un admin : les plus récentes d'abord
    # Actions d'un admin (en test, une seule transaction : même created_at, ordre non garanti)
    mine = (await client.get("/admin/audit-logs", params={"actor_id": admin_id}, headers=admin)).json()["items"]
    assert sorted(entry["action"] for entry in mine) == ["POST /admin/geo/regions", "PUT /admin/users/{user_id}/status"]
    
    # Tentative refusée d'un non-admin : tracée en échec
    attempts = (
        await client.get("/admin/audit-logs", params={"actor_id": intruder_id, "outcome": "failure"}, headers=admin)
    ).json()["items"]
    assert [(a["action"], a["error_code"]) for a in attempts] == [("POST /admin/geo/regions", "insufficient_role")]

    # Période (jours locaux)
    today = datetime.now(local_tz()).date()
    for params, expected in (
        ({"date_from": today.isoformat(), "date_to": today.isoformat()}, 2),
        ({"date_to": (today - timedelta(days=1)).isoformat()}, 0),
        ({"date_from": (today + timedelta(days=1)).isoformat()}, 0),
    ):
        page = (await client.get("/admin/audit-logs", params={"actor_id": admin_id, **params}, headers=admin)).json()
        assert page["total"] == expected, params

    assert (await client.get("/admin/audit-logs", params={"outcome": "oops"}, headers=admin)).status_code == 422