"""
Espace Business · Lieux : /business/spaces/...

Accès (rôle space_manager + gestion du lieu), création en brouillon, liste,
modification, soumission à validation, galerie.
Non-régression : une fiche publiée ne perd pas un champ exigé ; ordre de galerie sans doublon.
"""

import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import SpaceManagerRole, SpaceStatus
from app.core.utils import slugify
from tests import factories
from tests.helpers import bearer, error_code, register_user

COORDS = {"latitude": 5.3364, "longitude": -4.0267}


async def _manager(client: AsyncClient) -> tuple[dict[str, str], str]:
    """Compte Établissement : (en-têtes, identifiant utilisateur)."""
    tokens = await register_user(client, account_type="establishment")
    return bearer(tokens), tokens["user"]["id"]


def _payload(city, category, **overrides) -> dict:  # noqa: ANN001
    data = {
        "name": "Maquis du Port",
        "category_id": str(category.id),
        "city_id": str(city.id),
        "description": "Poisson braisé au bord de la lagune.",
        "cover_url": "https://example.com/cover.jpg",
        "address": "Boulevard de la Lagune",
        "coordinates": COORDS,
        "phone": "+2250700001111",
        "opening_hours": [{"day_of_week": 0, "opens_at": "08:00:00", "closes_at": "22:00:00"}],
    }
    data.update(overrides)
    return data


# ----------------------------------------------------------------------
# Accès
# ----------------------------------------------------------------------

async def test_visitor_cannot_use_business_spaces(client: AsyncClient) -> None:
    visitor = bearer(await register_user(client))
    response = await client.get("/business/spaces", headers=visitor)
    assert response.status_code == 403


async def test_space_of_another_manager_is_forbidden(client: AsyncClient, db: AsyncSession) -> None:
    _, owner_id = await _manager(client)
    other, _ = await _manager(client)
    space = await factories.create_space(db, manager_id=owner_id)
    media = (await factories.create_space_media(db, space))[0]

    calls = [
        client.get(f"/business/spaces/{space.id}", headers=other),
        client.patch(f"/business/spaces/{space.id}", json={"name": "Piraté"}, headers=other),
        client.post(f"/business/spaces/{space.id}/submit", headers=other),
        client.post(f"/business/spaces/{space.id}/media", json={"url": "https://x.y/z.jpg"}, headers=other),
        client.delete(f"/business/spaces/{space.id}/media/{media.id}", headers=other),
    ]
    for call in calls:
        response = await call
        assert response.status_code == 403, response.text
        assert error_code(response) == "not_space_manager"


async def test_unknown_space_is_not_found(client: AsyncClient) -> None:
    headers, _ = await _manager(client)
    response = await client.get(f"/business/spaces/{uuid.uuid4()}", headers=headers)
    assert response.status_code == 404


async def test_editor_has_access_with_its_role(client: AsyncClient, db: AsyncSession) -> None:
    _, owner_id = await _manager(client)
    editor, editor_id = await _manager(client)
    space = await factories.create_space(db, manager_id=owner_id)
    await factories.add_space_manager(db, space, editor_id, role=SpaceManagerRole.EDITOR)

    response = await client.get(f"/business/spaces/{space.id}", headers=editor)
    assert response.status_code == 200
    assert response.json()["my_role"] == "editor"


# ----------------------------------------------------------------------
# Création et liste
# ----------------------------------------------------------------------

async def test_create_space_as_draft_owned_by_creator(client: AsyncClient, db: AsyncSession) -> None:
    headers, _ = await _manager(client)
    city = await factories.create_city(db)
    category = await factories.create_category(db)

    response = await client.post("/business/spaces", json=_payload(city, category), headers=headers)
    assert response.status_code == 201, response.text
    body = response.json()
    assert body["status"] == "draft"
    assert body["my_role"] == "owner"
    assert body["slug"].startswith(slugify("Maquis du Port"))
    assert body["coordinates"]["latitude"] == COORDS["latitude"]
    assert len(body["opening_hours"]) == 1
    assert body["published_at"] is None

    listing = await client.get("/business/spaces", headers=headers)
    assert listing.json()["total"] == 1
    assert listing.json()["items"][0]["id"] == body["id"]


async def test_create_space_with_unknown_category(client: AsyncClient, db: AsyncSession) -> None:
    headers, _ = await _manager(client)
    city = await factories.create_city(db)
    category = await factories.create_category(db)
    payload = _payload(city, category, category_id=str(uuid.uuid4()))

    response = await client.post("/business/spaces", json=payload, headers=headers)
    assert error_code(response) == "invalid_category"


async def test_list_shows_only_my_non_archived_spaces(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    _, other_id = await _manager(client)
    mine = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.DRAFT)
    await factories.create_space(db, manager_id=user_id, status=SpaceStatus.ARCHIVED)
    await factories.create_space(db, manager_id=other_id)

    body = (await client.get("/business/spaces", headers=headers)).json()
    assert body["total"] == 1
    assert [item["id"] for item in body["items"]] == [str(mine.id)]


# ----------------------------------------------------------------------
# Modification
# ----------------------------------------------------------------------

async def test_rename_keeps_slug(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    slug = space.slug

    response = await client.patch(
        f"/business/spaces/{space.id}", json={"name": "  Nouveau nom  "}, headers=headers
    )
    assert response.status_code == 200, response.text
    assert response.json()["name"] == "Nouveau nom"
    assert response.json()["slug"] == slug


async def test_archived_space_cannot_be_updated(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.ARCHIVED)

    response = await client.patch(f"/business/spaces/{space.id}", json={"name": "Retour"}, headers=headers)
    assert error_code(response) == "space_archived"


async def test_published_space_cannot_lose_a_required_field(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : PATCH cover_url / coordinates à null laissait une fiche publiée incomplète."""
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    response = await client.patch(f"/business/spaces/{space.id}", json={"cover_url": None}, headers=headers)
    assert error_code(response) == "space_incomplete"
    assert response.json()["error"]["details"]["missing"] == ["image de couverture"]

    response = await client.patch(f"/business/spaces/{space.id}", json={"coordinates": None}, headers=headers)
    assert error_code(response) == "space_incomplete"
    assert response.json()["error"]["details"]["missing"] == ["coordonnées GPS"]

    current = (await client.get(f"/business/spaces/{space.id}", headers=headers)).json()
    assert current["status"] == "published"
    assert current["cover_url"] == "https://example.com/cover.jpg"
    assert current["coordinates"] is not None


async def test_published_space_accepts_other_changes(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    response = await client.patch(
        f"/business/spaces/{space.id}",
        json={"description": "Nouvelle carte.", "phone": None, "whatsapp": "+2250500002222"},
        headers=headers,
    )
    assert response.status_code == 200, response.text
    assert response.json()["description"] == "Nouvelle carte."
    assert response.json()["status"] == "published"


async def test_draft_space_may_stay_incomplete(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.DRAFT)

    response = await client.patch(f"/business/spaces/{space.id}", json={"cover_url": None}, headers=headers)
    assert response.status_code == 200, response.text
    assert response.json()["cover_url"] is None


# ----------------------------------------------------------------------
# Soumission à validation
# ----------------------------------------------------------------------

async def test_submit_incomplete_draft_lists_missing_fields(client: AsyncClient, db: AsyncSession) -> None:
    headers, _ = await _manager(client)
    city = await factories.create_city(db)
    category = await factories.create_category(db)
    payload = _payload(city, category, description=None, cover_url=None, coordinates=None, phone=None)
    space_id = (await client.post("/business/spaces", json=payload, headers=headers)).json()["id"]

    response = await client.post(f"/business/spaces/{space_id}/submit", headers=headers)
    assert error_code(response) == "space_incomplete"
    assert set(response.json()["error"]["details"]["missing"]) == {
        "coordonnées GPS",
        "image de couverture",
        "description",
        "téléphone ou WhatsApp",
    }


async def test_submit_complete_draft_goes_to_review_once(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.DRAFT)

    response = await client.post(f"/business/spaces/{space.id}/submit", headers=headers)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "pending_review"
    assert response.json()["submitted_at"] is not None

    again = await client.post(f"/business/spaces/{space.id}/submit", headers=headers)
    assert error_code(again) == "invalid_status"


async def test_resubmitting_rejected_space_clears_reason(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id, status=SpaceStatus.REJECTED)
    space.rejection_reason = "Photos floues"
    await db.commit()

    response = await client.post(f"/business/spaces/{space.id}/submit", headers=headers)
    assert response.status_code == 200, response.text
    assert response.json()["status"] == "pending_review"
    assert response.json()["rejection_reason"] is None


async def test_published_space_cannot_be_submitted(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    response = await client.post(f"/business/spaces/{space.id}/submit", headers=headers)
    assert error_code(response) == "invalid_status"


# ----------------------------------------------------------------------
# Galerie
# ----------------------------------------------------------------------

async def test_gallery_add_reorder_delete(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    base = f"/business/spaces/{space.id}/media"

    first = await client.post(base, json={"url": "https://example.com/a.jpg", "caption": "Terrasse"}, headers=headers)
    assert first.status_code == 201, first.text
    gallery = (await client.post(base, json={"url": "https://example.com/b.jpg"}, headers=headers)).json()
    assert [m["url"] for m in gallery] == ["https://example.com/a.jpg", "https://example.com/b.jpg"]
    assert [m["sort_order"] for m in gallery] == [0, 1]
    a, b = gallery[0]["id"], gallery[1]["id"]

    reordered = await client.put(f"{base}/order", json={"media_ids": [b, a]}, headers=headers)
    assert reordered.status_code == 200, reordered.text
    assert [m["id"] for m in reordered.json()] == [b, a]

    after_delete = await client.delete(f"{base}/{a}", headers=headers)
    assert after_delete.status_code == 200
    assert [m["id"] for m in after_delete.json()] == [b]

    deleted_twice = await client.delete(f"{base}/{a}", headers=headers)
    assert deleted_twice.status_code == 404


async def test_gallery_is_limited_to_20_photos(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    await factories.create_space_media(db, space, count=20)

    response = await client.post(
        f"/business/spaces/{space.id}/media", json={"url": "https://example.com/21.jpg"}, headers=headers
    )
    assert error_code(response) == "gallery_full"


async def test_reorder_requires_each_photo_exactly_once(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : [a, a, b] passait (comparaison par ensemble) et plaçait deux photos au même rang."""
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    a, b = (str(m.id) for m in await factories.create_space_media(db, space, count=2))
    url = f"/business/spaces/{space.id}/media/order"

    for media_ids in ([a, a, b], [a], [a, b, str(uuid.uuid4())]):
        response = await client.put(url, json={"media_ids": media_ids}, headers=headers)
        assert error_code(response) == "invalid_media_order", media_ids


async def test_cannot_delete_photo_through_another_space(client: AsyncClient, db: AsyncSession) -> None:
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)
    other_space = await factories.create_space(db, manager_id=user_id)
    media = (await factories.create_space_media(db, other_space))[0]

    response = await client.delete(f"/business/spaces/{space.id}/media/{media.id}", headers=headers)
    assert response.status_code == 404



async def test_business_out_exposes_form_ids(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : le formulaire de modification doit pouvoir présélectionner ville, type…"""
    headers, user_id = await _manager(client)
    space = await factories.create_space(db, manager_id=user_id)

    body = (await client.get(f"/business/spaces/{space.id}", headers=headers)).json()
    assert body["city_id"] == str(space.city_id)
    assert body["category"]["id"] == str(space.category_id)
    assert body["space_type_id"] is None
    assert body["commune_id"] is None
    assert body["neighborhood_id"] is None