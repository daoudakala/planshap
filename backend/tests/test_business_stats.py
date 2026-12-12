"""
Statistiques des professionnels : événement, tableau de bord organisateur, lieu.
Vues mesurées par les vraies routes publiques (Redis pour les visiteurs uniques),
ventes issues de vraies commandes payées.
"""

import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, OrganizerMemberRole
from app.core.filters import local_now
from app.modules.favorites.models import FavoriteSpace
from app.modules.stats.models import AnnouncementDailyView
from tests import factories
from tests.helpers import bearer, error_code, register_user
from tests.purchases import buy

PRICE = 5000


async def _setup(client: AsyncClient, db: AsyncSession):
    owner = await register_user(client)
    controller = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    await factories.add_organizer_member(db, organizer, controller["user"]["id"], role=OrganizerMemberRole.CONTROLLER)
    city = await factories.create_city(db)
    event = await factories.create_event(db, organizer=organizer, city=city)
    ticket_type = await factories.create_ticket_type(db, event, price=PRICE, quantity=100)
    return {
        "organizer": organizer,
        "event": event,
        "ticket_type": ticket_type,
        "owner": bearer(owner),
        "controller": bearer(controller),
    }


def _today() -> str:
    return local_now().date().isoformat()


# ----------------------------------------------------------------------
# Événement
# ----------------------------------------------------------------------

async def test_event_views_count_unique_visitors(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    viewer = bearer(await register_user(client))

    for headers in ({}, {}, viewer):  # anonyme deux fois (même empreinte), puis un compte
        assert (await client.get(f"/events/{ctx['event'].slug}", headers=headers)).status_code == 200

    stats = await client.get(f"/business/events/{ctx['event'].id}/stats", params={"days": 7}, headers=ctx["owner"])
    assert stats.status_code == 200, stats.text
    body = stats.json()
    assert body["views"] == 3
    assert body["visitors"] == 2
    assert len(body["daily"]) == 7  # jours vides inclus
    assert body["daily"][-1]["day"] == _today()
    assert body["daily"][-1]["views"] == 3
    assert all(point["views"] == 0 for point in body["daily"][:-1])


async def test_event_sales_conversion_and_ticket_types(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    for _ in range(2):  # deux visiteurs distincts (comptes)
        visitor = bearer(await register_user(client))
        await client.get(f"/events/{ctx['event'].slug}", headers=visitor)
    buyer = bearer(await register_user(client))
    await buy(client, buyer, ctx["event"], ctx["ticket_type"], quantity=2)

    body = (await client.get(f"/business/events/{ctx['event'].id}/stats", headers=ctx["owner"])).json()
    assert body["period_days"] == 30
    assert body["paid_orders"] == 1
    assert body["tickets_sold"] == 2
    assert body["revenue"] == 2 * PRICE
    assert body["conversion_rate"] == 50.0  # 1 commande payée / 2 visiteurs
    assert body["total_tickets_sold"] == 2
    assert body["total_revenue"] == 2 * PRICE
    assert body["daily"][-1]["tickets_sold"] == 2
    assert body["daily"][-1]["revenue"] == 2 * PRICE
    [by_type] = body["by_ticket_type"]
    assert (by_type["sold"], by_type["revenue"], by_type["fill_rate"]) == (2, 2 * PRICE, 2.0)


async def test_event_stats_access(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    url = f"/business/events/{ctx['event'].id}/stats"

    by_controller = await client.get(url, headers=ctx["controller"])
    assert by_controller.status_code == 403
    assert error_code(by_controller) == "insufficient_organizer_role"

    assert (await client.get(f"/business/events/{uuid.uuid4()}/stats", headers=ctx["owner"])).status_code == 404

    for days in (0, 366):
        out_of_range = await client.get(url, params={"days": days}, headers=ctx["owner"])
        assert out_of_range.status_code == 422


async def test_no_visitor_means_no_conversion_rate(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    body = (await client.get(f"/business/events/{ctx['event'].id}/stats", headers=ctx["owner"])).json()
    assert body["visitors"] == 0
    assert body["conversion_rate"] is None


# ----------------------------------------------------------------------
# Organisateur
# ----------------------------------------------------------------------

async def test_organizer_dashboard(client: AsyncClient, db: AsyncSession) -> None:
    ctx = await _setup(client, db)
    city = await factories.create_city(db)
    draft = await factories.create_event(
        db, organizer=ctx["organizer"], city=city, title="Brouillon", status=EventStatus.DRAFT
    )
    buyer = bearer(await register_user(client))
    await buy(client, buyer, ctx["event"], ctx["ticket_type"], quantity=3)
    await client.get(f"/events/{ctx['event'].slug}")

    url = f"/business/organizers/{ctx['organizer'].id}/dashboard"
    response = await client.get(url, params={"days": 7}, headers=ctx["owner"])
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["period_days"] == 7
    assert body["active_events"] == 1  # le brouillon n'est pas actif
    upcoming = {event["id"]: event for event in body["upcoming_events"]}
    assert set(upcoming) == {str(ctx["event"].id), str(draft.id)}
    assert upcoming[str(ctx["event"].id)]["tickets_sold"] == 3
    assert body["total_tickets_sold"] == 3
    assert body["tickets_sold"] == 3
    assert body["revenue"] == 3 * PRICE
    assert body["views"] == 1
    assert len(body["daily"]) == 7

    balance = (await client.get(f"/business/organizers/{ctx['organizer'].id}/finance/balance", headers=ctx["owner"])).json()
    assert body["balance"] == balance

    by_controller = await client.get(url, headers=ctx["controller"])
    assert by_controller.status_code == 403


# ----------------------------------------------------------------------
# Lieu
# ----------------------------------------------------------------------

async def test_space_stats(client: AsyncClient, db: AsyncSession) -> None:
    manager = await register_user(client)
    space = await factories.create_space(db, manager_id=manager["user"]["id"])
    announcement = await factories.create_announcement(db, space)
    fan = await register_user(client)
    db.add(FavoriteSpace(user_id=uuid.UUID(fan["user"]["id"]), space_id=space.id))
    db.add(AnnouncementDailyView(announcement_id=announcement.id, day=local_now().date(), views=4, visitors=3))
    await db.commit()

    for _ in range(2):
        assert (await client.get(f"/spaces/{space.slug}")).status_code == 200

    response = await client.get(f"/business/spaces/{space.id}/stats", params={"days": 14}, headers=bearer(manager))
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["name"] == space.name
    assert (body["views"], body["visitors"]) == (2, 1)
    assert body["favorites"] == 1
    assert body["announcement_views"] == 4
    assert body["new_reviews"] == 0
    assert len(body["daily"]) == 14
    assert body["daily"][-1]["views"] == 2


async def test_space_stats_access(client: AsyncClient, db: AsyncSession) -> None:
    manager = await register_user(client)
    space = await factories.create_space(db, manager_id=manager["user"]["id"])
    stranger = bearer(await register_user(client))

    refused = await client.get(f"/business/spaces/{space.id}/stats", headers=stranger)
    assert refused.status_code == 403
    assert error_code(refused) == "not_space_manager"

    unknown = await client.get(f"/business/spaces/{uuid.uuid4()}/stats", headers=bearer(manager))
    assert unknown.status_code == 404