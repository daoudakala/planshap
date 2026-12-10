"""
Routes d'administration des organisateurs : /api/v1/admin/organizers/...
Vérification des niveaux 1 → 4 (§39) et suspension.
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import OrganizerStatus, VerificationLevel
from app.core.pagination import Page, Pagination
from app.modules.organizers import service
from app.modules.organizers.schemas import (
    OrganizerBusinessOut,
    OrganizerSuspend,
    OrganizerVerificationUpdate,
)

router = APIRouter(prefix="/organizers", tags=["Admin · Organisateurs"])


@router.get("", response_model=Page[OrganizerBusinessOut])
async def list_organizers(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    q: str | None = None,
    level: VerificationLevel | None = None,
    status_filter: OrganizerStatus | None = None,
) -> Page[OrganizerBusinessOut]:
    """Ex. ?level=3 : organisateurs vérifiés en attente d'autorisation de vente."""
    return await service.admin_list_organizers(
        db, pagination, q=q, level=level, status=status_filter
    )


@router.get("/{organizer_id}", response_model=OrganizerBusinessOut)
async def get_organizer(organizer_id: uuid.UUID, _: AdminUser, db: DbSession) -> OrganizerBusinessOut:
    return await service.admin_get_organizer(db, organizer_id)


@router.put("/{organizer_id}/verification", response_model=OrganizerBusinessOut)
async def set_verification(
    organizer_id: uuid.UUID,
    data: OrganizerVerificationUpdate,
    admin: AdminUser,
    db: DbSession,
) -> OrganizerBusinessOut:
    """Niveau 4 = autorisé à vendre des billets."""
    return await service.admin_set_verification(db, admin, organizer_id, data.level, data.note)


@router.post("/{organizer_id}/suspend", response_model=OrganizerBusinessOut)
async def suspend_organizer(
    organizer_id: uuid.UUID, data: OrganizerSuspend, _: AdminUser, db: DbSession
) -> OrganizerBusinessOut:
    return await service.admin_suspend(db, organizer_id, data.reason)


@router.post("/{organizer_id}/reactivate", response_model=OrganizerBusinessOut)
async def reactivate_organizer(
    organizer_id: uuid.UUID, _: AdminUser, db: DbSession
) -> OrganizerBusinessOut:
    return await service.admin_reactivate(db, organizer_id)