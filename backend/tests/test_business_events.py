"""
Espace Business · Événements : /business/events/...

Accès (propriétaires et gestionnaires ; contrôleurs exclus), création en brouillon (lieu libre ou
lieu PLAN SHAP publié), liste filtrée, modification, soumission à validation, annulation
(propriétaire), clôture.
Non-régression : un événement publié ou en attente ne peut pas perdre affiche, description,
GPS ou catégories.
"""

import uuid
from datetime import UTC, datetime, timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, OrganizerMemberRole, OrganizerStatus, SpaceStatus
from app.core.utils import slugify
from tests import factories
from tests.helpers import bearer, error_code, register_user


def _at(delta: timedelta) -> datetime:
    return datetime.now(UTC) + delta


async def _team(client: AsyncClient, db: AsyncSession):
    """Organisateur (niveau 4) avec propriétaire, gestionnaire, contrôleur ; ville de test."""
    owner = await register_user(client)
    manager = await register_user(client)
    controller = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    await factories.add_organizer_member(db, organizer, manager["user"]["id"], role=OrganizerMemberRole.MANAGER)
    await factories.add_organizer_member(db, organizer, controller["user"]["id"])
    city = await factories.create_city(db)
    return organizer, city, {"owner": bearer(owner), "manager": bearer(manager), "controller": bearer(controller)}


def _payload(organizer, city, **overrides) -> dict:  # noqa: ANN001
    starts = _at(timedelta(days=10)).replace(hour=20, minute=0, second=0, microsecond=0)
    data = {
        "organizer_id": str(organizer.id),
        "title": "Nuit du Zouglou",
        "starts_at": starts.isoformat(),
        "ends_at": (starts + timedelta(hours=5)).isoformat(),
        "venue_name": "Espace Ficgayo",
        "city_id": str(city.id),
        "coordinates": {"latitude": 5.33, "longitude": -4.07},
    }
    data.update(overrides)
    return data


# ----------------------------------------------------------------------
# Accès et création
# ----------------------------------------------------------------------

async def test_controller_and_stranger_cannot_create(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    stranger = bearer(await register_user(client))

    by_controller = await client.post("/business/events", json=_payload(organizer, city), headers=team["controller"])
    assert by_controller.status_code == 403
    assert error_code(by_controller) == "insufficient_organizer_role"

    by_stranger = await client.post("/business/events", json=_payload(organizer, city), headers=stranger)
    assert by_stranger.status_code == 403
    assert error_code(by_stranger) == "not_organizer_member"


async def test_create_with_free_venue_is_a_draft(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    payload = _payload(organizer, city)

    response = await client.post("/business/events", json=payload, headers=team["manager"])
    assert response.status_code == 201, response.text
    body = response.json()
    assert body["status"] == "draft"
    assert body["venue"]["name"] == "Espace Ficgayo"
    assert body["venue"]["space_id"] is None
    assert body["coordinates"] == {"latitude": 5.33, "longitude": -4.07}
    # Identifiants de la localisation, pour le formulaire du dashboard
    assert body["city_id"] == str(city.id)
    assert body["commune_id"] is None
    assert body["neighborhood_id"] is None
    day = datetime.fromisoformat(payload["starts_at"]).astimezone(UTC).strftime("%d-%m-%Y")
    assert body["slug"].startswith(slugify(f"Nuit du Zouglou {day}"))


async def test_create_at_published_space_copies_its_venue(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    space = await factories.create_space(db, city=city, name="Maquis du Port")
    payload = _payload(organizer, city, space_id=str(space.id), venue_name=None, city_id=None, coordinates=None)

    response = await client.post("/business/events", json=payload, headers=team["owner"])
    assert response.status_code == 201, response.text
    venue = response.json()["venue"]
    assert venue["name"] == "Maquis du Port"
    assert venue["space_id"] == str(space.id)
    assert venue["space_slug"] == space.slug
    assert response.json()["coordinates"] is not None
    assert response.json()["city_id"] == str(space.city_id)


async def test_create_at_unpublished_space_is_refused(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    space = await factories.create_space(db, city=city, status=SpaceStatus.DRAFT)

    response = await client.post(
        "/business/events", json=_payload(organizer, city, space_id=str(space.id)), headers=team["owner"]
    )
    assert response.status_code == 404


async def test_free_venue_needs_a_name_and_a_city(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)

    response = await client.post(
        "/business/events", json=_payload(organizer, city, venue_name=None), headers=team["owner"]
    )
    assert response.status_code == 422
    assert error_code(response) == "validation_error"


async def test_suspended_organizer_cannot_create(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    organizer.status = OrganizerStatus.SUSPENDED
    await db.commit()

    response = await client.post("/business/events", json=_payload(organizer, city), headers=team["owner"])
    assert error_code(response) == "organizer_suspended"


# ----------------------------------------------------------------------
# Liste
# ----------------------------------------------------------------------

async def test_list_my_events_with_filters(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    other = await factories.create_organizer(db)
    draft = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT)
    await factories.create_event(db, organizer=organizer, city=city)
    await factories.create_event(db, organizer=other, city=city)

    everything = (await client.get("/business/events", headers=team["manager"])).json()
    assert everything["total"] == 2

    drafts = await client.get("/business/events", params={"status_filter": "draft"}, headers=team["manager"])
    assert [item["id"] for item in drafts.json()["items"]] == [str(draft.id)]

    by_other = await client.get("/business/events", params={"organizer_id": str(other.id)}, headers=team["manager"])
    assert by_other.json()["total"] == 0

    # Les contrôleurs passent par /scan : aucun événement dans l'espace business
    assert (await client.get("/business/events", headers=team["controller"])).json()["total"] == 0


# ----------------------------------------------------------------------
# Modification
# ----------------------------------------------------------------------

async def test_update_title_and_refuse_inverted_period(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    event = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT)
    url = f"/business/events/{event.id}"

    renamed = await client.patch(url, json={"title": "  Nuit du Coupé-Décalé "}, headers=team["manager"])
    assert renamed.status_code == 200, renamed.text
    assert renamed.json()["title"] == "Nuit du Coupé-Décalé"

    inverted = await client.patch(
        url, json={"ends_at": (event.starts_at - timedelta(hours=1)).isoformat()}, headers=team["manager"]
    )
    assert error_code(inverted) == "invalid_period"


async def test_free_venue_coordinates_can_be_changed(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : des coordonnées envoyées en PATCH (dict après model_dump) faisaient planter."""
    organizer, city, team = await _team(client, db)
    event = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT)

    response = await client.patch(
        f"/business/events/{event.id}",
        json={"coordinates": {"latitude": 5.25, "longitude": -3.95}},
        headers=team["owner"],
    )
    assert response.status_code == 200, response.text
    assert response.json()["coordinates"] == {"latitude": 5.25, "longitude": -3.95}


async def test_published_event_cannot_lose_required_information(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : PATCH cover_url à null ou sans catégorie laissait un événement publié incomplet."""
    organizer, city, team = await _team(client, db)
    category = await factories.create_event_category(db)
    event = await factories.create_event(db, organizer=organizer, city=city, complete=True, category=category)
    url = f"/business/events/{event.id}"

    no_cover = await client.patch(url, json={"cover_url": None}, headers=team["owner"])
    assert error_code(no_cover) == "event_incomplete"
    assert no_cover.json()["error"]["details"]["missing"] == ["affiche"]

    no_category = await client.patch(url, json={"event_category_ids": []}, headers=team["owner"])
    assert error_code(no_category) == "event_incomplete"
    assert no_category.json()["error"]["details"]["missing"] == ["au moins une catégorie"]

    current = (await client.get(url, headers=team["owner"])).json()
    assert current["status"] == "published"
    assert current["cover_url"] == "https://example.com/affiche.jpg"
    assert [c["id"] for c in current["categories"]] == [str(category.id)]

    allowed = await client.patch(url, json={"description": "Programme mis à jour."}, headers=team["owner"])
    assert allowed.status_code == 200, allowed.text


async def test_draft_may_stay_incomplete(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    event = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT, complete=True)

    response = await client.patch(f"/business/events/{event.id}", json={"cover_url": None}, headers=team["owner"])
    assert response.status_code == 200, response.text
    assert response.json()["cover_url"] is None


# ----------------------------------------------------------------------
# Soumission
# ----------------------------------------------------------------------

async def test_submit_incomplete_draft_lists_missing(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    event = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT)

    response = await client.post(f"/business/events/{event.id}/submit", headers=team["manager"])
    assert error_code(response) == "event_incomplete"
    assert set(response.json()["error"]["details"]["missing"]) == {"affiche", "description", "au moins une catégorie"}


async def test_submit_past_event_is_refused(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    category = await factories.create_event_category(db)
    event = await factories.create_event(
        db,
        organizer=organizer,
        city=city,
        status=EventStatus.DRAFT,
        complete=True,
        category=category,
        starts_in=timedelta(days=-1),
    )

    response = await client.post(f"/business/events/{event.id}/submit", headers=team["owner"])
    assert error_code(response) == "event_incomplete"
    assert response.json()["error"]["details"]["missing"] == ["date de début dans le futur"]


async def test_submit_complete_draft_once(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    category = await factories.create_event_category(db)
    event = await factories.create_event(
        db, organizer=organizer, city=city, status=EventStatus.DRAFT, complete=True, category=category
    )
    url = f"/business/events/{event.id}/submit"

    submitted = await client.post(url, headers=team["manager"])
    assert submitted.status_code == 200, submitted.text
    assert submitted.json()["status"] == "pending_review"
    assert submitted.json()["submitted_at"] is not None

    assert error_code(await client.post(url, headers=team["manager"])) == "invalid_status"


# ----------------------------------------------------------------------
# Annulation et clôture
# ----------------------------------------------------------------------

async def test_cancel_is_reserved_to_owner_and_freezes_event(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    event = await factories.create_event(db, organizer=organizer, city=city)
    url = f"/business/events/{event.id}"
    reason = {"reason": "Artiste indisponible"}

    by_manager = await client.post(f"{url}/cancel", json=reason, headers=team["manager"])
    assert by_manager.status_code == 403
    assert error_code(by_manager) == "insufficient_organizer_role"

    too_short = await client.post(f"{url}/cancel", json={"reason": "non"}, headers=team["owner"])
    assert too_short.status_code == 422

    cancelled = await client.post(f"{url}/cancel", json=reason, headers=team["owner"])
    assert cancelled.status_code == 200, cancelled.text
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["cancellation_reason"] == "Artiste indisponible"
    assert cancelled.json()["cancelled_at"] is not None

    assert error_code(await client.post(f"{url}/cancel", json=reason, headers=team["owner"])) == "invalid_status"
    assert error_code(await client.patch(url, json={"title": "Retour"}, headers=team["owner"])) == "invalid_status"


async def test_close_only_after_the_end(client: AsyncClient, db: AsyncSession) -> None:
    organizer, city, team = await _team(client, db)
    upcoming = await factories.create_event(db, organizer=organizer, city=city)
    ended = await factories.create_event(
        db, organizer=organizer, city=city, starts_in=timedelta(hours=-5), duration=timedelta(hours=2)
    )
    draft = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.DRAFT)

    not_ended = await client.post(f"/business/events/{upcoming.id}/close", headers=team["manager"])
    assert error_code(not_ended) == "event_not_ended"

    closed = await client.post(f"/business/events/{ended.id}/close", headers=team["manager"])
    assert closed.status_code == 200, closed.text
    assert closed.json()["status"] == "closed"

    assert error_code(await client.post(f"/business/events/{draft.id}/close", headers=team["manager"])) == "invalid_status"


async def test_unknown_event_is_not_found(client: AsyncClient, db: AsyncSession) -> None:
    _, _, team = await _team(client, db)
    response = await client.get(f"/business/events/{uuid.uuid4()}", headers=team["owner"])
    assert response.status_code == 404