"""
Routes du gestionnaire d'espace : /api/v1/business/spaces/...
Réservées aux comptes Établissement ; chaque route vérifie en plus
que l'utilisateur gère bien le lieu concerné (core/permissions.py).
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import DbSession, SpaceManagerUser
from app.core.pagination import Page, Pagination
from app.modules.spaces import service
from app.modules.spaces.schemas import (
    SpaceBusinessOut,
    SpaceCreate,
    SpaceMediaIn,
    SpaceMediaOut,
    SpaceMediaReorder,
    SpaceUpdate,
)

router = APIRouter(prefix="/spaces", tags=["Business · Lieux"])


@router.post("", response_model=SpaceBusinessOut, status_code=status.HTTP_201_CREATED)
async def create_space(data: SpaceCreate, user: SpaceManagerUser, db: DbSession) -> SpaceBusinessOut:
    """Crée une fiche en brouillon. Le créateur en devient propriétaire."""
    return await service.create_space(db, user, data)


@router.get("", response_model=Page[SpaceBusinessOut])
async def list_my_spaces(
    user: SpaceManagerUser, db: DbSession, pagination: Pagination
) -> Page[SpaceBusinessOut]:
    return await service.list_my_spaces(db, user, pagination)


@router.get("/{space_id}", response_model=SpaceBusinessOut)
async def get_my_space(space_id: uuid.UUID, user: SpaceManagerUser, db: DbSession) -> SpaceBusinessOut:
    return await service.get_my_space(db, user, space_id)


@router.patch("/{space_id}", response_model=SpaceBusinessOut)
async def update_my_space(
    space_id: uuid.UUID, data: SpaceUpdate, user: SpaceManagerUser, db: DbSession
) -> SpaceBusinessOut:
    return await service.update_my_space(db, user, space_id, data)


@router.post("/{space_id}/submit", response_model=SpaceBusinessOut)
async def submit_my_space(
    space_id: uuid.UUID, user: SpaceManagerUser, db: DbSession
) -> SpaceBusinessOut:
    """Soumet la fiche à la validation de l'équipe PLAN SHAP."""
    return await service.submit_my_space(db, user, space_id)


# --- Galerie ---

@router.post(
    "/{space_id}/media",
    response_model=list[SpaceMediaOut],
    status_code=status.HTTP_201_CREATED,
)
async def add_media(
    space_id: uuid.UUID, data: SpaceMediaIn, user: SpaceManagerUser, db: DbSession
) -> list[SpaceMediaOut]:
    return await service.add_media(db, user, space_id, data)


@router.delete("/{space_id}/media/{media_id}", response_model=list[SpaceMediaOut])
async def delete_media(
    space_id: uuid.UUID, media_id: uuid.UUID, user: SpaceManagerUser, db: DbSession
) -> list[SpaceMediaOut]:
    return await service.delete_media(db, user, space_id, media_id)


@router.put("/{space_id}/media/order", response_model=list[SpaceMediaOut])
async def reorder_media(
    space_id: uuid.UUID, data: SpaceMediaReorder, user: SpaceManagerUser, db: DbSession
) -> list[SpaceMediaOut]:
    return await service.reorder_media(db, user, space_id, data.media_ids)