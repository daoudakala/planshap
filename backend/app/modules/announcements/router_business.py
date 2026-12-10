"""
Routes du gestionnaire d'espace pour ses annonces : /api/v1/business/announcements/...
Chaque route vérifie que l'utilisateur gère le lieu de l'annonce.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import DbSession, SpaceManagerUser
from app.core.enums import AnnouncementStatus
from app.core.pagination import Page, Pagination
from app.modules.announcements import service
from app.modules.announcements.schemas import (
    AnnouncementBusinessOut,
    AnnouncementCreate,
    AnnouncementUpdate,
)

router = APIRouter(prefix="/announcements", tags=["Business · Annonces"])


@router.post("", response_model=AnnouncementBusinessOut, status_code=status.HTTP_201_CREATED)
async def create_announcement(
    data: AnnouncementCreate, user: SpaceManagerUser, db: DbSession
) -> AnnouncementBusinessOut:
    """Brouillon par défaut ; "publish": true pour publier immédiatement."""
    return await service.create_announcement(db, user, data)


@router.get("", response_model=Page[AnnouncementBusinessOut])
async def list_my_announcements(
    user: SpaceManagerUser,
    db: DbSession,
    pagination: Pagination,
    space_id: uuid.UUID | None = None,
    status_filter: AnnouncementStatus | None = None,
) -> Page[AnnouncementBusinessOut]:
    """Annonces de tous mes lieux (ou d'un lieu précis), les plus récentes d'abord."""
    return await service.list_my_announcements(
        db, user, pagination, space_id=space_id, status=status_filter
    )


@router.get("/{announcement_id}", response_model=AnnouncementBusinessOut)
async def get_my_announcement(
    announcement_id: uuid.UUID, user: SpaceManagerUser, db: DbSession
) -> AnnouncementBusinessOut:
    return await service.get_my_announcement(db, user, announcement_id)


@router.patch("/{announcement_id}", response_model=AnnouncementBusinessOut)
async def update_my_announcement(
    announcement_id: uuid.UUID,
    data: AnnouncementUpdate,
    user: SpaceManagerUser,
    db: DbSession,
) -> AnnouncementBusinessOut:
    return await service.update_my_announcement(db, user, announcement_id, data)


@router.post("/{announcement_id}/publish", response_model=AnnouncementBusinessOut)
async def publish_my_announcement(
    announcement_id: uuid.UUID, user: SpaceManagerUser, db: DbSession
) -> AnnouncementBusinessOut:
    return await service.publish_my_announcement(db, user, announcement_id)


@router.post("/{announcement_id}/withdraw", response_model=AnnouncementBusinessOut)
async def withdraw_my_announcement(
    announcement_id: uuid.UUID, user: SpaceManagerUser, db: DbSession
) -> AnnouncementBusinessOut:
    """Retire l'annonce des listes ; elle peut être republiée ensuite."""
    return await service.withdraw_my_announcement(db, user, announcement_id)