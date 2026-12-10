"""
Espace Business · Annonces : /business/announcements/...

Accès (gestion du lieu de l'annonce), création (brouillon ou publication immédiate),
liste filtrée, modification, publication, retrait.
Non-régression : une annonce publiée garde son image ; période contrôlée dès la création.
"""

import uuid
from datetime import UTC, datetime, timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import AnnouncementStatus, SpaceStatus
from app.core.utils import slugify
from tests import factories
from tests.helpers import bearer, error_code, register_user

LIEU_PUBLIE = "lieu publié (votre fiche doit d'abord être validée)"


async def _manager(client: AsyncClient) -> tuple[dict[str, str], str]:
    tokens = await register_user(client, account_type="establishment")
    return bearer(tokens), tokens["user"]["id"]


def _at(delta: timedelta) -> str:
    return (datetime.now(UTC) + delta).isoformat()


def _payload(space, **overrides) -> dict:  # noqa: ANN001
    data = {
        "space_id": str(space.id),
        "title": "Happy hour du jeudi",
        "type": "happy_hour",
        "description": "Cocktails à moitié prix.",
        "image_url": "https://example.com/annonce.jpg",
        "starts_at": _at(timedelta(hours=1)),
        "ends_at": _at(timedelta(days=3)),
        "is_free": False,
        "price_from": 2000,
    }
    data.update(overrides)
    return data


# ----------------------------------------------------------------------
# Accès
# ----------------------------------------------------------------------

async def test_visitor_cannot_use_business_announcements(client: AsyncClient) -> None:
    visitor = bearer(await register_user(client))
    response = await client.get("/business/announcements", headers=visitor)
    assert response.status_code == 403


async def test_announcement_of_another_space_is_forbidden(client: AsyncClient, db: AsyncSession) -> None:
    _, owner_id = await _manager(client)
    other, _ = await _manager(client)
    space = await factories.create_space(db, manager_id=owner_id)
    announcement = await factories.create_announcement(db, space)

    create = await client.post("/business/announcements", json=_payload(space), headers=other)
    assert create.status_code == 403
    assert error_code(create) == "not_space_manager"

    base = f"/business/announcements/{announcement.id}"
    for call in (
        client.get(base, headers=other),
        client.patch(base, json={"title": "Piratée"}, headers=other),
        client.post(f"{base}/withdraw", headers=other),
    ):
        response = await call
        assert response.status_code == 403, response.text


async def test_unknown_announcement_is_not_found(client: AsyncClient) -> None:
    headers, _ = await _manager(client)
    response = await client.get(f"/business/announcements/{uuid.uuid4()}", headers=headers)
    assert response.status_code == 404


# ----------------------------------------------------------------------
# Création
# ----------------------------------------------------------------------

async def test_create_is_a_draft_by_default(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    response = await client.post("/business/announcements", json=_payload(space), headers=headers)
    assert response.status_code == 201, response.text
    body = response.json()
    assert body["status"] == "draft"
    assert body["published_at"] is None
    assert body["slug"].startswith(slugify("Happy hour du jeudi"))
    assert body["space"]["id"] == str(space.id)
    assert body["price_from"] == 2000


async def test_create_and_publish_immediately(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    response = await client.post(
        "/business/announcements", json=_payload(space, publish=True), headers=headers
    )
    assert response.status_code == 201, response.text
    assert response.json()["status"] == "published"
    assert response.json()["published_at"] is not None


async def test_publish_on_creation_requires_image_and_published_space(
    client: AsyncClient, db: AsyncSession
) -> None:
    headers, user_id = await _manager(client)
    published = await factories.create_space(db, manager_id=user_id)
    draft_space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.DRAFT)

    no_image = await client.post(
        "/business/announcements", json=_payload(published, publish=True, image_url=None), headers=headers
    )
    assert error_code(no_image) == "announcement_incomplete"
    assert no_image.json()["error"]["details"]["missing"] == ["image"]

    unpublished_space = await client.post(
        "/business/announcements", json=_payload(draft_space, publish=True), headers=headers
    )
    assert error_code(unpublished_space) == "announcement_incomplete"
    assert unpublished_space.json()["error"]["details"]["missing"] == [LIEU_PUBLIE]


async def test_draft_is_allowed_on_a_space_under_review(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.PENDING_REVIEW)

    response = await client.post("/business/announcements", json=_payload(space), headers=headers)
    assert response.status_code == 201, response.text
    assert response.json()["status"] == "draft"


async def test_create_on_archived_space_is_refused(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.ARCHIVED)

    response = await client.post("/business/announcements", json=_payload(space), headers=headers)
    assert error_code(response) == "space_archived"


async def test_create_with_end_before_start_is_refused(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : la période n'était contrôlée qu'à la modification."""
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    payload = _payload(space, starts_at=_at(timedelta(days=2)), ends_at=_at(timedelta(days=1)))

    response = await client.post("/business/announcements", json=payload, headers=headers)
    assert response.status_code == 422, response.text


async def test_free_announcement_with_price_is_refused(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    refused = await client.post(
        "/business/announcements", json=_payload(space, is_free=True, price_from=5000), headers=headers
    )
    assert refused.status_code == 422
    assert error_code(refused) == "validation_error"

    free = await client.post(
        "/business/announcements", json=_payload(space, is_free=True, price_from=None), headers=headers
    )
    assert free.status_code == 201, free.text
    assert free.json()["is_free"] is True
    assert free.json()["price_from"] is None


async def test_unknown_categories_are_ignored(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    category = await factories.create_event_category(db)
    payload = _payload(space, event_category_ids=[str(category.id), str(uuid.uuid4())])

    response = await client.post("/business/announcements", json=payload, headers=headers)
    assert response.status_code == 201, response.text
    assert [c["id"] for c in response.json()["categories"]] == [str(category.id)]


# ----------------------------------------------------------------------
# Liste
# ----------------------------------------------------------------------

async def test_list_my_announcements_with_filters(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    _, other_id = await _manager(client)
    space_a = await factories.create_space(db, manager_id=user_id)
    space_b = await factories.create_space(db, manager_id=user_id)
    foreign = await factories.create_space(db, manager_id=other_id)
    await factories.create_announcement(db, space_a)
    draft = await factories.create_announcement(db, space_a, status=AnnouncementStatus.DRAFT)
    await factories.create_announcement(db, space_b)
    await factories.create_announcement(db, foreign)

    everything = (await client.get("/business/announcements", headers=headers)).json()
    assert everything["total"] == 3

    by_space = await client.get("/business/announcements", params={"space_id": str(space_a.id)}, headers=headers)
    assert by_space.json()["total"] == 2

    drafts = await client.get("/business/announcements", params={"status_filter": "draft"}, headers=headers)
    assert [item["id"] for item in drafts.json()["items"]] == [str(draft.id)]

    other_space = await client.get(
        "/business/announcements", params={"space_id": str(foreign.id)}, headers=headers
    )
    assert other_space.json()["total"] == 0


# ----------------------------------------------------------------------
# Modification
# ----------------------------------------------------------------------

async def test_update_title_and_switch_to_free(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space)
    announcement.price_from = 3000
    await db.commit()

    response = await client.patch(
        f"/business/announcements/{announcement.id}",
        json={"title": "Soirée gratuite", "is_free": True},
        headers=headers,
    )
    assert response.status_code == 200, response.text
    assert response.json()["title"] == "Soirée gratuite"
    assert response.json()["is_free"] is True
    assert response.json()["price_from"] is None


async def test_update_rejects_inconsistent_values(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space)
    url = f"/business/announcements/{announcement.id}"

    period = await client.patch(url, json={"ends_at": _at(timedelta(days=-10))}, headers=headers)
    assert error_code(period) == "invalid_period"

    announcement.is_free = True
    await db.commit()
    price = await client.patch(url, json={"price_from": 3000}, headers=headers)
    assert error_code(price) == "invalid_price"


async def test_published_announcement_keeps_its_image(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : PATCH image_url à null laissait une annonce publiée sans image."""
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space)
    url = f"/business/announcements/{announcement.id}"

    response = await client.patch(url, json={"image_url": None}, headers=headers)
    assert error_code(response) == "announcement_incomplete"

    current = (await client.get(url, headers=headers)).json()
    assert current["status"] == "published"
    assert current["image_url"] == "https://example.com/annonce.jpg"

    replaced = await client.patch(url, json={"image_url": "https://example.com/nouvelle.jpg"}, headers=headers)
    assert replaced.status_code == 200, replaced.text


async def test_draft_may_drop_its_image(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space, status=AnnouncementStatus.DRAFT)

    response = await client.patch(
        f"/business/announcements/{announcement.id}", json={"image_url": None}, headers=headers
    )
    assert response.status_code == 200, response.text
    assert response.json()["image_url"] is None


async def test_removed_announcement_cannot_be_updated_or_republished(
    client: AsyncClient, db: AsyncSession
) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space, status=AnnouncementStatus.REMOVED)
    url = f"/business/announcements/{announcement.id}"

    update = await client.patch(url, json={"title": "Retour"}, headers=headers)
    assert error_code(update) == "announcement_removed"

    publish = await client.post(f"{url}/publish", headers=headers)
    assert error_code(publish) == "invalid_status"


# ----------------------------------------------------------------------
# Publication et retrait
# ----------------------------------------------------------------------

async def test_publish_withdraw_republish_cycle(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space, status=AnnouncementStatus.DRAFT)
    url = f"/business/announcements/{announcement.id}"

    published = await client.post(f"{url}/publish", headers=headers)
    assert published.status_code == 200, published.text
    assert published.json()["status"] == "published"
    first_published_at = published.json()["published_at"]
    assert first_published_at is not None

    assert error_code(await client.post(f"{url}/publish", headers=headers)) == "invalid_status"

    withdrawn = await client.post(f"{url}/withdraw", headers=headers)
    assert withdrawn.status_code == 200, withdrawn.text
    assert withdrawn.json()["status"] == "withdrawn"
    assert withdrawn.json()["featured_until"] is None

    assert error_code(await client.post(f"{url}/withdraw", headers=headers)) == "invalid_status"

    republished = await client.post(f"{url}/publish", headers=headers)
    assert republished.json()["status"] == "published"
    assert republished.json()["published_at"] == first_published_at


async def test_ended_draft_cannot_be_published(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(
        db,
        space,
        status=AnnouncementStatus.DRAFT,
        starts_in=timedelta(days=-3),
        duration=timedelta(days=1),
    )

    response = await client.post(f"/business/announcements/{announcement.id}/publish", headers=headers)
    assert error_code(response) == "announcement_incomplete"
    assert response.json()["error"]["details"]["missing"] == ["date de fin dans le futur"]


async def test_publish_requires_a_published_space(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.SUSPENDED)
    announcement = await factories.create_announcement(db, space, status=AnnouncementStatus.DRAFT)

    response = await client.post(f"/business/announcements/{announcement.id}/publish", headers=headers)
    assert error_code(response) == "announcement_incomplete"
    assert response.json()["error"]["details"]["missing"] == [LIEU_PUBLIE]