"""
Logique du module organizers.

- Business : créer mon profil organisateur, le modifier, gérer l'équipe
- Public   : vitrine d'un organisateur (« Organisé par … »)
- Admin    : liste, niveaux de vérification, suspension
- Pour les autres modules : get_organizer(), ensure_can_sell()

Règles :
- le créateur devient propriétaire et reçoit le rôle global « organizer » ;
- modifier les informations légales d'un organisateur vérifié (niveau ≥ 3)
  le ramène au niveau 2 : la nouvelle identité doit être revérifiée ;
- un organisateur garde toujours au moins un propriétaire ;
- tout membre ajouté à une équipe reçoit le rôle global « organizer » : les gestionnaires
  accèdent ainsi au dashboard et les contrôleurs au mode scan de l'app (droits fins par rôle d'équipe).
"""

import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import OrganizerMemberRole, OrganizerStatus, UserRole, UserStatus, VerificationLevel
from app.core.exceptions import BusinessRuleError, ConflictError, ForbiddenError, NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import (
    ORGANIZER_ALL_MEMBERS,
    ORGANIZER_MANAGERS,
    ORGANIZER_OWNER_ONLY,
    ensure_organizer_access,
)
from app.core.utils import slugify, utcnow
from app.modules.geo import service as geo_service
from app.modules.notifications import service as notifications_service
from app.modules.organizers.models import Organizer, OrganizerMember
from app.modules.organizers.schemas import (
    OrganizerBusinessOut,
    OrganizerCreate,
    OrganizerMemberAdd,
    OrganizerMemberOut,
    OrganizerPublicOut,
    OrganizerUpdate,
)
from app.modules.users import service as users_service
from app.modules.users.models import User
from app.modules.users.schemas import normalize_email, normalize_phone

LEGAL_FIELDS = ("legal_name", "rccm", "tax_number")


# ======================================================================
# Mise en forme
# ======================================================================

async def _public_data(db: AsyncSession, org: Organizer) -> dict:
    city_name = await geo_service.get_city_name(db, org.city_id) if org.city_id else None
    return {
        "id": org.id,
        "slug": org.slug,
        "name": org.name,
        "description": org.description,
        "logo_url": org.logo_url,
        "city_name": city_name,
        "is_verified": org.verification_level >= VerificationLevel.IDENTITY_VERIFIED,
    }


async def public_out(db: AsyncSession, org: Organizer) -> OrganizerPublicOut:
    return OrganizerPublicOut(**await _public_data(db, org))


async def _business_out(
    db: AsyncSession, org: Organizer, role: OrganizerMemberRole | None = None
) -> OrganizerBusinessOut:
    data = await _public_data(db, org)
    data.update(
        {
            "city_id": org.city_id,
            "phone": org.phone,
            "whatsapp": org.whatsapp,
            "email": org.email,
            "website": org.website,
            "legal_name": org.legal_name,
            "rccm": org.rccm,
            "tax_number": org.tax_number,
            "verification_level": VerificationLevel(org.verification_level),
            "verification_note": org.verification_note,
            "verified_at": org.verified_at,
            "can_sell_tickets": org.can_sell_tickets,
            "status": org.status,
            "suspension_reason": org.suspension_reason,
            "my_role": role,
            "created_at": org.created_at,
            "updated_at": org.updated_at,
        }
    )
    return OrganizerBusinessOut(**data)


# ======================================================================
# Outils
# ======================================================================

async def get_organizer(db: AsyncSession, organizer_id: uuid.UUID) -> Organizer:
    org = await db.get(Organizer, organizer_id)
    if org is None:
        raise NotFoundError("Organisateur introuvable")
    return org


def ensure_active(org: Organizer) -> None:
    """Utilisé par events : un organisateur suspendu ne crée ni ne publie d'événement."""
    if org.status != OrganizerStatus.ACTIVE:
        raise BusinessRuleError("Cet organisateur est suspendu", code="organizer_suspended")


def ensure_can_sell(org: Organizer) -> None:
    """Utilisé par ticketing : vente réservée au niveau 4 et à un organisateur actif."""
    ensure_active(org)
    if not org.can_sell_tickets:
        raise BusinessRuleError(
            "La vente de billets nécessite un organisateur vérifié (niveau 4)",
            code="organizer_not_verified",
        )


async def _unique_slug(db: AsyncSession, base: str) -> str:
    slug, suffix = base, 2
    while await db.scalar(select(Organizer.id).where(Organizer.slug == slug)):
        slug = f"{base}-{suffix}"
        suffix += 1
    return slug


async def _count_owners(db: AsyncSession, organizer_id: uuid.UUID) -> int:
    return await db.scalar(
        select(func.count()).select_from(OrganizerMember).where(
            OrganizerMember.organizer_id == organizer_id,
            OrganizerMember.role == OrganizerMemberRole.OWNER,
        )
    ) or 0


async def _find_user(db: AsyncSession, identifier: str) -> User | None:
    identifier = identifier.strip()
    if "@" in identifier:
        return await db.scalar(select(User).where(User.email == normalize_email(identifier)))
    try:
        phone = normalize_phone(identifier)
    except ValueError:
        return None
    return await db.scalar(select(User).where(User.phone == phone))


async def _get_member(
    db: AsyncSession, organizer_id: uuid.UUID, user_id: uuid.UUID
) -> OrganizerMember:
    member = await db.scalar(
        select(OrganizerMember).where(
            OrganizerMember.organizer_id == organizer_id,
            OrganizerMember.user_id == user_id,
        )
    )
    if member is None:
        raise NotFoundError("Membre introuvable")
    return member


# ======================================================================
# Business
# ======================================================================

async def create_organizer(db: AsyncSession, user: User, data: OrganizerCreate) -> OrganizerBusinessOut:
    if data.city_id:
        await geo_service.validate_location(db, city_id=data.city_id, commune_id=None, neighborhood_id=None)

    org = Organizer(
        id=uuid.uuid4(),
        slug=await _unique_slug(db, slugify(data.name)),
        name=data.name.strip(),
        description=data.description,
        logo_url=data.logo_url,
        city_id=data.city_id,
        phone=data.phone,
        whatsapp=data.whatsapp,
        email=data.email,
        website=data.website,
        legal_name=data.legal_name,
        rccm=data.rccm,
        tax_number=data.tax_number,
        verification_level=VerificationLevel.ACCOUNT_CREATED,
        status=OrganizerStatus.ACTIVE,
        created_by=user.id,
    )
    db.add(org)
    await db.flush()

    db.add(OrganizerMember(organizer_id=org.id, user_id=user.id, role=OrganizerMemberRole.OWNER))
    users_service.add_role(user, UserRole.ORGANIZER)

    await db.commit()
    return await _business_out(db, org, OrganizerMemberRole.OWNER)


async def list_my_organizers(db: AsyncSession, user: User) -> list[OrganizerBusinessOut]:
    rows = await db.execute(
        select(Organizer, OrganizerMember.role)
        .join(OrganizerMember, OrganizerMember.organizer_id == Organizer.id)
        .where(OrganizerMember.user_id == user.id)
        .order_by(Organizer.name)
    )
    return [await _business_out(db, org, role) for org, role in rows]


async def get_my_organizer(db: AsyncSession, user: User, organizer_id: uuid.UUID) -> OrganizerBusinessOut:
    role = await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_ALL_MEMBERS)
    return await _business_out(db, await get_organizer(db, organizer_id), role)


async def update_my_organizer(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, data: OrganizerUpdate
) -> OrganizerBusinessOut:
    role = await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    org = await get_organizer(db, organizer_id)
    changes = data.model_dump(exclude_unset=True)

    if "name" in changes and not changes["name"]:
        changes.pop("name")

    legal_changes = {
        k: v for k, v in changes.items() if k in LEGAL_FIELDS and v != getattr(org, k)
    }
    if legal_changes and role == OrganizerMemberRole.MANAGER:
        raise ForbiddenError(
            "Seul le propriétaire peut modifier les informations légales", code="owner_required"
        )

    if "city_id" in changes and changes["city_id"]:
        await geo_service.validate_location(
            db, city_id=changes["city_id"], commune_id=None, neighborhood_id=None
        )

    for key, value in changes.items():
        setattr(org, key, value)

    # Nouvelle identité légale sur un organisateur vérifié → revérification
    if legal_changes and org.verification_level >= VerificationLevel.IDENTITY_VERIFIED:
        org.verification_level = VerificationLevel.CONTACT_VERIFIED
        org.verification_note = "Informations légales modifiées : nouvelle vérification nécessaire"
        org.verified_at = None

    org.updated_at = utcnow()
    await db.commit()
    return await _business_out(db, org, role)


# --- Équipe ---

async def list_members(db: AsyncSession, user: User, organizer_id: uuid.UUID) -> list[OrganizerMemberOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_ALL_MEMBERS)
    rows = await db.execute(
        select(OrganizerMember, User)
        .join(User, User.id == OrganizerMember.user_id)
        .where(OrganizerMember.organizer_id == organizer_id)
        .order_by(OrganizerMember.created_at)
    )
    return [
        OrganizerMemberOut(
            user_id=u.id,
            full_name=u.full_name,
            phone=u.phone,
            email=u.email,
            avatar_url=u.avatar_url,
            role=m.role,
            created_at=m.created_at,
        )
        for m, u in rows
    ]


async def add_member(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, data: OrganizerMemberAdd
) -> list[OrganizerMemberOut]:
    role = await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    # Un gestionnaire peut ajouter des contrôleurs ; seul le propriétaire nomme gestionnaires et propriétaires
    if role == OrganizerMemberRole.MANAGER and data.role != OrganizerMemberRole.CONTROLLER:
        raise ForbiddenError("Un gestionnaire ne peut ajouter que des contrôleurs", code="owner_required")

    new_member = await _find_user(db, data.identifier)
    if new_member is None or new_member.status != UserStatus.ACTIVE:
        raise NotFoundError(
            "Aucun compte PLAN SHAP actif avec ce téléphone ou cet e-mail", code="user_not_found"
        )

    exists = await db.scalar(
        select(OrganizerMember.id).where(
            OrganizerMember.organizer_id == organizer_id,
            OrganizerMember.user_id == new_member.id,
        )
    )
    if exists:
        raise ConflictError("Cette personne fait déjà partie de l'équipe", code="already_member")

    db.add(OrganizerMember(organizer_id=organizer_id, user_id=new_member.id, role=data.role))
    # Sans ce rôle, le membre ne voit ni l'espace organisateur du dashboard ni le mode scan
    users_service.add_role(new_member, UserRole.ORGANIZER)
    await db.commit()
    return await list_members(db, user, organizer_id)


async def update_member_role(
    db: AsyncSession,
    user: User,
    organizer_id: uuid.UUID,
    member_user_id: uuid.UUID,
    new_role: OrganizerMemberRole,
) -> list[OrganizerMemberOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)
    member = await _get_member(db, organizer_id, member_user_id)

    if (
        member.role == OrganizerMemberRole.OWNER
        and new_role != OrganizerMemberRole.OWNER
        and await _count_owners(db, organizer_id) <= 1
    ):
        raise BusinessRuleError("L'organisateur doit garder au moins un propriétaire", code="last_owner")

    member.role = new_role
    await db.commit()
    return await list_members(db, user, organizer_id)


async def remove_member(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, member_user_id: uuid.UUID
) -> list[OrganizerMemberOut]:
    role = await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_ALL_MEMBERS)
    member = await _get_member(db, organizer_id, member_user_id)

    leaving_myself = member_user_id == user.id
    if not leaving_myself and role not in (None, OrganizerMemberRole.OWNER):
        raise ForbiddenError("Seul le propriétaire peut retirer un membre", code="owner_required")
    if member.role == OrganizerMemberRole.OWNER and await _count_owners(db, organizer_id) <= 1:
        raise BusinessRuleError("L'organisateur doit garder au moins un propriétaire", code="last_owner")

    await db.delete(member)
    await db.commit()
    if leaving_myself and role is not None:
        return []
    return await list_members(db, user, organizer_id)


# ======================================================================
# Public
# ======================================================================

async def get_public_organizer(db: AsyncSession, slug: str) -> OrganizerPublicOut:
    org = await db.scalar(
        select(Organizer).where(Organizer.slug == slug, Organizer.status == OrganizerStatus.ACTIVE)
    )
    if org is None:
        raise NotFoundError("Organisateur introuvable")
    return await public_out(db, org)


# ======================================================================
# Administration
# ======================================================================

async def admin_list_organizers(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    q: str | None = None,
    level: VerificationLevel | None = None,
    status: OrganizerStatus | None = None,
) -> Page[OrganizerBusinessOut]:
    query = select(Organizer)
    if q and q.strip():
        query = query.where(func.unaccent(func.lower(Organizer.name)).like(
            func.unaccent(func.lower(f"%{q.strip()}%"))
        ))
    if level is not None:
        query = query.where(Organizer.verification_level == int(level))
    if status:
        query = query.where(Organizer.status == status)
    query = query.order_by(Organizer.created_at.desc(), Organizer.id)

    orgs, total = await paginate(db, query, pagination)
    items = [await _business_out(db, org) for org in orgs]
    return Page.build(items, total, pagination)


async def admin_get_organizer(db: AsyncSession, organizer_id: uuid.UUID) -> OrganizerBusinessOut:
    return await _business_out(db, await get_organizer(db, organizer_id))


async def admin_set_verification(
    db: AsyncSession,
    admin: User,
    organizer_id: uuid.UUID,
    level: VerificationLevel,
    note: str | None,
) -> OrganizerBusinessOut:
    org = await get_organizer(db, organizer_id)
    previous_level = org.verification_level

    org.verification_level = int(level)
    org.verification_note = note
    org.verified_by = admin.id
    org.verified_at = utcnow() if level >= VerificationLevel.IDENTITY_VERIFIED else None

    # Notification seulement en cas de montée au niveau 3 ou 4
    if level >= VerificationLevel.IDENTITY_VERIFIED and level > previous_level:
        await notifications_service.notify_organizer_verified(db, org)
    await db.commit()
    return await _business_out(db, org)


async def admin_suspend(db: AsyncSession, organizer_id: uuid.UUID, reason: str) -> OrganizerBusinessOut:
    org = await get_organizer(db, organizer_id)
    org.status = OrganizerStatus.SUSPENDED
    org.suspension_reason = reason
    await db.commit()
    return await _business_out(db, org)


async def admin_reactivate(db: AsyncSession, organizer_id: uuid.UUID) -> OrganizerBusinessOut:
    org = await get_organizer(db, organizer_id)
    org.status = OrganizerStatus.ACTIVE
    org.suspension_reason = None
    await db.commit()
    return await _business_out(db, org)