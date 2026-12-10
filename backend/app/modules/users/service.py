"""
Logique du module users : profil de l'utilisateur connecté, vue publique,
suppression de compte.

Les fonctions d'administration seront ajoutées avec users/router_admin.py.
"""

import uuid
from datetime import UTC, datetime

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import or_

from app.core.exceptions import BusinessRuleError, ForbiddenError
from app.core.pagination import Page, PaginationParams, paginate
from app.modules.users.schemas import UserAdminOut, UserRolesUpdate, UserStatusUpdate, normalize_phone

from app.core.enums import UserRole, UserStatus
from app.core.exceptions import ConflictError, NotFoundError
from app.modules.auth import service as auth_service
from app.modules.catalog import service as catalog_service
from app.modules.geo import service as geo_service
from app.modules.users.models import User, UserInterest, UserProfile, UserRoleAssignment
from app.modules.users.schemas import (
    InterestsUpdate,
    MeOut,
    ProfileUpdate,
    PublicUserOut,
    UserUpdate,
)


# ----------------------------------------------------------------------
# Outils internes
# ----------------------------------------------------------------------

def _ensure_profile(user: User) -> UserProfile:
    if user.profile is None:
        user.profile = UserProfile()
    return user.profile


async def _get_interest_ids(db: AsyncSession, user_id: uuid.UUID) -> list[uuid.UUID]:
    result = await db.scalars(
        select(UserInterest.interest_id).where(UserInterest.user_id == user_id)
    )
    return list(result)


def _compute_completion(user: User, interest_ids: list[uuid.UUID]) -> int:
    """Pourcentage affiché sur l'écran Profil (« Profil complété »)."""
    profile = user.profile
    checks = [
        bool(user.full_name),
        bool(user.avatar_url),
        bool(user.email),
        bool(profile and profile.bio),
        bool(profile and profile.city_id),
        bool(profile and (profile.commune_id or profile.neighborhood_id)),
        bool(profile and profile.preferred_activities),
        bool(interest_ids),
    ]
    return round(100 * sum(checks) / len(checks))


async def build_me(db: AsyncSession, user: User) -> MeOut:
    interest_ids = await _get_interest_ids(db, user.id)
    return MeOut.model_validate(user).model_copy(
        update={
           "interest_ids": interest_ids,
            "profile_completion": _compute_completion(user, interest_ids),
            "has_password": user.password_hash is not None,
            "google_linked": user.google_sub is not None,
        }
    )


# ----------------------------------------------------------------------
# Utilisateur connecté
# ----------------------------------------------------------------------

async def update_me(db: AsyncSession, user: User, data: UserUpdate) -> MeOut:
    changes = data.model_dump(exclude_unset=True)

    if "email" in changes and changes["email"] != user.email:
        new_email = changes["email"]
        if new_email and await db.scalar(
            select(User.id).where(User.email == new_email, User.id != user.id)
        ):
            raise ConflictError("Cette adresse e-mail est déjà utilisée", code="email_taken")
        user.email = new_email
        user.email_verified_at = None  # la nouvelle adresse devra être vérifiée

    if "full_name" in changes and changes["full_name"]:
        user.full_name = changes["full_name"].strip()
    if "avatar_url" in changes:
        user.avatar_url = changes["avatar_url"]

    await db.commit()
    return await build_me(db, user)


async def update_profile(db: AsyncSession, user: User, data: ProfileUpdate) -> MeOut:
    profile = _ensure_profile(user)
    changes = data.model_dump(exclude_unset=True)

    # Cohérence géographique : la commune appartient à la ville, le quartier à la commune
    if {"city_id", "commune_id", "neighborhood_id"} & changes.keys():
        await geo_service.validate_location(
            db,
            city_id=changes.get("city_id", profile.city_id),
            commune_id=changes.get("commune_id", profile.commune_id),
            neighborhood_id=changes.get("neighborhood_id", profile.neighborhood_id),
        )

    if "country_code" in changes and changes["country_code"]:
        changes["country_code"] = changes["country_code"].upper()

    for field, value in changes.items():
        setattr(profile, field, value)

    await db.commit()
    return await build_me(db, user)


async def set_interests(db: AsyncSession, user: User, data: InterestsUpdate) -> MeOut:
    valid_ids = await catalog_service.filter_active_interest_ids(db, data.interest_ids)

    await db.execute(delete(UserInterest).where(UserInterest.user_id == user.id))
    db.add_all(UserInterest(user_id=user.id, interest_id=i) for i in valid_ids)

    await db.commit()
    return await build_me(db, user)


async def delete_me(db: AsyncSession, user: User) -> None:
    """
    Suppression du compte à la demande de l'utilisateur (droits loi 2013-450).
    Les données personnelles sont anonymisées ; les commandes et billets restent
    pour la comptabilité et l'audit, rattachés à un compte anonyme.
    """
    anonymous_suffix = uuid.uuid4().hex[:16]

    user.status = UserStatus.DEACTIVATED
    user.full_name = "Utilisateur supprimé"
    user.phone = f"del-{anonymous_suffix}"
    user.email = None
    user.password_hash = None
    user.google_sub = None
    user.avatar_url = None
    user.phone_verified_at = None
    user.email_verified_at = None

    profile = _ensure_profile(user)
    profile.bio = None
    profile.bio_public = False
    profile.city_id = None
    profile.commune_id = None
    profile.neighborhood_id = None
    profile.city_public = False
    profile.birth_date = None
    profile.preferred_activities = None
    profile.updated_at = datetime.now(UTC)

    await db.execute(delete(UserInterest).where(UserInterest.user_id == user.id))
    await auth_service.logout_all(db, user)  # révoque les sessions + commit


# ----------------------------------------------------------------------
# Vue publique
# ----------------------------------------------------------------------

async def get_public_user(db: AsyncSession, user_id: uuid.UUID) -> PublicUserOut:
    user = await db.get(User, user_id)
    if user is None or user.status != UserStatus.ACTIVE:
        raise NotFoundError("Utilisateur introuvable")

    profile = user.profile
    city_name = None
    if profile and profile.city_public and profile.city_id:
        city_name = await geo_service.get_city_name(db, profile.city_id)

    return PublicUserOut(
        id=user.id,
        full_name=user.full_name,
        avatar_url=user.avatar_url,
        bio=profile.bio if profile and profile.bio_public else None,
        city_name=city_name,
    )

# ----------------------------------------------------------------------
# Rôles (utilisé par les autres modules)
# ----------------------------------------------------------------------

def add_role(user: User, role: UserRole) -> None:
    """Ajoute un rôle s'il manque. Ne commit pas : l'appelant valide sa transaction."""
    if not user.has_role(role):
        user.roles.append(UserRoleAssignment(role=role))



# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

PRIVILEGED_ROLES = {UserRole.ADMIN, UserRole.SUPER_ADMIN}


def _admin_out(user: User) -> UserAdminOut:
    return UserAdminOut.model_validate(user).model_copy(
        update={
            "last_login_at": user.last_login_at,
            "updated_at": user.updated_at,
            "has_password": bool(user.password_hash),
            "google_linked": bool(user.google_sub),
        }
    )


async def _get_user(db: AsyncSession, user_id: uuid.UUID) -> User:
    user = await db.get(User, user_id)
    if user is None:
        raise NotFoundError("Utilisateur introuvable")
    return user


async def admin_list_users(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    q: str | None = None,
    role: UserRole | None = None,
    status: UserStatus | None = None,
) -> Page[UserAdminOut]:
    query = select(User)
    if q and q.strip():
        term = q.strip()
        conditions = [User.full_name.ilike(f"%{term}%"), User.email.ilike(f"%{term.lower()}%")]
        try:
            conditions.append(User.phone == normalize_phone(term))
        except ValueError:
            conditions.append(User.phone.ilike(f"%{term}%"))
        query = query.where(or_(*conditions))
    if role:
        query = query.where(
            User.id.in_(select(UserRoleAssignment.user_id).where(UserRoleAssignment.role == role))
        )
    if status:
        query = query.where(User.status == status)

    users, total = await paginate(db, query.order_by(User.created_at.desc(), User.id), pagination)
    return Page.build([_admin_out(u) for u in users], total, pagination)


async def admin_get_user(db: AsyncSession, user_id: uuid.UUID) -> UserAdminOut:
    return _admin_out(await _get_user(db, user_id))


async def admin_set_status(
    db: AsyncSession, admin: User, user_id: uuid.UUID, data: UserStatusUpdate
) -> UserAdminOut:
    target = await _get_user(db, user_id)

    if data.status == UserStatus.DEACTIVATED:
        raise BusinessRuleError(
            "La suppression d'un compte est réservée à son titulaire ; utilisez la suspension",
            code="use_suspension",
        )
    if target.id == admin.id:
        raise BusinessRuleError("Vous ne pouvez pas modifier le statut de votre propre compte", code="self_action")
    if target.status == UserStatus.DEACTIVATED:
        raise BusinessRuleError("Ce compte a été supprimé par son titulaire", code="account_deleted")
    if target.has_role(*PRIVILEGED_ROLES) and not admin.has_role(UserRole.SUPER_ADMIN):
        raise ForbiddenError("Seul un super-administrateur peut suspendre un administrateur", code="super_admin_required")

    target.status = data.status
    if data.status == UserStatus.SUSPENDED:
        # Déconnexion immédiate de tous les appareils (le motif est conservé par le journal d'audit)
        await auth_service.logout_all(db, target)   # commit inclus
    else:
        await db.commit()
    return _admin_out(target)


async def admin_set_roles(
    db: AsyncSession, admin: User, user_id: uuid.UUID, data: UserRolesUpdate
) -> UserAdminOut:
    target = await _get_user(db, user_id)
    wanted = set(data.roles) | {UserRole.USER}           # « user » toujours conservé
    current = {r.role for r in target.roles}
    changed = wanted ^ current

    if changed & PRIVILEGED_ROLES and not admin.has_role(UserRole.SUPER_ADMIN):
        raise ForbiddenError(
            "Seul un super-administrateur peut attribuer ou retirer les rôles d'administration",
            code="super_admin_required",
        )
    if target.id == admin.id and UserRole.SUPER_ADMIN in current and UserRole.SUPER_ADMIN not in wanted:
        raise BusinessRuleError("Vous ne pouvez pas retirer votre propre rôle de super-administrateur", code="self_action")

    for assignment in list(target.roles):
        if assignment.role not in wanted:
            target.roles.remove(assignment)
    for role in wanted - current:
        target.roles.append(UserRoleAssignment(role=role))

    await db.commit()
    await db.refresh(target)
    return _admin_out(target)