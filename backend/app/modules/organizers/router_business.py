"""
Routes de l'espace organisateur : /api/v1/business/organizers/...

Accessibles à tout utilisateur connecté : créer un profil organisateur
ajoute le rôle « organizer » au compte (un établissement peut aussi organiser),
et les contrôleurs de l'équipe peuvent être de simples comptes visiteurs.
Les droits fins sont vérifiés par core/permissions.ensure_organizer_access.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.modules.organizers import service
from app.modules.organizers.schemas import (
    OrganizerBusinessOut,
    OrganizerCreate,
    OrganizerMemberAdd,
    OrganizerMemberOut,
    OrganizerMemberRoleUpdate,
    OrganizerUpdate,
)

router = APIRouter(prefix="/organizers", tags=["Business · Organisateurs"])


@router.post("", response_model=OrganizerBusinessOut, status_code=status.HTTP_201_CREATED)
async def create_organizer(data: OrganizerCreate, user: CurrentUser, db: DbSession) -> OrganizerBusinessOut:
    """« Compléter mon profil organisateur ». Le créateur devient propriétaire."""
    return await service.create_organizer(db, user, data)


@router.get("", response_model=list[OrganizerBusinessOut])
async def list_my_organizers(user: CurrentUser, db: DbSession) -> list[OrganizerBusinessOut]:
    """Organisateurs dont je fais partie (avec mon rôle)."""
    return await service.list_my_organizers(db, user)


@router.get("/{organizer_id}", response_model=OrganizerBusinessOut)
async def get_my_organizer(organizer_id: uuid.UUID, user: CurrentUser, db: DbSession) -> OrganizerBusinessOut:
    return await service.get_my_organizer(db, user, organizer_id)


@router.patch("/{organizer_id}", response_model=OrganizerBusinessOut)
async def update_my_organizer(
    organizer_id: uuid.UUID, data: OrganizerUpdate, user: CurrentUser, db: DbSession
) -> OrganizerBusinessOut:
    return await service.update_my_organizer(db, user, organizer_id, data)


# --- Équipe ---

@router.get("/{organizer_id}/members", response_model=list[OrganizerMemberOut])
async def list_members(organizer_id: uuid.UUID, user: CurrentUser, db: DbSession) -> list[OrganizerMemberOut]:
    return await service.list_members(db, user, organizer_id)


@router.post(
    "/{organizer_id}/members",
    response_model=list[OrganizerMemberOut],
    status_code=status.HTTP_201_CREATED,
)
async def add_member(
    organizer_id: uuid.UUID, data: OrganizerMemberAdd, user: CurrentUser, db: DbSession
) -> list[OrganizerMemberOut]:
    """Ajout par téléphone ou e-mail d'un compte existant (contrôleur par défaut)."""
    return await service.add_member(db, user, organizer_id, data)


@router.patch("/{organizer_id}/members/{member_user_id}", response_model=list[OrganizerMemberOut])
async def update_member_role(
    organizer_id: uuid.UUID,
    member_user_id: uuid.UUID,
    data: OrganizerMemberRoleUpdate,
    user: CurrentUser,
    db: DbSession,
) -> list[OrganizerMemberOut]:
    return await service.update_member_role(db, user, organizer_id, member_user_id, data.role)


@router.delete("/{organizer_id}/members/{member_user_id}", response_model=list[OrganizerMemberOut])
async def remove_member(
    organizer_id: uuid.UUID, member_user_id: uuid.UUID, user: CurrentUser, db: DbSession
) -> list[OrganizerMemberOut]:
    """Retirer un membre (propriétaire), ou quitter l'équipe soi-même."""
    return await service.remove_member(db, user, organizer_id, member_user_id)