"""
Logique du module announcements.

- Public   : recherche filtrée, fiche par slug, cartes par identifiants (favoris, feed)
- Business : création (brouillon ou publication immédiate), modification,
             publication, retrait — sur les annonces des lieux que je gère
- Admin    : liste, retrait avec motif, rétablissement, mise en avant

Publication sans validation admin préalable : le lieu est déjà validé.
"""

import uuid
from dataclasses import dataclass, field
from datetime import datetime

from sqlalchemy import delete, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import AnnouncementStatus, SpaceStatus
from app.core.exceptions import BusinessRuleError, NotFoundError
from app.core.filters import local_now
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import ensure_space_access
from app.core.utils import slugify, utcnow
from app.modules.announcements import search
from app.modules.announcements.models import Announcement, AnnouncementCategoryLink
from app.modules.announcements.schemas import (
    AnnouncementBusinessOut,
    AnnouncementCardOut,
    AnnouncementCategoryOut,
    AnnouncementCreate,
    AnnouncementDetailOut,
    AnnouncementSearchParams,
    AnnouncementSpaceOut,
    AnnouncementUpdate,
)
from app.modules.catalog import service as catalog_service
from app.modules.catalog.models import EventCategory
from app.modules.favorites.models import FavoriteAnnouncement
from app.modules.geo import service as geo_service
from app.modules.geo.models import City, Commune
from app.modules.spaces.models import Space, SpaceManager
from app.modules.users.models import User


# ======================================================================
# Chargement en lot
# ======================================================================

@dataclass
class _Refs:
    spaces: dict[uuid.UUID, Space] = field(default_factory=dict)
    city_names: dict[uuid.UUID, str] = field(default_factory=dict)
    commune_names: dict[uuid.UUID, str] = field(default_factory=dict)
    categories: dict[uuid.UUID, list[AnnouncementCategoryOut]] = field(default_factory=dict)


async def _names(db: AsyncSession, model, ids) -> dict[uuid.UUID, str]:  # noqa: ANN001
    wanted = {i for i in ids if i}
    if not wanted:
        return {}
    rows = await db.execute(select(model.id, model.name).where(model.id.in_(wanted)))
    return {row.id: row.name for row in rows}


async def _load_refs(
    db: AsyncSession,
    announcements: list[Announcement],
    spaces: list[Space] | None = None,
) -> _Refs:
    refs = _Refs()
    if not announcements:
        return refs

    if spaces is None:
        spaces = list(
            await db.scalars(select(Space).where(Space.id.in_({a.space_id for a in announcements})))
        )
    refs.spaces = {s.id: s for s in spaces}
    refs.city_names = await _names(db, City, (s.city_id for s in spaces))
    refs.commune_names = await _names(db, Commune, (s.commune_id for s in spaces))

    rows = await db.execute(
        select(AnnouncementCategoryLink.announcement_id, EventCategory)
        .join(EventCategory, EventCategory.id == AnnouncementCategoryLink.event_category_id)
        .where(AnnouncementCategoryLink.announcement_id.in_([a.id for a in announcements]))
        .order_by(EventCategory.sort_order)
    )
    for announcement_id, category in rows:
        refs.categories.setdefault(announcement_id, []).append(
            AnnouncementCategoryOut(
                id=category.id,
                name=category.name,
                slug=category.slug,
                icon=category.icon,
                color=category.color,
            )
        )
    return refs


async def _favorite_ids(
    db: AsyncSession, viewer: User | None, ids: list[uuid.UUID]
) -> set[uuid.UUID]:
    if viewer is None or not ids:
        return set()
    rows = await db.scalars(
        select(FavoriteAnnouncement.announcement_id).where(
            FavoriteAnnouncement.user_id == viewer.id,
            FavoriteAnnouncement.announcement_id.in_(ids),
        )
    )
    return set(rows)


# ======================================================================
# Mise en forme
# ======================================================================

def share_url(slug: str) -> str:
    return f"{settings.PUBLIC_WEB_URL.rstrip('/')}/annonces/{slug}"


def _card_data(
    a: Announcement, refs: _Refs, now: datetime, distance_m: float | None = None
) -> dict:
    space = refs.spaces[a.space_id]
    return {
        "id": a.id,
        "slug": a.slug,
        "title": a.title,
        "type": a.type,
        "image_url": a.image_url,
        "starts_at": a.starts_at,
        "ends_at": a.ends_at,
        "is_free": a.is_free,
        "price_from": a.price_from,
        "categories": refs.categories.get(a.id, []),
        "space": AnnouncementSpaceOut(
            id=space.id,
            slug=space.slug,
            name=space.name,
            city_name=refs.city_names.get(space.city_id, ""),
            commune_name=refs.commune_names.get(space.commune_id),
        ),
        "distance_m": int(distance_m) if distance_m is not None else None,
        "is_featured": bool(a.featured_until and a.featured_until > now),
        "is_past": (a.ends_at or a.starts_at) < now,
    }


def _detail_data(a: Announcement, refs: _Refs, now: datetime) -> dict:
    space = refs.spaces[a.space_id]
    data = _card_data(a, refs, now)
    data.update(
        {
            "description": a.description,
            "address": space.address,
            "coordinates": geo_service.geom_to_coordinates(space.location),
            "phone": space.phone,
            "whatsapp": space.whatsapp,
            "share_url": share_url(a.slug),
            "video_url": a.video_url,
            "video_duration_seconds": a.video_duration_seconds,
        }
    )
    return data


async def _business_out(db: AsyncSession, a: Announcement) -> AnnouncementBusinessOut:
    refs = await _load_refs(db, [a])
    data = _detail_data(a, refs, utcnow())
    data.update(
        {
            "status": a.status,
            "removed_reason": a.removed_reason,
            "view_count": a.view_count,
            "published_at": a.published_at,
            "featured_until": a.featured_until,
            "created_at": a.created_at,
            "updated_at": a.updated_at,
        }
    )
    return AnnouncementBusinessOut(**data)


# ======================================================================
# Public
# ======================================================================

async def search_announcements(
    db: AsyncSession,
    params: AnnouncementSearchParams,
    pagination: PaginationParams,
    viewer: User | None = None,
) -> Page[AnnouncementCardOut]:
    now = utcnow()
    query = search.build_public_query(params, now=now, local_moment=local_now())
    rows, total = await paginate(db, query, pagination, scalars=False)

    announcements = [row[0] for row in rows]
    refs = await _load_refs(db, announcements, spaces=[row[1] for row in rows])
    favorites = await _favorite_ids(db, viewer, [a.id for a in announcements])

    items = [
        AnnouncementCardOut(**_card_data(a, refs, now, distance), is_favorite=a.id in favorites)
        for a, _, distance in rows
    ]
    return Page.build(items, total, pagination)


async def get_public_announcement(
    db: AsyncSession, slug: str, viewer: User | None = None
) -> AnnouncementDetailOut:
    """Une annonce terminée reste consultable (lien partagé), avec is_past = true."""
    row = (
        await db.execute(
            select(Announcement, Space)
            .join(Space, Space.id == Announcement.space_id)
            .where(
                Announcement.slug == slug,
                Announcement.status == AnnouncementStatus.PUBLISHED,
                Space.status == SpaceStatus.PUBLISHED,
            )
        )
    ).first()
    if row is None:
        raise NotFoundError("Annonce introuvable")
    announcement, space = row

    await db.execute(
        update(Announcement)
        .where(Announcement.id == announcement.id)
        .values(view_count=Announcement.view_count + 1)
    )
    await db.commit()

    refs = await _load_refs(db, [announcement], spaces=[space])
    data = _detail_data(announcement, refs, utcnow())
    data["is_favorite"] = announcement.id in await _favorite_ids(db, viewer, [announcement.id])
    return AnnouncementDetailOut(**data)


async def get_announcement_cards(
    db: AsyncSession, ids: list[uuid.UUID], viewer: User | None = None
) -> list[AnnouncementCardOut]:
    """Cartes des annonces publiées (lieu publié), dans l'ordre demandé. Pour favorites et feed."""
    if not ids:
        return []
    rows = (
        await db.execute(
            select(Announcement, Space)
            .join(Space, Space.id == Announcement.space_id)
            .where(
                Announcement.id.in_(ids),
                Announcement.status == AnnouncementStatus.PUBLISHED,
                Space.status == SpaceStatus.PUBLISHED,
            )
        )
    ).all()
    announcements = [r[0] for r in rows]
    refs = await _load_refs(db, announcements, spaces=[r[1] for r in rows])
    favorites = await _favorite_ids(db, viewer, [a.id for a in announcements])
    now = utcnow()

    by_id = {
        a.id: AnnouncementCardOut(**_card_data(a, refs, now), is_favorite=a.id in favorites)
        for a in announcements
    }
    return [by_id[i] for i in ids if i in by_id]


async def get_published_announcement(db: AsyncSession, announcement_id: uuid.UUID) -> Announcement:
    """Utilisé par favorites pour vérifier qu'une annonce est consultable."""
    row = (
        await db.execute(
            select(Announcement)
            .join(Space, Space.id == Announcement.space_id)
            .where(
                Announcement.id == announcement_id,
                Announcement.status == AnnouncementStatus.PUBLISHED,
                Space.status == SpaceStatus.PUBLISHED,
            )
        )
    ).scalar_one_or_none()
    if row is None:
        raise NotFoundError("Annonce introuvable")
    return row


# ======================================================================
# Outils d'écriture
# ======================================================================

async def _unique_slug(db: AsyncSession, base: str) -> str:
    slug, suffix = base, 2
    while await db.scalar(select(Announcement.id).where(Announcement.slug == slug)):
        slug = f"{base}-{suffix}"
        suffix += 1
    return slug


async def _replace_categories(
    db: AsyncSession, announcement_id: uuid.UUID, category_ids: list[uuid.UUID]
) -> None:
    valid_ids = await catalog_service.filter_active_event_category_ids(db, category_ids)
    await db.execute(
        delete(AnnouncementCategoryLink).where(
            AnnouncementCategoryLink.announcement_id == announcement_id
        )
    )
    db.add_all(
        AnnouncementCategoryLink(announcement_id=announcement_id, event_category_id=cid)
        for cid in valid_ids
    )


async def _get(db: AsyncSession, announcement_id: uuid.UUID) -> Announcement:
    announcement = await db.get(Announcement, announcement_id)
    if announcement is None:
        raise NotFoundError("Annonce introuvable")
    return announcement


async def _ensure_publishable(db: AsyncSession, a: Announcement) -> None:
    missing = []
    if not a.image_url:
        missing.append("image")
    if (a.ends_at or a.starts_at) <= utcnow():
        missing.append("date de fin dans le futur")
    space_status = await db.scalar(select(Space.status).where(Space.id == a.space_id))
    if space_status != SpaceStatus.PUBLISHED:
        missing.append("lieu publié (votre fiche doit d'abord être validée)")
    if missing:
        raise BusinessRuleError(
            "Impossible de publier : " + ", ".join(missing),
            code="announcement_incomplete",
            details={"missing": missing},
        )


def _ensure_period(starts_at: datetime, ends_at: datetime | None) -> None:
    if ends_at and ends_at <= starts_at:
        raise BusinessRuleError("La fin doit être postérieure au début", code="invalid_period")


def _publish(a: Announcement) -> None:
    a.status = AnnouncementStatus.PUBLISHED
    a.published_at = a.published_at or utcnow()


async def _apply_update(db: AsyncSession, a: Announcement, data: AnnouncementUpdate) -> None:
    if a.status == AnnouncementStatus.REMOVED:
        raise BusinessRuleError("Cette annonce a été retirée par la modération", code="announcement_removed")

    changes = data.model_dump(exclude_unset=True)
    category_ids = changes.pop("event_category_ids", None)

    for required in ("title", "type", "starts_at", "ends_at", "is_free"):
        if required in changes and changes[required] is None:
            changes.pop(required)

    # Cohérence finale (valeurs fusionnées avec l'existant)
    starts_at = changes.get("starts_at", a.starts_at)
    ends_at = changes.get("ends_at", a.ends_at)
    is_free = changes.get("is_free", a.is_free)
    price_from = changes.get("price_from", a.price_from)
    if is_free and "is_free" in changes:
        price_from = changes["price_from"] = None
    _ensure_period(starts_at, ends_at)
    if is_free and price_from is not None:
        raise BusinessRuleError("Une annonce gratuite ne peut pas avoir de prix", code="invalid_price")

    # Une annonce publiée garde son image (exigée pour publier).
    # Vérifié avant toute écriture : en cas de refus, l'objet en session reste intact.
    if a.status == AnnouncementStatus.PUBLISHED and "image_url" in changes and not changes["image_url"]:
        raise BusinessRuleError(
            "Une annonce publiée doit garder une image",
            code="announcement_incomplete",
            details={"missing": ["image"]},
        )

    for key, value in changes.items():
        setattr(a, key, value)
    if category_ids is not None:
        await _replace_categories(db, a.id, category_ids)
    a.updated_at = utcnow()


# ======================================================================
# Business (gestionnaire du lieu)
# ======================================================================

async def create_announcement(
    db: AsyncSession, user: User, data: AnnouncementCreate
) -> AnnouncementBusinessOut:
    await ensure_space_access(db, user, data.space_id)
    space = await db.get(Space, data.space_id)
    if space.status == SpaceStatus.ARCHIVED:
        raise BusinessRuleError("Ce lieu est archivé", code="space_archived")
    _ensure_period(data.starts_at, data.ends_at)

    announcement = Announcement(
        id=uuid.uuid4(),
        slug=await _unique_slug(db, slugify(f"{data.title} {space.name}")),
        space_id=data.space_id,
        title=data.title.strip(),
        type=data.type,
        description=data.description,
        image_url=data.image_url,
        video_url=data.video_url,
        video_duration_seconds=data.video_duration_seconds,
        starts_at=data.starts_at,
        ends_at=data.ends_at,
        is_free=data.is_free,
        price_from=None if data.is_free else data.price_from,
        status=AnnouncementStatus.DRAFT,
        created_by=user.id,
    )
    db.add(announcement)
    await db.flush()
    await _replace_categories(db, announcement.id, data.event_category_ids)

    if data.publish:
        await _ensure_publishable(db, announcement)
        _publish(announcement)

    await db.commit()
    return await _business_out(db, announcement)


async def list_my_announcements(
    db: AsyncSession,
    user: User,
    pagination: PaginationParams,
    *,
    space_id: uuid.UUID | None = None,
    status: AnnouncementStatus | None = None,
) -> Page[AnnouncementBusinessOut]:
    query = (
        select(Announcement)
        .join(SpaceManager, SpaceManager.space_id == Announcement.space_id)
        .where(SpaceManager.user_id == user.id)
    )
    if space_id:
        query = query.where(Announcement.space_id == space_id)
    if status:
        query = query.where(Announcement.status == status)
    query = query.order_by(Announcement.starts_at.desc(), Announcement.id)

    announcements, total = await paginate(db, query, pagination)
    items = [await _business_out(db, a) for a in announcements]
    return Page.build(items, total, pagination)


async def _get_managed(db: AsyncSession, user: User, announcement_id: uuid.UUID) -> Announcement:
    announcement = await _get(db, announcement_id)
    await ensure_space_access(db, user, announcement.space_id)
    return announcement


async def get_my_announcement(
    db: AsyncSession, user: User, announcement_id: uuid.UUID
) -> AnnouncementBusinessOut:
    return await _business_out(db, await _get_managed(db, user, announcement_id))


async def update_my_announcement(
    db: AsyncSession, user: User, announcement_id: uuid.UUID, data: AnnouncementUpdate
) -> AnnouncementBusinessOut:
    announcement = await _get_managed(db, user, announcement_id)
    await _apply_update(db, announcement, data)
    await db.commit()
    return await _business_out(db, announcement)


async def publish_my_announcement(
    db: AsyncSession, user: User, announcement_id: uuid.UUID
) -> AnnouncementBusinessOut:
    announcement = await _get_managed(db, user, announcement_id)
    if announcement.status not in (AnnouncementStatus.DRAFT, AnnouncementStatus.WITHDRAWN):
        raise BusinessRuleError(
            "Seule une annonce en brouillon ou retirée peut être publiée", code="invalid_status"
        )
    await _ensure_publishable(db, announcement)
    _publish(announcement)
    await db.commit()
    return await _business_out(db, announcement)


async def withdraw_my_announcement(
    db: AsyncSession, user: User, announcement_id: uuid.UUID
) -> AnnouncementBusinessOut:
    announcement = await _get_managed(db, user, announcement_id)
    if announcement.status != AnnouncementStatus.PUBLISHED:
        raise BusinessRuleError("Seule une annonce publiée peut être retirée", code="invalid_status")
    announcement.status = AnnouncementStatus.WITHDRAWN
    announcement.featured_until = None
    await db.commit()
    return await _business_out(db, announcement)


# ======================================================================
# Administration
# ======================================================================

async def admin_list_announcements(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: AnnouncementStatus | None = None,
    q: str | None = None,
    space_id: uuid.UUID | None = None,
) -> Page[AnnouncementBusinessOut]:
    query = search.build_admin_query(status=status, q=q, space_id=space_id)
    announcements, total = await paginate(db, query, pagination)
    items = [await _business_out(db, a) for a in announcements]
    return Page.build(items, total, pagination)


async def admin_get_announcement(db: AsyncSession, announcement_id: uuid.UUID) -> AnnouncementBusinessOut:
    return await _business_out(db, await _get(db, announcement_id))


async def admin_remove(
    db: AsyncSession, announcement_id: uuid.UUID, reason: str
) -> AnnouncementBusinessOut:
    announcement = await _get(db, announcement_id)
    announcement.status = AnnouncementStatus.REMOVED
    announcement.removed_reason = reason
    announcement.featured_until = None
    await db.commit()
    return await _business_out(db, announcement)


async def admin_restore(db: AsyncSession, announcement_id: uuid.UUID) -> AnnouncementBusinessOut:
    announcement = await _get(db, announcement_id)
    if announcement.status != AnnouncementStatus.REMOVED:
        raise BusinessRuleError("Cette annonce n'a pas été retirée par la modération", code="invalid_status")
    _publish(announcement)
    announcement.removed_reason = None
    await db.commit()
    return await _business_out(db, announcement)


async def admin_set_featured(
    db: AsyncSession, announcement_id: uuid.UUID, featured_until: datetime | None
) -> AnnouncementBusinessOut:
    announcement = await _get(db, announcement_id)
    if featured_until is not None and announcement.status != AnnouncementStatus.PUBLISHED:
        raise BusinessRuleError("Seule une annonce publiée peut être mise à la une", code="invalid_status")
    announcement.featured_until = featured_until
    await db.commit()
    return await _business_out(db, announcement)