"""
Routes d'administration des annonces : /api/v1/admin/announcements/...
Modération a posteriori (les annonces sont publiées sans validation préalable).
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import AnnouncementStatus
from app.core.pagination import Page, Pagination
from app.modules.announcements import service
from app.modules.announcements.schemas import (
    AnnouncementBusinessOut,
    AnnouncementFeature,
    AnnouncementRemove,
)

router = APIRouter(prefix="/announcements", tags=["Admin · Annonces"])


@router.get("", response_model=Page[AnnouncementBusinessOut])
async def list_announcements(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: AnnouncementStatus | None = None,
    q: str | None = None,
    space_id: uuid.UUID | None = None,
) -> Page[AnnouncementBusinessOut]:
    return await service.admin_list_announcements(
        db, pagination, status=status_filter, q=q, space_id=space_id
    )


@router.get("/{announcement_id}", response_model=AnnouncementBusinessOut)
async def get_announcement(
    announcement_id: uuid.UUID, _: AdminUser, db: DbSession
) -> AnnouncementBusinessOut:
    return await service.admin_get_announcement(db, announcement_id)


@router.post("/{announcement_id}/remove", response_model=AnnouncementBusinessOut)
async def remove_announcement(
    announcement_id: uuid.UUID, data: AnnouncementRemove, _: AdminUser, db: DbSession
) -> AnnouncementBusinessOut:
    """Retrait par la modération (motif visible par l'établissement)."""
    return await service.admin_remove(db, announcement_id, data.reason)


@router.post("/{announcement_id}/restore", response_model=AnnouncementBusinessOut)
async def restore_announcement(
    announcement_id: uuid.UUID, _: AdminUser, db: DbSession
) -> AnnouncementBusinessOut:
    return await service.admin_restore(db, announcement_id)


@router.put("/{announcement_id}/featured", response_model=AnnouncementBusinessOut)
async def set_featured(
    announcement_id: uuid.UUID, data: AnnouncementFeature, _: AdminUser, db: DbSession
) -> AnnouncementBusinessOut:
    """« Annonces à la une » jusqu'à une date ; featured_until = null pour retirer."""
    return await service.admin_set_featured(db, announcement_id, data.featured_until)