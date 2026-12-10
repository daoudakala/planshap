"""
Paiement (prestataire simulé) : initiation, webhook signé, dédoublonnage, échec,
page de paiement simulée, paiements tardifs.
"""

import uuid
from datetime import timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.payments.providers.mock import MockProvider, simulated_fee
from app.modules.ticketing.models import Order
from factories import create_event_with_tickets, now
from helpers import bearer, register_user

WEBHOOK_URL = "/webhooks/payments/mock"


def order_body(event, ticket_type, quantity: int) -> dict:
    return {
        "event_id": str(event.id),
        "items": [{"ticket_type_id": str(ticket_type.id), "quantity": quantity}],
        "idempotency_key": uuid.uuid4().hex,
    }


async def create_order(client: AsyncClient, buyer: dict, event, ticket_type, quantity: int = 2) -> dict:
    response = await client.post("/orders", headers=buyer, json=order_body(event, ticket_type, quantity))
    assert response.status_code == 201, response.text
    return response.json()


async def start_payment(client: AsyncClient, buyer: dict, order_id: str) -> dict:
    response = await client.post(f"/me/orders/{order_id}/pay", headers=buyer)
    assert response.status_code == 200, response.text
    return response.json()


def reference_of(init: dict) -> str:
    """Référence externe du simulateur : dernier segment de checkout_url."""
    return init["checkout_url"].rstrip("/").rsplit("/", 1)[-1]


async def send_webhook(client: AsyncClient, init: dict, *, succeeded: bool = True, body_headers=None):
    body, headers = body_headers or MockProvider().build_notification(
        reference=reference_of(init), amount=init["amount"], succeeded=succeeded, method="wave"
    )
    return await client.post(WEBHOOK_URL, content=body, headers=headers)


async def payment_state(client: AsyncClient, buyer: dict, order_id: str) -> dict:
    response = await client.get(f"/me/orders/{order_id}/payment", headers=buyer)
    assert response.status_code == 200, response.text
    return response.json()


# ----------------------------------------------------------------------


async def test_pay_returns_stable_checkout_url(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, price=5000)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard)

    first = await start_payment(client, buyer, order["id"])
    assert first["provider"] == "mock"
    assert first["amount"] == 10_000
    assert "/webhooks/payments/mock/checkout/" in first["checkout_url"]
    assert first["order_expires_at"] is not None

    second = await start_payment(client, buyer, order["id"])
    assert second["checkout_url"] == first["checkout_url"]  # une seule transaction active


async def test_successful_webhook_marks_paid_and_issues_tickets(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, price=5000)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard, quantity=2)
    init = await start_payment(client, buyer, order["id"])

    response = await send_webhook(client, init, succeeded=True)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "succeeded"

    state = await payment_state(client, buyer, order["id"])
    assert state["order_status"] == "paid"
    assert state["payment_status"] == "succeeded"
    assert state["refund_required"] is False

    tickets = (await client.get("/me/tickets", headers=buyer)).json()["items"]
    assert len(tickets) == 2
    assert all(t["status"] == "valid" and t["qr_token"].startswith("PS1.") for t in tickets)

    await db.refresh(standard)
    assert standard.sold_count == 2
    assert standard.reserved_count == 0

    # Montants figés : subtotal = commission + frais prestataire + net organisateur
    stored = await db.get(Order, uuid.UUID(order["id"]))
    await db.refresh(stored)
    assert stored.payment_fee_amount == simulated_fee(10_000)
    assert stored.commission_amount + stored.payment_fee_amount + stored.net_amount == stored.subtotal


async def test_invalid_signature_rejected(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard)
    init = await start_payment(client, buyer, order["id"])

    body, headers = MockProvider().build_notification(
        reference=reference_of(init), amount=init["amount"], succeeded=True, method="wave"
    )
    headers = {**headers, "x-mock-signature": "0" * 64}

    response = await send_webhook(client, init, body_headers=(body, headers))
    assert response.status_code == 401, response.text

    state = await payment_state(client, buyer, order["id"])
    assert state["order_status"] == "pending"


async def test_duplicate_webhook_ignored(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard, quantity=1)
    init = await start_payment(client, buyer, order["id"])

    notification = MockProvider().build_notification(
        reference=reference_of(init), amount=init["amount"], succeeded=True, method="wave"
    )
    first = await send_webhook(client, init, body_headers=notification)
    replay = await send_webhook(client, init, body_headers=notification)
    assert first.status_code == 200, first.text
    assert replay.status_code == 200, replay.text

    tickets = (await client.get("/me/tickets", headers=buyer)).json()["items"]
    assert len(tickets) == 1  # pas de billets en double

    await db.refresh(standard)
    assert standard.sold_count == 1


async def test_failed_payment_releases_places(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard, quantity=3)
    init = await start_payment(client, buyer, order["id"])

    response = await send_webhook(client, init, succeeded=False)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "failed"

    state = await payment_state(client, buyer, order["id"])
    assert state["order_status"] == "failed"
    assert state["failure_reason"]

    await db.refresh(standard)
    assert standard.reserved_count == 0
    assert standard.sold_count == 0


async def test_mock_checkout_page_flow(client: AsyncClient, db: AsyncSession) -> None:
    """Parcours utilisé sur téléphone : page simulée → « Payer » → webhook signé interne."""
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard, quantity=1)
    init = await start_payment(client, buyer, order["id"])
    page_url = f"/webhooks/payments/mock/checkout/{reference_of(init)}"

    page = await client.get(page_url)
    assert page.status_code == 200
    assert "SIMULATION" in page.text and "Payer" in page.text

    decision = await client.post(page_url, data={"decision": "pay", "method": "orange_money"})
    assert decision.status_code == 200
    assert "Paiement accepté" in decision.text
    assert "planshap://payment/return" in decision.text

    assert (await payment_state(client, buyer, order["id"]))["order_status"] == "paid"

    # Page déjà traitée
    again = await client.get(page_url)
    assert "déjà traité" in again.text


async def test_late_payment_honored_when_places_left(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, quantity=10)
    buyer = bearer(await register_user(client))
    order = await create_order(client, buyer, event, standard, quantity=2)
    init = await start_payment(client, buyer, order["id"])

    stored = await db.get(Order, uuid.UUID(order["id"]))
    stored.expires_at = now() - timedelta(minutes=1)
    await db.commit()
    assert (await client.get(f"/me/orders/{order['id']}", headers=buyer)).json()["status"] == "expired"

    response = await send_webhook(client, init, succeeded=True)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "succeeded"

    state = await payment_state(client, buyer, order["id"])
    assert state["order_status"] == "paid"
    assert state["refund_required"] is False


async def test_late_payment_without_places_requires_refund(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, quantity=1)
    late_buyer = bearer(await register_user(client))
    order = await create_order(client, late_buyer, event, standard, quantity=1)
    init = await start_payment(client, late_buyer, order["id"])

    stored = await db.get(Order, uuid.UUID(order["id"]))
    stored.expires_at = now() - timedelta(minutes=1)
    await db.commit()
    await client.get(f"/me/orders/{order['id']}", headers=late_buyer)  # expiration constatée : place libérée

    # Un autre acheteur prend la dernière place
    other = bearer(await register_user(client))
    await create_order(client, other, event, standard, quantity=1)

    response = await send_webhook(client, init, succeeded=True)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "refund_required"

    state = await payment_state(client, late_buyer, order["id"])
    assert state["refund_required"] is True
    assert (await client.get("/me/tickets", headers=late_buyer)).json()["items"] == []