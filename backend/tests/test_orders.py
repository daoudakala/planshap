"""Commandes : idempotence, anti-accaparement, gratuit, annulation, expiration, limites."""

import uuid
from datetime import timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.ticketing.models import Order
from factories import create_event_with_tickets, now
from helpers import bearer, error_code, register_user


def order_body(event, items: list[tuple], key: str | None = None) -> dict:
    """items : [(ticket_type, quantité)] ou [(ticket_type, quantité, [noms])]."""
    return {
        "event_id": str(event.id),
        "items": [
            {
                "ticket_type_id": str(item[0].id),
                "quantity": item[1],
                **({"attendee_names": item[2]} if len(item) > 2 else {}),
            }
            for item in items
        ],
        "idempotency_key": key or uuid.uuid4().hex,
    }


async def test_paid_order_reserves_places(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, price=5000, quantity=10)
    buyer = bearer(await register_user(client))

    response = await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 2)]))
    assert response.status_code == 201, response.text
    order = response.json()
    assert order["status"] == "pending"
    assert order["is_free"] is False
    assert order["subtotal"] == 10_000
    assert order["expires_at"] is not None

    await db.refresh(standard)
    assert standard.reserved_count == 2
    assert standard.sold_count == 0


async def test_same_idempotency_key_returns_same_order(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    body = order_body(event, [(standard, 1)], key="cle-idem-0001")

    first = await client.post("/orders", headers=buyer, json=body)
    second = await client.post("/orders", headers=buyer, json=body)
    assert first.status_code == 201, first.text
    assert second.status_code in (200, 201), second.text
    assert second.json()["id"] == first.json()["id"]

    await db.refresh(standard)
    assert standard.reserved_count == 1  # pas de double réservation


async def test_idempotency_key_reused_for_another_cart(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))

    await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 1)], key="cle-idem-0002"))
    conflict = await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 3)], key="cle-idem-0002"))
    assert conflict.status_code == 409, conflict.text
    assert error_code(conflict) == "idempotency_conflict"


async def test_fourth_pending_order_refused(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))

    for _ in range(3):
        ok = await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 1)]))
        assert ok.status_code == 201, ok.text

    fourth = await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 1)]))
    assert 400 <= fourth.status_code < 500, fourth.text
    assert error_code(fourth) == "too_many_pending_orders"


async def test_free_order_issues_tickets_with_qr(client: AsyncClient, db: AsyncSession) -> None:
    event, free = await create_event_with_tickets(db, price=0)
    buyer = bearer(await register_user(client))

    response = await client.post("/orders", headers=buyer, json=order_body(event, [(free, 2)]))
    assert response.status_code == 201, response.text
    order = response.json()
    assert order["status"] == "paid"
    assert order["is_free"] is True
    assert order["expires_at"] is None

    tickets = await client.get("/me/tickets", headers=buyer, params={"scope": "upcoming"})
    assert tickets.status_code == 200, tickets.text
    items = tickets.json()["items"]
    assert len(items) == 2
    assert all(t["status"] == "valid" for t in items)
    assert all(t["qr_token"] and t["qr_token"].startswith("PS1.") for t in items)

    await db.refresh(free)
    assert free.sold_count == 2
    assert free.reserved_count == 0


async def test_cancel_releases_places(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    order = (await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 3)]))).json()

    response = await client.post(f"/me/orders/{order['id']}/cancel", headers=buyer)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "cancelled"

    await db.refresh(standard)
    assert standard.reserved_count == 0


async def test_expired_order_releases_places_on_read(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    buyer = bearer(await register_user(client))
    created = (await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 2)]))).json()

    # Délai de paiement dépassé (au lieu d'attendre ORDER_EXPIRATION_MINUTES)
    order = await db.get(Order, uuid.UUID(created["id"]))
    order.expires_at = now() - timedelta(minutes=1)
    await db.commit()

    response = await client.get(f"/me/orders/{created['id']}", headers=buyer)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "expired"

    await db.refresh(standard)
    assert standard.reserved_count == 0


async def test_sold_out_refused(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, quantity=2)
    first_buyer = bearer(await register_user(client))
    second_buyer = bearer(await register_user(client))

    too_many = await client.post("/orders", headers=first_buyer, json=order_body(event, [(standard, 3)]))
    assert 400 <= too_many.status_code < 500, too_many.text

    ok = await client.post("/orders", headers=first_buyer, json=order_body(event, [(standard, 2)]))
    assert ok.status_code == 201, ok.text

    none_left = await client.post("/orders", headers=second_buyer, json=order_body(event, [(standard, 1)]))
    assert 400 <= none_left.status_code < 500, none_left.text

    await db.refresh(standard)
    assert standard.reserved_count == 2


async def test_max_per_order_enforced(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db, max_per_order=2)
    buyer = bearer(await register_user(client))

    response = await client.post("/orders", headers=buyer, json=order_body(event, [(standard, 3)]))
    assert 400 <= response.status_code < 500, response.text


async def test_attendee_names_required(client: AsyncClient, db: AsyncSession) -> None:
    event, named = await create_event_with_tickets(db, requires_attendee_name=True)
    buyer = bearer(await register_user(client))

    missing = await client.post("/orders", headers=buyer, json=order_body(event, [(named, 2)]))
    assert 400 <= missing.status_code < 500, missing.text

    ok = await client.post(
        "/orders", headers=buyer, json=order_body(event, [(named, 2, ["Awa Koné", "Yao Kouassi"])])
    )
    assert ok.status_code == 201, ok.text
    assert ok.json()["items"][0]["attendee_names"] == ["Awa Koné", "Yao Kouassi"]


async def test_order_not_visible_to_another_user(client: AsyncClient, db: AsyncSession) -> None:
    event, standard = await create_event_with_tickets(db)
    owner = bearer(await register_user(client))
    stranger = bearer(await register_user(client))
    order = (await client.post("/orders", headers=owner, json=order_body(event, [(standard, 1)]))).json()

    response = await client.get(f"/me/orders/{order['id']}", headers=stranger)
    assert response.status_code == 404, response.text