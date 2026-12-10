"""Avis : mon avis (création, modification, suppression), note du lieu, signalements, masquage."""

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from factories import create_space
from helpers import bearer, error_code, register_user


async def put_review(client: AsyncClient, user: dict, space, rating: int, comment: str | None = None):
    return await client.put(
        f"/spaces/{space.id}/reviews/me", headers=user, json={"rating": rating, "comment": comment}
    )


async def reviews_of(client: AsyncClient, space, user: dict | None = None) -> dict:
    response = await client.get(f"/spaces/{space.id}/reviews", headers=user or {})
    assert response.status_code == 200, response.text
    return response.json()


async def space_rating(client: AsyncClient, space) -> tuple[float, int]:
    body = (await client.get(f"/spaces/{space.slug}")).json()
    return float(body["rating_avg"]), body["rating_count"]


async def test_my_review_lifecycle_updates_space_rating(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    alice = bearer(await register_user(client, full_name="Alice Test"))
    bob = bearer(await register_user(client, full_name="Bob Test"))

    created = await put_review(client, alice, space, 4, "  Très bon accueil  ")
    assert created.status_code == 200, created.text
    assert created.json()["is_mine"] is True
    assert await space_rating(client, space) == (4.0, 1)

    # Modification : toujours un seul avis pour Alice
    updated = await put_review(client, alice, space, 2)
    assert updated.status_code == 200, updated.text
    assert updated.json()["id"] == created.json()["id"]
    assert await space_rating(client, space) == (2.0, 1)

    await put_review(client, bob, space, 5)
    assert await space_rating(client, space) == (3.5, 2)

    as_alice = await reviews_of(client, space, alice)
    assert as_alice["my_review"]["rating"] == 2
    assert all(not r["is_mine"] for r in as_alice["reviews"]["items"])
    assert as_alice["summary"]["count"] == 2
    assert [b["stars"] for b in as_alice["summary"]["distribution"]] == [5, 4, 3, 2, 1]

    anonymous = await reviews_of(client, space)
    assert anonymous["my_review"] is None

    assert (await client.delete(f"/spaces/{space.id}/reviews/me", headers=alice)).status_code == 204
    assert await space_rating(client, space) == (5.0, 1)
    assert (await client.delete(f"/spaces/{space.id}/reviews/me", headers=alice)).status_code == 404


async def test_rating_bounds(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    user = bearer(await register_user(client))
    assert (await put_review(client, user, space, 0)).status_code == 422
    assert (await put_review(client, user, space, 6)).status_code == 422


async def test_review_requires_account(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    response = await client.put(f"/spaces/{space.id}/reviews/me", json={"rating": 4})
    assert response.status_code == 401


async def test_report_rules(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    author = bearer(await register_user(client))
    reporter = bearer(await register_user(client))
    review_id = (await put_review(client, author, space, 1, "Nul")).json()["id"]
    url = f"/reviews/{review_id}/report"

    own = await client.post(url, headers=author, json={"reason": "spam"})
    assert 400 <= own.status_code < 500, own.text
    assert error_code(own) == "own_review"

    first = await client.post(url, headers=reporter, json={"reason": "offensive", "comment": "Insultant"})
    assert first.status_code == 204, first.text

    again = await client.post(url, headers=reporter, json={"reason": "spam"})
    assert again.status_code == 409, again.text
    assert error_code(again) == "already_reported"


async def test_review_hidden_after_three_reports(client: AsyncClient, db: AsyncSession) -> None:
    space = await create_space(db)
    author = bearer(await register_user(client))
    review_id = (await put_review(client, author, space, 1, "Arnaque")).json()["id"]
    url = f"/reviews/{review_id}/report"

    for _ in range(2):
        reporter = bearer(await register_user(client))
        assert (await client.post(url, headers=reporter, json={"reason": "fake"})).status_code == 204
    # Encore visible après 2 signalements
    assert [r["id"] for r in (await reviews_of(client, space))["reviews"]["items"]] == [review_id]

    third = bearer(await register_user(client))
    assert (await client.post(url, headers=third, json={"reason": "fake"})).status_code == 204

    public = await reviews_of(client, space)
    assert public["reviews"]["items"] == []
    assert public["summary"]["count"] == 0
    # Un avis masqué n'est plus compté dans la note du lieu
    assert await space_rating(client, space) == (0.0, 0)