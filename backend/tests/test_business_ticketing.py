"""
Espace Business · Billetterie : catégories de billets, commandes et billets d'un événement.

Accès (propriétaires et gestionnaires), création / modification des catégories (jauge, prix
verrouillé après une vente, quantité minimale, fenêtre de vente, désactivation), prix
« À partir de » de l'événement, commandes (répartition des montants) et billets (recherche).
Non-régression : réactiver une catégorie respecte la jauge ; catégorie payante réservée aux
organisateurs autorisés à vendre ; fenêtre de vente contrôlée dès la création.
"""

import uuid
from datetime import UTC, datetime, timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, OrganizerMemberRole
from tests import factories
from tests.helpers import bearer, error_code, register_user


async def _setup(client: AsyncClient, db: AsyncSession, *, level: int = 4, capacity: int | None = None):
    """Événement publié d'un organisateur (propriétaire, gestionnaire, contrôleur)."""
    owner = await register_user(client)
    manager = await register_user(client)
    controller = await register_user(client)
    organizer = await factories.create_organizer(db, verification_level=level, owner_id=owner["user"]["id"])
    await factories.add_organizer_member(db, organizer, manager["user"]["id"], role=OrganizerMemberRole.MANAGER)
    await factories.add_organizer_member(db, organizer, controller["user"]["id"])
    event = await factories.create_event(db, organizer=organizer, city=await factories.create_city(db))
    if capacity is not None:
        event.capacity = capacity
        await db.commit()
    headers = {"owner": bearer(owner), "manager": bearer(manager), "controller": bearer(controller)}
    return organizer, event, headers


def _type(**overrides) -> dict:
    data = {"name": "Standard", "price": 5000, "quantity": 100, "max_per_order": 10}
    data.update(overrides)
    return data


# ----------------------------------------------------------------------
# Accès
# ----------------------------------------------------------------------

async def test_only_owners_and_managers_manage_ticketing(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    stranger = bearer(await register_user(client))
    base = f"/business/events/{event.id}"

    for url in (f"{base}/ticket-types", f"{base}/orders", f"{base}/tickets"):
        by_controller = await client.get(url, headers=headers["controller"])
        assert by_controller.status_code == 403, url
        assert error_code(by_controller) == "insufficient_organizer_role"
        by_stranger = await client.get(url, headers=stranger)
        assert error_code(by_stranger) == "not_organizer_member", url

    assert (await client.get(f"{base}/ticket-types", headers=headers["manager"])).status_code == 200


async def test_unknown_ticket_type_is_not_found(client: AsyncClient, db: AsyncSession) -> None:
    _, _, headers = await _setup(client, db)
    response = await client.patch(f"/business/ticket-types/{uuid.uuid4()}", json={"name": "Nouveau nom"}, headers=headers["owner"])
    assert response.status_code == 404


# ----------------------------------------------------------------------
# Catégories
# ----------------------------------------------------------------------

async def test_create_types_and_event_pricing(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    url = f"/business/events/{event.id}/ticket-types"

    vip = await client.post(url, json=_type(name=" VIP ", price=15000, quantity=50), headers=headers["manager"])
    assert vip.status_code == 201, vip.text
    assert vip.json()["name"] == "VIP"
    assert vip.json()["available"] == 50
    assert vip.json()["availability"] == "available"

    await client.post(url, json=_type(name="Standard", price=5000), headers=headers["manager"])
    await client.post(url, json=_type(name="Invitation", price=0, quantity=20), headers=headers["manager"])

    # set_pricing écrit par UPDATE en base : on relit l'événement (la session de test le garde en mémoire)
    await db.refresh(event)
    assert event.price_from == 5000  # plus petit prix payant
    assert event.is_free is False

    listed = (await client.get(url, headers=headers["owner"])).json()
    assert {t["name"] for t in listed} == {"VIP", "Standard", "Invitation"}


async def test_free_only_event_is_marked_free(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    await client.post(
        f"/business/events/{event.id}/ticket-types", json=_type(name="Entrée libre", price=0), headers=headers["owner"]
    )

    await db.refresh(event)
    assert event.is_free is True
    assert event.price_from is None


async def test_paid_type_requires_an_organizer_allowed_to_sell(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : un organisateur non vérifié affichait un prix que personne ne pouvait payer."""
    _, event, headers = await _setup(client, db, level=2)
    url = f"/business/events/{event.id}/ticket-types"

    paid = await client.post(url, json=_type(price=5000), headers=headers["owner"])
    assert error_code(paid) == "organizer_not_verified"

    free = await client.post(url, json=_type(price=0), headers=headers["owner"])
    assert free.status_code == 201, free.text

    made_paid = await client.patch(f"/business/ticket-types/{free.json()['id']}", json={"price": 2000}, headers=headers["owner"])
    assert error_code(made_paid) == "organizer_not_verified"


async def test_capacity_is_enforced(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db, capacity=100)
    url = f"/business/events/{event.id}/ticket-types"

    first = await client.post(url, json=_type(quantity=80), headers=headers["owner"])
    assert first.status_code == 201, first.text

    over = await client.post(url, json=_type(name="VIP", quantity=30), headers=headers["owner"])
    assert error_code(over) == "capacity_exceeded"

    raised = await client.patch(f"/business/ticket-types/{first.json()['id']}", json={"quantity": 120}, headers=headers["owner"])
    assert error_code(raised) == "capacity_exceeded"


async def test_reactivation_respects_capacity(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : une catégorie inactive ne compte pas dans la jauge, et la réactiver la dépassait."""
    _, event, headers = await _setup(client, db, capacity=100)
    url = f"/business/events/{event.id}/ticket-types"

    early = (await client.post(url, json=_type(name="Prévente", quantity=60), headers=headers["owner"])).json()
    await client.patch(f"/business/ticket-types/{early['id']}", json={"is_active": False}, headers=headers["owner"])
    regular = await client.post(url, json=_type(name="Standard", quantity=60), headers=headers["owner"])
    assert regular.status_code == 201, regular.text

    reactivated = await client.patch(f"/business/ticket-types/{early['id']}", json={"is_active": True}, headers=headers["owner"])
    assert error_code(reactivated) == "capacity_exceeded"


async def test_price_is_locked_after_a_sale(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    ticket_type = await factories.create_ticket_type(db, event, price=5000, quantity=100)
    ticket_type.sold_count = 3
    ticket_type.reserved_count = 2
    await db.commit()
    url = f"/business/ticket-types/{ticket_type.id}"

    price = await client.patch(url, json={"price": 6000}, headers=headers["owner"])
    assert error_code(price) == "price_locked"

    same_price = await client.patch(url, json={"price": 5000, "name": "Standard+"}, headers=headers["owner"])
    assert same_price.status_code == 200, same_price.text

    too_low = await client.patch(url, json={"quantity": 4}, headers=headers["owner"])
    assert error_code(too_low) == "quantity_too_low"

    lowered = await client.patch(url, json={"quantity": 5}, headers=headers["owner"])
    assert lowered.status_code == 200, lowered.text
    assert lowered.json()["available"] == 0
    assert lowered.json()["availability"] == "sold_out"


async def test_sales_window_is_checked_on_create_and_update(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    start = datetime.now(UTC) + timedelta(days=1)
    inverted = {"sales_start_at": start.isoformat(), "sales_end_at": (start - timedelta(hours=1)).isoformat()}

    created = await client.post(f"/business/events/{event.id}/ticket-types", json=_type(**inverted), headers=headers["owner"])
    assert created.status_code == 422, created.text

    ticket_type = await factories.create_ticket_type(db, event)
    updated = await client.patch(f"/business/ticket-types/{ticket_type.id}", json=inverted, headers=headers["owner"])
    assert error_code(updated) == "invalid_period"


async def test_deactivated_type_leaves_sale_and_pricing(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    url = f"/business/events/{event.id}/ticket-types"
    cheap = (await client.post(url, json=_type(name="Early", price=3000), headers=headers["owner"])).json()
    await client.post(url, json=_type(name="Standard", price=5000), headers=headers["owner"])

    off = await client.patch(f"/business/ticket-types/{cheap['id']}", json={"is_active": False}, headers=headers["owner"])
    assert off.status_code == 200, off.text
    assert off.json()["availability"] == "ended"

    await db.refresh(event)
    assert event.price_from == 5000


async def test_cancelled_event_ticketing_is_frozen(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    ticket_type = await factories.create_ticket_type(db, event)
    event.status = EventStatus.CANCELLED
    await db.commit()

    created = await client.post(f"/business/events/{event.id}/ticket-types", json=_type(), headers=headers["owner"])
    assert error_code(created) == "invalid_status"
    updated = await client.patch(f"/business/ticket-types/{ticket_type.id}", json={"name": "Autre"}, headers=headers["owner"])
    assert error_code(updated) == "invalid_status"


# ----------------------------------------------------------------------
# Commandes et billets
# ----------------------------------------------------------------------

async def _buy(client: AsyncClient, event, ticket_type, *, buyer: dict, quantity: int, names: list[str] | None = None):  # noqa: ANN001, ANN202
    response = await client.post(
        "/orders",
        json={
            "event_id": str(event.id),
            "idempotency_key": uuid.uuid4().hex,
            "items": [{"ticket_type_id": str(ticket_type.id), "quantity": quantity, "attendee_names": names}],
        },
        headers=bearer(buyer),
    )
    assert response.status_code in (200, 201), response.text
    return response.json()


async def test_event_orders_with_amounts_and_filter(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    free = await factories.create_ticket_type(db, event, name="Invitation", price=0)
    paid = await factories.create_ticket_type(db, event, name="Standard", price=5000)
    awa = await register_user(client, full_name="Awa Koné")
    yao = await register_user(client, full_name="Yao Kouassi")
    await _buy(client, event, free, buyer=awa, quantity=2)
    await _buy(client, event, paid, buyer=yao, quantity=1)

    orders = (await client.get(f"/business/events/{event.id}/orders", headers=headers["manager"])).json()
    assert orders["total"] == 2
    by_buyer = {o["buyer_name"]: o for o in orders["items"]}
    assert by_buyer["Awa Koné"]["status"] == "paid"
    assert by_buyer["Awa Koné"]["subtotal"] == 0
    assert by_buyer["Yao Kouassi"]["status"] == "pending"
    assert by_buyer["Yao Kouassi"]["subtotal"] == 5000
    assert by_buyer["Yao Kouassi"]["buyer_phone"] == yao["user"]["phone"]
    for order in orders["items"]:
        assert order["subtotal"] == order["commission_amount"] + order["payment_fee_amount"] + order["net_amount"]

    paid_only = await client.get(
        f"/business/events/{event.id}/orders", params={"status_filter": "paid"}, headers=headers["manager"]
    )
    assert [o["buyer_name"] for o in paid_only.json()["items"]] == ["Awa Koné"]


async def test_event_tickets_search(client: AsyncClient, db: AsyncSession) -> None:
    _, event, headers = await _setup(client, db)
    named = await factories.create_ticket_type(db, event, name="Invitation", price=0, requires_attendee_name=True)
    buyer = await register_user(client, full_name="Awa Koné")
    await _buy(client, event, named, buyer=buyer, quantity=2, names=["Mariam Touré", "Ibrahim Diallo"])
    url = f"/business/events/{event.id}/tickets"

    everything = (await client.get(url, headers=headers["owner"])).json()
    assert everything["total"] == 2
    assert {t["ticket_type_name"] for t in everything["items"]} == {"Invitation"}
    assert all(t["buyer_name"] == "Awa Koné" and t["status"] == "valid" for t in everything["items"])

    by_attendee = (await client.get(url, params={"q": "mariam"}, headers=headers["owner"])).json()
    assert [t["attendee_name"] for t in by_attendee["items"]] == ["Mariam Touré"]

    code = everything["items"][0]["code"]
    by_code = (await client.get(url, params={"q": code.lower()}, headers=headers["owner"])).json()
    assert [t["code"] for t in by_code["items"]] == [code]

    by_buyer = (await client.get(url, params={"q": "koné"}, headers=headers["owner"])).json()
    assert by_buyer["total"] == 2

    used = (await client.get(url, params={"status_filter": "used"}, headers=headers["owner"])).json()
    assert used["total"] == 0


async def test_orders_are_isolated_between_organizers(client: AsyncClient, db: AsyncSession) -> None:
    _, event, _ = await _setup(client, db)
    _, _, other_headers = await _setup(client, db)

    response = await client.get(f"/business/events/{event.id}/orders", headers=other_headers["owner"])
    assert response.status_code == 403
    assert error_code(response) == "not_organizer_member"