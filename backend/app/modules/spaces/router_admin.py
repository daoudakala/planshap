"""
Routes d'administration des espaces : /api/v1/admin/spaces/...
Back-office PLAN SHAP : validation, modération, mise en avant, peuplement.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import AdminUser, DbSession
from app.core.enums import SpaceStatus
from app.core.pagination import Page, Pagination
from app.modules.spaces import service
from app.modules.spaces.schemas import (
    SpaceBusinessOut,
    SpaceCreate,
    SpaceFeature,
    SpaceManagerAdd,
    SpaceManagerOut,
    SpaceReject,
    SpaceUpdate,
)

router = APIRouter(prefix="/spaces", tags=["Admin · Lieux"])


@router.get("", response_model=Page[SpaceBusinessOut])
async def list_spaces(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: SpaceStatus | None = None,
    q: str | None = None,
    category_id: uuid.UUID | None = None,
    city_id: uuid.UUID | None = None,
) -> Page[SpaceBusinessOut]:
    """Tous statuts. Ex. ?status_filter=pending_review pour la file de validation."""
    return await service.admin_list_spaces(
        db, pagination, status=status_filter, q=q, category_id=category_id, city_id=city_id
    )


@router.post("", response_model=SpaceBusinessOut, status_code=status.HTTP_201_CREATED)
async def create_space(data: SpaceCreate, admin: AdminUser, db: DbSession) -> SpaceBusinessOut:
    """Création directe par l'équipe PLAN SHAP (brouillon, à publier ensuite)."""
    return await service.admin_create_space(db, admin, data)


@router.get("/{space_id}", response_model=SpaceBusinessOut)
async def get_space(space_id: uuid.UUID, _: AdminUser, db: DbSession) -> SpaceBusinessOut:
    return await service.admin_get_space(db, space_id)


@router.patch("/{space_id}", response_model=SpaceBusinessOut)
async def update_space(
    space_id: uuid.UUID, data: SpaceUpdate, _: AdminUser, db: DbSession
) -> SpaceBusinessOut:
    return await service.admin_update_space(db, space_id, data)


# --- Cycle de vie ---

@router.post("/{space_id}/publish", response_model=SpaceBusinessOut)
async def publish_space(space_id: uuid.UUID, _: AdminUser, db: DbSession) -> SpaceBusinessOut:
    return await service.admin_publish(db, space_id)


@router.post("/{space_id}/reject", response_model=SpaceBusinessOut)
async def reject_space(
    space_id: uuid.UUID, data: SpaceReject, _: AdminUser, db: DbSession
) -> SpaceBusinessOut:
    return await service.admin_reject(db, space_id, data.reason)


@router.post("/{space_id}/suspend", response_model=SpaceBusinessOut)
async def suspend_space(space_id: uuid.UUID, _: AdminUser, db: DbSession) -> SpaceBusinessOut:
    return await service.admin_suspend(db, space_id)


@router.post("/{space_id}/archive", response_model=SpaceBusinessOut)
async def archive_space(space_id: uuid.UUID, _: AdminUser, db: DbSession) -> SpaceBusinessOut:
    return await service.admin_archive(db, space_id)


@router.put("/{space_id}/featured", response_model=SpaceBusinessOut)
async def set_featured(
    space_id: uuid.UUID, data: SpaceFeature, _: AdminUser, db: DbSession
) -> SpaceBusinessOut:
    """Mise en avant jusqu'à une date ; featured_until = null pour la retirer."""
    return await service.admin_set_featured(db, space_id, data.featured_until)


# --- Gestionnaires ---

@router.get("/{space_id}/managers", response_model=list[SpaceManagerOut])
async def list_managers(space_id: uuid.UUID, _: AdminUser, db: DbSession) -> list[SpaceManagerOut]:
    """Équipe du lieu : propriétaires d'abord, puis par ancienneté."""
    return await service.admin_list_managers(db, space_id)


@router.post("/{space_id}/managers", status_code=status.HTTP_204_NO_CONTENT)
async def add_manager(
    space_id: uuid.UUID, data: SpaceManagerAdd, _: AdminUser, db: DbSession
) -> None:
    """Rattache un compte Établissement à une fiche (ex. fiche créée par l'admin)."""
    await service.admin_add_manager(db, space_id, data)


@router.delete("/{space_id}/managers/{user_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_manager(
    space_id: uuid.UUID, user_id: uuid.UUID, _: AdminUser, db: DbSession
) -> None:
    await service.admin_remove_manager(db, space_id, user_id)