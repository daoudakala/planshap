"""
Vérifications d'appartenance : « cet utilisateur peut-il agir sur CETTE ressource ? »

Complète core/deps.py (qui vérifie seulement les rôles globaux).
Les admins passent toujours.
"""

import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import OrganizerMemberRole, SpaceManagerRole, UserRole
from app.core.exceptions import ForbiddenError, NotFoundError
from app.modules.organizers.models import Organizer, OrganizerMember
from app.modules.spaces.models import Space, SpaceManager
from app.modules.users.models import User

# Rôles d'équipe organisatrice autorisés selon l'action
ORGANIZER_OWNER_ONLY = frozenset({OrganizerMemberRole.OWNER})
ORGANIZER_MANAGERS = frozenset({OrganizerMemberRole.OWNER, OrganizerMemberRole.MANAGER})
ORGANIZER_ALL_MEMBERS = frozenset(OrganizerMemberRole)  # y compris les contrôleurs (scan)


def is_admin(user: User) -> bool:
    return user.has_role(UserRole.ADMIN, UserRole.SUPER_ADMIN)


# ----------------------------------------------------------------------
# Espaces
# ----------------------------------------------------------------------

async def ensure_space_access(
    db: AsyncSession,
    user: User,
    space_id: uuid.UUID,
    *,
    owner_required: bool = False,
) -> SpaceManagerRole | None:
    """
    Vérifie que l'utilisateur gère l'espace.
    Retourne son rôle sur l'espace (None pour un admin).
    Lève NotFoundError si l'espace n'existe pas, ForbiddenError sinon.
    """
    if await db.scalar(select(Space.id).where(Space.id == space_id)) is None:
        raise NotFoundError("Lieu introuvable")

    if is_admin(user):
        return None

    role = await db.scalar(
        select(SpaceManager.role).where(
            SpaceManager.space_id == space_id,
            SpaceManager.user_id == user.id,
        )
    )
    if role is None:
        raise ForbiddenError("Vous ne gérez pas ce lieu", code="not_space_manager")
    if owner_required and role != SpaceManagerRole.OWNER:
        raise ForbiddenError(
            "Action réservée au propriétaire de la fiche", code="owner_required"
        )
    return role


# ----------------------------------------------------------------------
# Organisateurs
# ----------------------------------------------------------------------

async def get_organizer_role(
    db: AsyncSession, user: User, organizer_id: uuid.UUID
) -> OrganizerMemberRole | None:
    return await db.scalar(
        select(OrganizerMember.role).where(
            OrganizerMember.organizer_id == organizer_id,
            OrganizerMember.user_id == user.id,
        )
    )


async def ensure_organizer_access(
    db: AsyncSession,
    user: User,
    organizer_id: uuid.UUID,
    *,
    allowed: frozenset[OrganizerMemberRole] = ORGANIZER_MANAGERS,
) -> OrganizerMemberRole | None:
    """
    Vérifie que l'utilisateur est membre de l'organisateur avec un rôle autorisé.
    Par défaut : propriétaire ou gestionnaire (les contrôleurs ne font que scanner).
    Retourne son rôle (None pour un admin).
    """
    if await db.scalar(select(Organizer.id).where(Organizer.id == organizer_id)) is None:
        raise NotFoundError("Organisateur introuvable")

    if is_admin(user):
        return None

    role = await get_organizer_role(db, user, organizer_id)
    if role is None:
        raise ForbiddenError("Vous ne faites pas partie de cet organisateur", code="not_organizer_member")
    if role not in allowed:
        raise ForbiddenError("Votre rôle ne permet pas cette action", code="insufficient_organizer_role")
    return role