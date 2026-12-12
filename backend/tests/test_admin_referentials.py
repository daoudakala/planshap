"""
Administration des référentiels (/admin/geo, /admin/catalog) : création, modification, slug figé,
désactivation (absent des listes publiques, présent pour l'admin), noms uniques au même niveau,
champs obligatoires jamais vidés.
"""

import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import UserRole
from tests import factories
from tests.helpers import bearer, error_code, register_user

COORDS = {"latitude": 5.2069, "longitude": -3.7383}


def _suffix() -> str:
    return uuid.uuid4().hex[:6]


async def _admin(client: AsyncClient, db: AsyncSession) -> dict:
    tokens = await register_user(client, full_name="Admin Référentiels")
    await factories.make_admin(db, tokens["user"]["id"], role=UserRole.ADMIN)
    return bearer(tokens)


async def _created(response) -> dict:  # noqa: ANN001
    assert response.status_code == 201, response.text
    return response.json()


async def _city(client: AsyncClient, admin: dict, name: str) -> dict:
    region = await _created(await client.post("/admin/geo/regions", json={"name": f"Région {name}"}, headers=admin))
    return await _created(
        await client.post("/admin/geo/cities", json={"region_id": region["id"], "name": name}, headers=admin)
    )


def _ids(response) -> set[str]:  # noqa: ANN001
    assert response.status_code == 200, response.text
    return {item["id"] for item in response.json()}


# ----------------------------------------------------------------------
# Géographie
# ----------------------------------------------------------------------

async def test_city_lifecycle(client: AsyncClient, db: AsyncSession) -> None:
    admin = await _admin(client, db)
    sfx = _suffix()
    region = await _created(await client.post("/admin/geo/regions", json={"name": f"Sud-Comoé {sfx}"}, headers=admin))

    city = await _created(
        await client.post(
            "/admin/geo/cities",
            json={
                "region_id": region["id"],
                "name": f"Grand-Bassam {sfx}",
                "coordinates": COORDS,
                "description": "Ville historique au bord de la mer.",
                "cover_url": "https://example.com/bassam.jpg",
            },
            headers=admin,
        )
    )
    assert city["cover_image_url"] == "https://example.com/bassam.jpg"  # création de ville : 500 corrigée
    assert city["is_active"] is True
    slug = city["slug"]

    # Une commune du même nom est créée pour rattacher lieux et événements
    communes = (await client.get(f"/admin/geo/cities/{city['id']}/communes", headers=admin)).json()
    assert [c["name"] for c in communes] == [city["name"]]
    assert city["id"] in _ids(await client.get("/geo/cities"))

    renamed = await client.patch(
        f"/admin/geo/cities/{city['id']}",
        json={
            "name": f"Bassam {sfx}",
            "coordinates": {"latitude": 5.21, "longitude": -3.74},
            "cover_url": "https://example.com/bassam-2.jpg",
        },
        headers=admin,
    )
    assert renamed.status_code == 200, renamed.text  # coordonnées modifiées : 500 corrigée
    body = renamed.json()
    assert (body["name"], body["slug"]) == (f"Bassam {sfx}", slug)
    assert body["coordinates"] == {"latitude": 5.21, "longitude": -3.74}
    assert body["cover_image_url"] == "https://example.com/bassam-2.jpg"  # avant : perdue sans erreur

    hidden = await client.patch(f"/admin/geo/cities/{city['id']}", json={"is_active": False}, headers=admin)
    assert hidden.json()["is_active"] is False
    assert city["id"] not in _ids(await client.get("/geo/cities"))
    admin_list = (await client.get("/admin/geo/cities", params={"region_id": region["id"]}, headers=admin)).json()
    assert [(c["id"], c["is_active"]) for c in admin_list] == [(city["id"], False)]

    # Plus de nouveau contenu dans une ville désactivée
    manager = bearer(await register_user(client, account_type="establishment"))
    category = await factories.create_category(db)
    space = await client.post(
        "/business/spaces",
        json={
            "name": "Maquis de la Plage",
            "category_id": str(category.id),
            "city_id": city["id"],
            "description": "Poisson braisé face à la mer.",
            "cover_url": "https://example.com/cover.jpg",
            "address": "Quartier France",
            "coordinates": COORDS,
            "phone": "+2250700001111",
            "opening_hours": [{"day_of_week": 0, "opens_at": "08:00:00", "closes_at": "22:00:00"}],
        },
        headers=manager,
    )
    assert error_code(space) == "invalid_location"

    unknown = await client.post("/admin/geo/cities", json={"region_id": str(uuid.uuid4()), "name": "Nulle Part"}, headers=admin)
    assert unknown.status_code == 404


async def test_communes_and_neighborhoods(client: AsyncClient, db: AsyncSession) -> None:
    admin = await _admin(client, db)
    sfx = _suffix()
    city = await _city(client, admin, f"Abidjan {sfx}")

    commune = await _created(
        await client.post("/admin/geo/communes", json={"city_id": city["id"], "name": "Cocody", "coordinates": COORDS}, headers=admin)
    )
    assert commune["slug"] == "cocody"
    neighborhood = await _created(
        await client.post("/admin/geo/neighborhoods", json={"commune_id": commune["id"], "name": "Riviera Golf"}, headers=admin)
    )
    assert commune["id"] in _ids(await client.get(f"/geo/cities/{city['id']}/communes"))
    assert neighborhood["id"] in _ids(await client.get(f"/geo/communes/{commune['id']}/neighborhoods"))

    await client.patch(f"/admin/geo/neighborhoods/{neighborhood['id']}", json={"is_active": False}, headers=admin)
    assert neighborhood["id"] not in _ids(await client.get(f"/geo/communes/{commune['id']}/neighborhoods"))
    admin_list = (await client.get(f"/admin/geo/communes/{commune['id']}/neighborhoods", headers=admin)).json()
    assert [(n["id"], n["is_active"]) for n in admin_list] == [(neighborhood["id"], False)]

    moved = await client.patch(
        f"/admin/geo/communes/{commune['id']}", json={"coordinates": {"latitude": 5.36, "longitude": -3.98}}, headers=admin
    )
    assert moved.status_code == 200, moved.text
    assert moved.json()["coordinates"] == {"latitude": 5.36, "longitude": -3.98}

    no_city = await client.post("/admin/geo/communes", json={"city_id": str(uuid.uuid4()), "name": "Yopougon"}, headers=admin)
    assert no_city.status_code == 404
    no_commune = await client.post(
        "/admin/geo/neighborhoods", json={"commune_id": str(uuid.uuid4()), "name": "Angré"}, headers=admin
    )
    assert no_commune.status_code == 404


async def test_duplicate_geo_names_are_refused(client: AsyncClient, db: AsyncSession) -> None:
    admin = await _admin(client, db)
    sfx = _suffix()
    await _created(await client.post("/admin/geo/regions", json={"name": f"Vallée du Bandama {sfx}"}, headers=admin))
    same = await client.post("/admin/geo/regions", json={"name": f"  VALLEE DU BANDAMA {sfx} "}, headers=admin)
    assert same.status_code == 409
    assert error_code(same) == "name_taken"

    abidjan = await _city(client, admin, f"Abidjan {sfx}")
    bouake = await _city(client, admin, f"Bouaké {sfx}")
    assert error_code(await client.post("/admin/geo/cities", json={"region_id": abidjan["region_id"], "name": f"abidjan {sfx}"}, headers=admin)) == "name_taken"

    plateau = await _created(await client.post("/admin/geo/communes", json={"city_id": abidjan["id"], "name": "Plateau"}, headers=admin))
    marcory = await _created(await client.post("/admin/geo/communes", json={"city_id": abidjan["id"], "name": "Marcory"}, headers=admin))
    # Même nom dans une autre ville : accepté
    await _created(await client.post("/admin/geo/communes", json={"city_id": bouake["id"], "name": "Plateau"}, headers=admin))
    assert error_code(await client.post("/admin/geo/communes", json={"city_id": abidjan["id"], "name": "plateau"}, headers=admin)) == "name_taken"

    clash = await client.patch(f"/admin/geo/communes/{marcory['id']}", json={"name": "Plateau"}, headers=admin)
    assert error_code(clash) == "name_taken"
    own_name = await client.patch(f"/admin/geo/communes/{plateau['id']}", json={"name": "Plateau", "sort_order": 2}, headers=admin)
    assert own_name.status_code == 200  # son propre nom n'est pas un doublon

    zone4 = await _created(await client.post("/admin/geo/neighborhoods", json={"commune_id": marcory["id"], "name": "Zone 4"}, headers=admin))
    assert zone4["name"] == "Zone 4"
    assert error_code(await client.post("/admin/geo/neighborhoods", json={"commune_id": marcory["id"], "name": "ZONE 4"}, headers=admin)) == "name_taken"


# ----------------------------------------------------------------------
# Catalogue
# ----------------------------------------------------------------------

async def test_place_categories_and_types(client: AsyncClient, db: AsyncSession) -> None:
    admin = await _admin(client, db)
    sfx = _suffix()
    base = {"name": f"Maquis {sfx}", "icon": "restaurant", "color": "#D75639", "description": "Cuisine ivoirienne"}

    assert (await client.post("/admin/catalog/categories", json={**base, "color": "rouge"}, headers=admin)).status_code == 422
    category = await _created(await client.post("/admin/catalog/categories", json=base, headers=admin))
    assert category["id"] in _ids(await client.get("/categories"))
    assert error_code(await client.post("/admin/catalog/categories", json={**base, "name": f"MAQUIS {sfx}"}, headers=admin)) == "name_taken"

    # Un null ne vide pas un champ obligatoire ; il efface un champ facultatif
    patched = await client.patch(
        f"/admin/catalog/categories/{category['id']}", json={"icon": None, "description": None}, headers=admin
    )
    assert patched.status_code == 200, patched.text  # avant : 500 (NULL dans une colonne obligatoire)
    assert (patched.json()["icon"], patched.json()["description"]) == ("restaurant", None)

    url = "/admin/catalog/space-types"
    grill = await _created(await client.post(url, json={"category_id": category["id"], "name": "Grillades"}, headers=admin))
    assert grill["category_id"] == category["id"]
    assert error_code(await client.post(url, json={"category_id": category["id"], "name": "grillades"}, headers=admin)) == "name_taken"
    other = await _created(await client.post("/admin/catalog/categories", json={**base, "name": f"Bars {sfx}"}, headers=admin))
    await _created(await client.post(url, json={"category_id": other["id"], "name": "Grillades"}, headers=admin))
    types = (await client.get(f"/admin/catalog/categories/{category['id']}/types", headers=admin)).json()
    assert [t["id"] for t in types] == [grill["id"]]
    assert (await client.post(url, json={"category_id": str(uuid.uuid4()), "name": "Brunch"}, headers=admin)).status_code == 404

    hidden = await client.patch(f"/admin/catalog/categories/{category['id']}", json={"is_active": False}, headers=admin)
    assert hidden.json()["is_active"] is False
    assert category["id"] not in _ids(await client.get("/categories"))
    assert category["id"] in _ids(await client.get("/admin/catalog/categories", headers=admin))


async def test_services_event_categories_and_interests(client: AsyncClient, db: AsyncSession) -> None:
    admin = await _admin(client, db)
    sfx = _suffix()

    service = await _created(await client.post("/admin/catalog/services", json={"name": f"Wi-Fi {sfx}", "icon": "wifi"}, headers=admin))
    assert service["id"] in _ids(await client.get("/services"))
    assert error_code(await client.post("/admin/catalog/services", json={"name": f"wi-fi {sfx}", "icon": "wifi"}, headers=admin)) == "name_taken"
    assert (await client.patch(f"/admin/catalog/services/{service['id']}", json={"icon": None}, headers=admin)).json()["icon"] == "wifi"
    await client.patch(f"/admin/catalog/services/{service['id']}", json={"is_active": False}, headers=admin)
    assert service["id"] not in _ids(await client.get("/services"))

    concerts = await _created(
        await client.post("/admin/catalog/event-categories", json={"name": f"Concerts {sfx}", "icon": "music", "color": "#2F6FDE"}, headers=admin)
    )
    assert concerts["id"] in _ids(await client.get("/event-categories"))
    await client.patch(f"/admin/catalog/event-categories/{concerts['id']}", json={"is_active": False}, headers=admin)
    assert concerts["id"] not in _ids(await client.get("/event-categories"))

    url = "/admin/catalog/interests"
    assert error_code(await client.post(url, json={"name": "Gastronomie", "category_id": str(uuid.uuid4())}, headers=admin)) == "invalid_category"
    assert error_code(
        await client.post(url, json={"name": "Gastronomie", "event_category_id": str(uuid.uuid4())}, headers=admin)
    ) == "invalid_event_category"
    music = await _created(
        await client.post(url, json={"name": f"Musique {sfx}", "icon": "music", "event_category_id": concerts["id"]}, headers=admin)
    )
    assert music["id"] in _ids(await client.get("/interests"))
    assert error_code(await client.post(url, json={"name": f"MUSIQUE {sfx}"}, headers=admin)) == "name_taken"

    unlinked = await client.patch(f"{url}/{music['id']}", json={"event_category_id": None, "icon": None}, headers=admin)
    assert unlinked.status_code == 200, unlinked.text
    assert (unlinked.json()["icon"], unlinked.json().get("event_category_id")) == (None, None)