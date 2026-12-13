"""
Vidéo de présentation (MP4, 90 s max) : envoi (/media/uploads, usages *_video) et champs
video_url / video_duration_seconds des lieux, événements et annonces.
"""

from datetime import timedelta

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core import storage
from app.core.enums import UserRole
from tests import factories
from tests.helpers import bearer, error_code, register_user

VIDEO = "https://cdn.example.com/space_video/2026/12/u/abc.mp4"
MB = 1024 * 1024


@pytest.fixture
def fake_presign(monkeypatch: pytest.MonkeyPatch) -> None:
    """Pas de stockage pendant les tests : URL signée factice."""

    async def presigned_put_url(key: str, content_type: str) -> str:
        return f"https://storage.test/{key}?signature=x"

    monkeypatch.setattr(storage, "presigned_put_url", presigned_put_url)


async def _user_with_role(client: AsyncClient, db: AsyncSession, role: UserRole) -> tuple[dict, str]:
    tokens = await register_user(client)
    await factories.make_admin(db, tokens["user"]["id"], role=role)
    return bearer(tokens), tokens["user"]["id"]


async def _upload(client: AsyncClient, headers: dict, purpose: str, content_type: str, size: int):
    return await client.post(
        "/media/uploads",
        json={"purpose": purpose, "content_type": content_type, "size_bytes": size},
        headers=headers,
    )


# ----------------------------------------------------------------------
# Envoi
# ----------------------------------------------------------------------

async def test_video_upload_rules(client: AsyncClient, db: AsyncSession, fake_presign: None) -> None:
    manager, _ = await _user_with_role(client, db, UserRole.SPACE_MANAGER)

    ok = await _upload(client, manager, "space_video", "video/mp4", 40 * MB)
    assert ok.status_code == 200, ok.text
    body = ok.json()
    assert body["key"].startswith("space_video/") and body["key"].endswith(".mp4")
    assert body["headers"] == {"Content-Type": "video/mp4"}
    assert body["max_size_bytes"] == 60 * MB

    # Vidéo trop lourde, image pour un usage vidéo, vidéo pour un usage photo
    too_big = await _upload(client, manager, "space_video", "video/mp4", 61 * MB)
    assert too_big.status_code == 400 and error_code(too_big) == "file_too_large"
    image = await _upload(client, manager, "space_video", "image/jpeg", MB)
    assert image.status_code == 400 and error_code(image) == "unsupported_type"
    video_as_photo = await _upload(client, manager, "space_gallery", "video/mp4", MB)
    assert video_as_photo.status_code == 400 and error_code(video_as_photo) == "unsupported_type"

    # Format non accepté (QuickTime) : refusé à la validation
    mov = await _upload(client, manager, "space_video", "video/quicktime", MB)
    assert mov.status_code == 422


async def test_video_upload_roles(client: AsyncClient, db: AsyncSession, fake_presign: None) -> None:
    visitor = bearer(await register_user(client))
    assert (await _upload(client, visitor, "event_video", "video/mp4", MB)).status_code == 403
    manager, _ = await _user_with_role(client, db, UserRole.SPACE_MANAGER)
    assert (await _upload(client, manager, "event_video", "video/mp4", MB)).status_code == 403
    organizer, _ = await _user_with_role(client, db, UserRole.ORGANIZER)
    assert (await _upload(client, organizer, "event_video", "video/mp4", MB)).status_code == 200
    assert (await _upload(client, organizer, "announcement_video", "video/mp4", MB)).status_code == 403


# ----------------------------------------------------------------------
# Fiches
# ----------------------------------------------------------------------

async def test_space_video_add_replace_remove(client: AsyncClient, db: AsyncSession) -> None:
    manager, user_id = await _user_with_role(client, db, UserRole.SPACE_MANAGER)
    space = await factories.create_space(db, manager_id=user_id)
    url = f"/business/spaces/{space.id}"

    added = await client.patch(url, json={"video_url": VIDEO, "video_duration_seconds": 84}, headers=manager)
    assert added.status_code == 200, added.text
    assert (added.json()["video_url"], added.json()["video_duration_seconds"]) == (VIDEO, 84)

    public = await client.get(f"/spaces/{space.slug}")
    assert public.status_code == 200
    assert (public.json()["video_url"], public.json()["video_duration_seconds"]) == (VIDEO, 84)

    # Une modification sans les champs vidéo les laisse intacts
    renamed = await client.patch(url, json={"name": "Maquis Renommé"}, headers=manager)
    assert renamed.json()["video_url"] == VIDEO

    replaced = await client.patch(
        url, json={"video_url": VIDEO.replace("abc", "def"), "video_duration_seconds": 90}, headers=manager
    )
    assert replaced.json()["video_duration_seconds"] == 90

    removed = await client.patch(url, json={"video_url": None, "video_duration_seconds": None}, headers=manager)
    assert removed.status_code == 200
    assert (removed.json()["video_url"], removed.json()["video_duration_seconds"]) == (None, None)


async def test_video_duration_and_pair_are_checked(client: AsyncClient, db: AsyncSession) -> None:
    manager, user_id = await _user_with_role(client, db, UserRole.SPACE_MANAGER)
    space = await factories.create_space(db, manager_id=user_id)
    url = f"/business/spaces/{space.id}"

    too_long = await client.patch(url, json={"video_url": VIDEO, "video_duration_seconds": 91}, headers=manager)
    assert too_long.status_code == 422
    assert "1 min 30" in too_long.text

    without_duration = await client.patch(url, json={"video_url": VIDEO}, headers=manager)
    assert without_duration.status_code == 422
    only_duration = await client.patch(url, json={"video_duration_seconds": 30}, headers=manager)
    assert only_duration.status_code == 422


async def test_event_created_with_video(client: AsyncClient, db: AsyncSession) -> None:
    owner = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    city = await factories.create_city(db)
    starts_at = factories.now() + timedelta(days=10)
    response = await client.post(
        "/business/events",
        json={
            "organizer_id": str(organizer.id),
            "title": "Concert avec teaser",
            "starts_at": starts_at.isoformat(),
            "ends_at": (starts_at + timedelta(hours=4)).isoformat(),
            "venue_name": "Salle Test",
            "city_id": str(city.id),
            "video_url": VIDEO,
            "video_duration_seconds": 45,
        },
        headers=bearer(owner),
    )
    assert response.status_code in (200, 201), response.text
    assert (response.json()["video_url"], response.json()["video_duration_seconds"]) == (VIDEO, 45)


async def test_announcement_video_is_optional_for_publication(client: AsyncClient, db: AsyncSession) -> None:
    manager, user_id = await _user_with_role(client, db, UserRole.SPACE_MANAGER)
    space = await factories.create_space(db, manager_id=user_id)
    announcement = await factories.create_announcement(db, space)
    url = f"/business/announcements/{announcement.id}"

    added = await client.patch(url, json={"video_url": VIDEO, "video_duration_seconds": 12}, headers=manager)
    assert added.status_code == 200, added.text
    public = await client.get(f"/announcements/{announcement.slug}")
    assert public.json()["video_duration_seconds"] == 12

    # Publiée sans vidéo : le retrait reste possible (hors complétude)
    removed = await client.patch(url, json={"video_url": None, "video_duration_seconds": None}, headers=manager)
    assert removed.status_code == 200, removed.text
    assert removed.json()["video_url"] is None
