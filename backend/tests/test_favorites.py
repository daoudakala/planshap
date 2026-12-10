"""Favoris : ajout / retrait idempotents, is_favorite par compte, compteurs, listes."""

import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from factories import create_city, create_event, create_organizer, create_space
from helpers import bearer, register_user


async def test_space_favorite_idempotent_and_visible(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    owner = bearer(await register_user(client))
    other = bearer(await register_user(client))
    url = f"/me/favorites/spaces/{space.id}"

    assert (await client.put(url, headers=owner)).status_code == 204
    assert (await client.put(url, headers=owner)).status_code == 204  # déjà favori : sans effet

    mine = (await client.get(f"/spaces/{space.slug}", headers=owner)).json()
    assert mine["is_favorite"] is True
    theirs = (await client.get(f"/spaces/{space.slug}", headers=other)).json()
    assert theirs["is_favorite"] is False
    anonymous = (await client.get(f"/spaces/{space.slug}")).json()
    assert anonymous["is_favorite"] is False

    listing = (await client.get("/me/favorites/spaces", headers=owner)).json()
    assert [item["id"] for item in listing["items"]] == [str(space.id)]

    summary = (await client.get("/me/favorites/summary", headers=owner)).json()
    assert summary["spaces"] == 1
    assert summary["total"] == 1

    assert (await client.delete(url, headers=owner)).status_code == 204
    assert (await client.delete(url, headers=owner)).status_code == 204  # déjà retiré : sans effet

    assert (await client.get(f"/spaces/{space.slug}", headers=owner)).json()["is_favorite"] is False
    summary = (await client.get("/me/favorites/summary", headers=owner)).json()
    assert summary["spaces"] == 0
    assert summary["total"] == 0


async def test_event_favorite(client: AsyncClient, db: AsyncSession) -> None:
    event = await create_event(db, organizer=await create_organizer(db), city=await create_city(db))
    user = bearer(await register_user(client))

    assert (await client.put(f"/me/favorites/events/{event.id}", headers=user)).status_code == 204
    assert (await client.get(f"/events/{event.slug}", headers=user)).json()["is_favorite"] is True

    listing = (await client.get("/me/favorites/events", headers=user)).json()
    assert [item["id"] for item in listing["items"]] == [str(event.id)]
    assert (await client.get("/me/favorites/summary", headers=user)).json()["events"] == 1


async def test_favorites_require_account(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    assert (await client.put(f"/me/favorites/spaces/{space.id}")).status_code == 401
    assert (await client.get("/me/favorites/summary")).status_code == 401


async def test_favorite_unknown_space(client: AsyncClient) -> None:
    user = bearer(await register_user(client))
    response = await client.put(f"/me/favorites/spaces/{uuid.uuid4()}", headers=user)
    assert response.status_code == 404, response.text