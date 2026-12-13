"""
Logique du module spaces.

- Public   : recherche, fiche par slug, cartes par identifiants (favoris)
- Business : création, modification, soumission, galerie
- Admin    : liste, création directe, publication, refus, suspension,
             archivage, mise en avant, gestionnaires

Règle de lecture inter-modules : lecture seule en lot des tables geo/catalog
pour l'affichage ; validations via geo_service / catalog_service.
"""

import uuid
from dataclasses import dataclass, field
from datetime import datetime

from sqlalchemy import case, delete, func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import ReviewStatus, SpaceManagerRole, SpaceStatus, UserRole
from app.core.exceptions import BadRequestError, BusinessRuleError, NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import ensure_space_access
from app.core.utils import slugify, utcnow
from app.modules.catalog import service as catalog_service
from app.modules.catalog.models import Category, Service, SpaceType
from app.modules.catalog.schemas import ServiceOut
from app.modules.geo import service as geo_service
from app.modules.geo.models import City, Commune, Neighborhood
from app.modules.notifications import service as notifications_service
from app.modules.spaces import opening, search
from app.modules.favorites.models import FavoriteSpace
from app.modules.reviews.models import Review
from app.modules.spaces.models import (
    Space,
    SpaceManager,
    SpaceMedia,
    SpaceOpeningHours,
    SpaceService,
)
from app.modules.spaces.schemas import (
    OpeningSlot,
    SpaceBusinessOut,
    SpaceCardOut,
    SpaceCategoryOut,
    SpaceCreate,
    SpaceDetailOut,
    SpaceManagerAdd,
    SpaceManagerOut,
    SpaceMediaIn,
    SpaceMediaOut,
    SpaceSearchParams,
    SpaceUpdate,
)
from app.modules.users.models import User

MAX_MEDIA_PER_SPACE = 20


# ======================================================================
# Chargement en lot des références (évite N requêtes par page)
# ======================================================================

@dataclass
class _Refs:
    categories: dict[uuid.UUID, Category] = field(default_factory=dict)
    type_names: dict[uuid.UUID, str] = field(default_factory=dict)
    city_names: dict[uuid.UUID, str] = field(default_factory=dict)
    commune_names: dict[uuid.UUID, str] = field(default_factory=dict)
    neighborhood_names: dict[uuid.UUID, str] = field(default_factory=dict)
    slots: dict[uuid.UUID, list[SpaceOpeningHours]] = field(default_factory=dict)


async def _names(db: AsyncSession, model, ids) -> dict[uuid.UUID, str]:  # noqa: ANN001
    wanted = {i for i in ids if i}
    if not wanted:
        return {}
    rows = await db.execute(select(model.id, model.name).where(model.id.in_(wanted)))
    return {row.id: row.name for row in rows}


async def _load_refs(db: AsyncSession, spaces: list[Space]) -> _Refs:
    refs = _Refs()
    if not spaces:
        return refs

    categories = await db.scalars(
        select(Category).where(Category.id.in_({s.category_id for s in spaces}))
    )
    refs.categories = {c.id: c for c in categories}
    refs.type_names = await _names(db, SpaceType, (s.space_type_id for s in spaces))
    refs.city_names = await _names(db, City, (s.city_id for s in spaces))
    refs.commune_names = await _names(db, Commune, (s.commune_id for s in spaces))
    refs.neighborhood_names = await _names(db, Neighborhood, (s.neighborhood_id for s in spaces))

    slots = await db.scalars(
        select(SpaceOpeningHours)
        .where(SpaceOpeningHours.space_id.in_([s.id for s in spaces]))
        .order_by(SpaceOpeningHours.day_of_week, SpaceOpeningHours.opens_at)
    )
    for slot in slots:
        refs.slots.setdefault(slot.space_id, []).append(slot)
    return refs


# ======================================================================
# Mise en forme
# ======================================================================

def share_url(slug: str) -> str:
    return f"{settings.PUBLIC_WEB_URL.rstrip('/')}/lieux/{slug}"


def _card_data(
    space: Space,
    refs: _Refs,
    now: datetime,
    local_moment: datetime,
    distance_m: float | None = None,
) -> dict:
    category = refs.categories[space.category_id]
    return {
        "id": space.id,
        "slug": space.slug,
        "name": space.name,
        "category": SpaceCategoryOut(
            id=category.id,
            name=category.name,
            slug=category.slug,
            icon=category.icon,
            color=category.color,
        ),
        "type_name": refs.type_names.get(space.space_type_id),
        "cover_url": space.cover_url,
        "city_name": refs.city_names.get(space.city_id, ""),
        "commune_name": refs.commune_names.get(space.commune_id),
        "rating_avg": round(float(space.rating_avg or 0), 1),
        "rating_count": space.rating_count,
        "price_level": space.price_level,
        "price_indicative": space.price_indicative,
        "is_open_now": opening.is_open_at(refs.slots.get(space.id, []), local_moment),
        "distance_m": int(distance_m) if distance_m is not None else None,
        "is_featured": bool(space.featured_until and space.featured_until > now),
    }


async def _detail_data(db: AsyncSession, space: Space, refs: _Refs) -> dict:
    gallery = await db.scalars(
        select(SpaceMedia)
        .where(SpaceMedia.space_id == space.id)
        .order_by(SpaceMedia.sort_order, SpaceMedia.created_at)
    )
    services = await db.scalars(
        select(Service)
        .join(SpaceService, SpaceService.service_id == Service.id)
        .where(SpaceService.space_id == space.id, Service.is_active.is_(True))
        .order_by(Service.sort_order, Service.name)
    )
    slots = refs.slots.get(space.id, [])

    data = _card_data(space, refs, utcnow(), opening.local_now())
    data.update(
        {
            "description": space.description,
            "logo_url": space.logo_url,
            "gallery": [
                SpaceMediaOut(id=m.id, url=m.url, caption=m.caption, sort_order=m.sort_order)
                for m in gallery
            ],
            "address": space.address,
            "neighborhood_name": refs.neighborhood_names.get(space.neighborhood_id),
            "coordinates": geo_service.geom_to_coordinates(space.location),
            "phone": space.phone,
            "whatsapp": space.whatsapp,
            "website": space.website,
            "opening_hours": [
                OpeningSlot(day_of_week=s.day_of_week, opens_at=s.opens_at, closes_at=s.closes_at)
                for s in slots
            ],
            "opening_summary": opening.summarize(slots),
            "services": [ServiceOut.model_validate(s) for s in services],
            "share_url": share_url(space.slug),
            "video_url": space.video_url,
            "video_duration_seconds": space.video_duration_seconds,
        }
    )
    return data


async def _business_out(
    db: AsyncSession, space: Space, role: SpaceManagerRole | None = None
) -> SpaceBusinessOut:
    refs = await _load_refs(db, [space])
    data = await _detail_data(db, space, refs)
    data.update(
        {
            # Identifiants des listes du formulaire de modification (dashboard)
            "space_type_id": space.space_type_id,
            "city_id": space.city_id,
            "commune_id": space.commune_id,
            "neighborhood_id": space.neighborhood_id,
            "status": space.status,
            "rejection_reason": space.rejection_reason,
            "view_count": space.view_count,
            "my_role": role,
            "submitted_at": space.submitted_at,
            "published_at": space.published_at,
            "featured_until": space.featured_until,
            "created_at": space.created_at,
            "updated_at": space.updated_at,
        }
    )
    return SpaceBusinessOut(**data)


async def _favorite_ids(
    db: AsyncSession, viewer: User | None, space_ids: list[uuid.UUID]
) -> set[uuid.UUID]:
    """Lieux de la page que l'utilisateur connecté a en favoris (une seule requête)."""
    if viewer is None or not space_ids:
        return set()
    rows = await db.scalars(
        select(FavoriteSpace.space_id).where(
            FavoriteSpace.user_id == viewer.id,
            FavoriteSpace.space_id.in_(space_ids),
        )
    )
    return set(rows)


# ======================================================================
# Public
# ======================================================================

async def search_spaces(
    db: AsyncSession,
    params: SpaceSearchParams,
    pagination: PaginationParams,
    viewer: User | None = None,
) -> Page[SpaceCardOut]:
    now, local_moment = utcnow(), opening.local_now()
    query = search.build_public_query(params, now=now, local_moment=local_moment)
    rows, total = await paginate(db, query, pagination, scalars=False)

    spaces = [row[0] for row in rows]
    refs = await _load_refs(db, spaces)
    favorites = await _favorite_ids(db, viewer, [s.id for s in spaces])

    items = [
        SpaceCardOut(
            **_card_data(space, refs, now, local_moment, distance),
            is_favorite=space.id in favorites,
        )
        for space, distance in rows
    ]
    return Page.build(items, total, pagination)


async def get_public_space(
    db: AsyncSession, slug: str, viewer: User | None = None
) -> SpaceDetailOut:
    space = await db.scalar(
        select(Space).where(Space.slug == slug, Space.status == SpaceStatus.PUBLISHED)
    )
    if space is None:
        raise NotFoundError("Lieu introuvable")

    # Compteur simple pour le tri « Plus vus » (affiné plus tard par le module stats)
    await db.execute(
        update(Space).where(Space.id == space.id).values(view_count=Space.view_count + 1)
    )
    await db.commit()

    refs = await _load_refs(db, [space])
    data = await _detail_data(db, space, refs)
    data["is_favorite"] = space.id in await _favorite_ids(db, viewer, [space.id])
    return SpaceDetailOut(**data)


async def get_space_cards(db: AsyncSession, space_ids: list[uuid.UUID]) -> list[SpaceCardOut]:
    """Cartes des espaces publiés, dans l'ordre demandé (utilisé par favorites, feed)."""
    if not space_ids:
        return []
    spaces = list(
        await db.scalars(
            select(Space).where(Space.id.in_(space_ids), Space.status == SpaceStatus.PUBLISHED)
        )
    )
    refs = await _load_refs(db, spaces)
    now, local_moment = utcnow(), opening.local_now()
    by_id = {s.id: SpaceCardOut(**_card_data(s, refs, now, local_moment)) for s in spaces}
    return [by_id[i] for i in space_ids if i in by_id]


async def get_published_space(db: AsyncSession, space_id: uuid.UUID) -> Space:
    """Utilisé par reviews, events, favorites pour vérifier qu'un espace est consultable."""
    space = await db.get(Space, space_id)
    if space is None or space.status != SpaceStatus.PUBLISHED:
        raise NotFoundError("Lieu introuvable")
    return space


# ======================================================================
# Outils d'écriture
# ======================================================================

async def _unique_slug(db: AsyncSession, base: str, exclude_id: uuid.UUID | None = None) -> str:
    slug, suffix = base, 2
    while True:
        query = select(Space.id).where(Space.slug == slug)
        if exclude_id:
            query = query.where(Space.id != exclude_id)
        if not await db.scalar(query):
            return slug
        slug = f"{base}-{suffix}"
        suffix += 1


async def _validate_category(
    db: AsyncSession, category_id: uuid.UUID, space_type_id: uuid.UUID | None
) -> None:
    if await catalog_service.get_active_category(db, category_id) is None:
        raise BadRequestError("Catégorie inconnue", code="invalid_category")
    if space_type_id:
        space_type = await catalog_service.get_active_space_type(db, space_type_id)
        if space_type is None or space_type.category_id != category_id:
            raise BadRequestError(
                "Ce type ne correspond pas à la catégorie choisie", code="invalid_space_type"
            )


async def _replace_services(db: AsyncSession, space_id: uuid.UUID, service_ids: list[uuid.UUID]) -> None:
    valid_ids = await catalog_service.filter_active_service_ids(db, service_ids)
    await db.execute(delete(SpaceService).where(SpaceService.space_id == space_id))
    db.add_all(SpaceService(space_id=space_id, service_id=sid) for sid in valid_ids)


async def _replace_hours(db: AsyncSession, space_id: uuid.UUID, slots: list[OpeningSlot]) -> None:
    await db.execute(delete(SpaceOpeningHours).where(SpaceOpeningHours.space_id == space_id))
    db.add_all(
        SpaceOpeningHours(
            space_id=space_id,
            day_of_week=s.day_of_week,
            opens_at=s.opens_at,
            closes_at=s.closes_at,
        )
        for s in opening.normalize_slots(slots)
    )


# Statuts dans lesquels la fiche doit rester complète (déjà validée ou en cours de validation)
_MUST_STAY_COMPLETE = (SpaceStatus.PUBLISHED, SpaceStatus.PENDING_REVIEW)


def _missing_fields(
    space: Space,
    changes: dict | None = None,
    *,
    coordinates_sent: bool = False,
    coordinates: object = None,
) -> list[str]:
    """
    Champs exigés pour publier qui manquent — sur la fiche telle qu'elle est,
    ou telle qu'elle serait après `changes` (vérification AVANT toute écriture).
    """
    changes = changes or {}

    def value(key: str):  # noqa: ANN202
        return changes[key] if key in changes else getattr(space, key)

    has_location = coordinates is not None if coordinates_sent else space.location is not None
    missing = []
    if not has_location:
        missing.append("coordonnées GPS")
    if not value("cover_url"):
        missing.append("image de couverture")
    if not value("description"):
        missing.append("description")
    if not value("phone") and not value("whatsapp"):
        missing.append("téléphone ou WhatsApp")
    return missing


def _raise_incomplete(missing: list[str], message: str) -> None:
    raise BusinessRuleError(
        message + " : " + ", ".join(missing),
        code="space_incomplete",
        details={"missing": missing},
    )


def _ensure_publishable(space: Space) -> None:
    missing = _missing_fields(space)
    if missing:
        _raise_incomplete(missing, "Informations manquantes pour publier")


async def _create(db: AsyncSession, data: SpaceCreate, created_by: uuid.UUID | None) -> Space:
    await _validate_category(db, data.category_id, data.space_type_id)
    await geo_service.validate_location(
        db,
        city_id=data.city_id,
        commune_id=data.commune_id,
        neighborhood_id=data.neighborhood_id,
    )

    # Slug SEO : nom + commune (ou ville), ex. « le-jardin-des-saveurs-cocody »
    place_name = None
    if data.commune_id:
        place_name = await db.scalar(select(Commune.name).where(Commune.id == data.commune_id))
    if not place_name:
        place_name = await geo_service.get_city_name(db, data.city_id)
    slug = await _unique_slug(db, slugify(f"{data.name} {place_name or ''}"))

    space = Space(
        id=uuid.uuid4(),
        slug=slug,
        name=data.name.strip(),
        category_id=data.category_id,
        space_type_id=data.space_type_id,
        description=data.description,
        logo_url=data.logo_url,
        cover_url=data.cover_url,
        video_url=data.video_url,
        video_duration_seconds=data.video_duration_seconds,
        address=data.address,
        city_id=data.city_id,
        commune_id=data.commune_id,
        neighborhood_id=data.neighborhood_id,
        location=geo_service.coordinates_to_geom(data.coordinates),
        phone=data.phone,
        whatsapp=data.whatsapp,
        website=data.website,
        price_level=data.price_level,
        price_indicative=data.price_indicative,
        status=SpaceStatus.DRAFT,
        created_by=created_by,
    )
    db.add(space)
    await db.flush()

    await _replace_services(db, space.id, data.service_ids)
    await _replace_hours(db, space.id, data.opening_hours)
    return space


async def _apply_update(db: AsyncSession, space: Space, data: SpaceUpdate) -> None:
    if space.status == SpaceStatus.ARCHIVED:
        raise BusinessRuleError("Ce lieu est archivé", code="space_archived")

    changes = data.model_dump(exclude_unset=True)
    service_ids = changes.pop("service_ids", None)
    hours = changes.pop("opening_hours", None)
    coordinates_sent = "coordinates" in changes
    coordinates = changes.pop("coordinates", None)

    # Champs obligatoires : une valeur None est ignorée
    for required in ("name", "category_id", "city_id"):
        if required in changes and changes[required] is None:
            changes.pop(required)

    # Catégorie / type
    if "category_id" in changes or "space_type_id" in changes:
        category_id = changes.get("category_id", space.category_id)
        type_id = changes.get("space_type_id", space.space_type_id)
        if "category_id" in changes and "space_type_id" not in changes and type_id:
            current_type = await catalog_service.get_active_space_type(db, type_id)
            if current_type is None or current_type.category_id != category_id:
                type_id = None
                changes["space_type_id"] = None
        await _validate_category(db, category_id, type_id)

    # Localisation administrative
    if {"city_id", "commune_id", "neighborhood_id"} & changes.keys():
        await geo_service.validate_location(
            db,
            city_id=changes.get("city_id", space.city_id),
            commune_id=changes.get("commune_id", space.commune_id),
            neighborhood_id=changes.get("neighborhood_id", space.neighborhood_id),
        )

    # Une fiche publiée ou en attente de validation ne peut pas perdre un champ exigé.
    # Vérifié avant toute écriture : en cas de refus, l'objet en session reste intact.
    if space.status in _MUST_STAY_COMPLETE:
        missing = _missing_fields(
            space, changes, coordinates_sent=coordinates_sent, coordinates=coordinates
        )
        if missing:
            _raise_incomplete(missing, "Une fiche publiée ou en attente doit rester complète")

    # Le slug ne change pas au renommage : les liens déjà partagés restent valides
    if "name" in changes:
        changes["name"] = changes["name"].strip()

    for key, value in changes.items():
        setattr(space, key, value)
    if coordinates_sent:
        space.location = geo_service.coordinates_to_geom(coordinates)
    if service_ids is not None:
        await _replace_services(db, space.id, service_ids)
    if hours is not None:
        await _replace_hours(db, space.id, [OpeningSlot(**h) for h in hours])

    space.updated_at = utcnow()


async def _get_space(db: AsyncSession, space_id: uuid.UUID) -> Space:
    space = await db.get(Space, space_id)
    if space is None:
        raise NotFoundError("Lieu introuvable")
    return space


# ======================================================================
# Business (gestionnaire d'espace)
# ======================================================================

async def create_space(db: AsyncSession, user: User, data: SpaceCreate) -> SpaceBusinessOut:
    space = await _create(db, data, created_by=user.id)
    db.add(SpaceManager(space_id=space.id, user_id=user.id, role=SpaceManagerRole.OWNER))
    await db.commit()
    return await _business_out(db, space, SpaceManagerRole.OWNER)


async def list_my_spaces(
    db: AsyncSession, user: User, pagination: PaginationParams
) -> Page[SpaceBusinessOut]:
    query = (
        select(Space, SpaceManager.role)
        .join(SpaceManager, SpaceManager.space_id == Space.id)
        .where(SpaceManager.user_id == user.id, Space.status != SpaceStatus.ARCHIVED)
        .order_by(Space.updated_at.desc(), Space.id)
    )
    rows, total = await paginate(db, query, pagination, scalars=False)
    items = [await _business_out(db, space, role) for space, role in rows]
    return Page.build(items, total, pagination)


async def get_my_space(db: AsyncSession, user: User, space_id: uuid.UUID) -> SpaceBusinessOut:
    role = await ensure_space_access(db, user, space_id)
    return await _business_out(db, await _get_space(db, space_id), role)


async def update_my_space(
    db: AsyncSession, user: User, space_id: uuid.UUID, data: SpaceUpdate
) -> SpaceBusinessOut:
    role = await ensure_space_access(db, user, space_id)
    space = await _get_space(db, space_id)
    await _apply_update(db, space, data)
    await db.commit()
    return await _business_out(db, space, role)


async def submit_my_space(db: AsyncSession, user: User, space_id: uuid.UUID) -> SpaceBusinessOut:
    role = await ensure_space_access(db, user, space_id)
    space = await _get_space(db, space_id)

    if space.status not in (SpaceStatus.DRAFT, SpaceStatus.REJECTED):
        raise BusinessRuleError(
            "Seule une fiche en brouillon ou refusée peut être soumise", code="invalid_status"
        )
    _ensure_publishable(space)

    space.status = SpaceStatus.PENDING_REVIEW
    space.submitted_at = utcnow()
    space.rejection_reason = None
    await db.commit()
    return await _business_out(db, space, role)


# --- Galerie ---

async def _list_media(db: AsyncSession, space_id: uuid.UUID) -> list[SpaceMediaOut]:
    rows = await db.scalars(
        select(SpaceMedia)
        .where(SpaceMedia.space_id == space_id)
        .order_by(SpaceMedia.sort_order, SpaceMedia.created_at)
    )
    return [SpaceMediaOut(id=m.id, url=m.url, caption=m.caption, sort_order=m.sort_order) for m in rows]


async def add_media(
    db: AsyncSession, user: User, space_id: uuid.UUID, data: SpaceMediaIn
) -> list[SpaceMediaOut]:
    await ensure_space_access(db, user, space_id)
    count = await db.scalar(
        select(func.count()).select_from(SpaceMedia).where(SpaceMedia.space_id == space_id)
    )
    if count >= MAX_MEDIA_PER_SPACE:
        raise BusinessRuleError(
            f"La galerie est limitée à {MAX_MEDIA_PER_SPACE} photos", code="gallery_full"
        )
    db.add(SpaceMedia(space_id=space_id, url=data.url, caption=data.caption, sort_order=count))
    await db.commit()
    return await _list_media(db, space_id)


async def delete_media(
    db: AsyncSession, user: User, space_id: uuid.UUID, media_id: uuid.UUID
) -> list[SpaceMediaOut]:
    await ensure_space_access(db, user, space_id)
    result = await db.execute(
        delete(SpaceMedia).where(SpaceMedia.id == media_id, SpaceMedia.space_id == space_id)
    )
    if result.rowcount == 0:
        raise NotFoundError("Photo introuvable")
    await db.commit()
    return await _list_media(db, space_id)


async def reorder_media(
    db: AsyncSession, user: User, space_id: uuid.UUID, media_ids: list[uuid.UUID]
) -> list[SpaceMediaOut]:
    await ensure_space_access(db, user, space_id)
    media = {
        m.id: m
        for m in await db.scalars(select(SpaceMedia).where(SpaceMedia.space_id == space_id))
    }
    # Chaque photo exactement une fois (un doublon donnerait deux photos au même rang)
    if len(media_ids) != len(media) or set(media_ids) != set(media.keys()):
        raise BadRequestError(
            "La liste doit contenir chaque photo de la galerie une seule fois",
            code="invalid_media_order",
        )
    for position, media_id in enumerate(media_ids):
        media[media_id].sort_order = position
    await db.commit()
    return await _list_media(db, space_id)


# ======================================================================
# Administration
# ======================================================================

async def admin_list_spaces(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: SpaceStatus | None = None,
    q: str | None = None,
    category_id: uuid.UUID | None = None,
    city_id: uuid.UUID | None = None,
) -> Page[SpaceBusinessOut]:
    query = search.build_admin_query(status=status, q=q, category_id=category_id, city_id=city_id)
    spaces, total = await paginate(db, query, pagination)
    items = [await _business_out(db, space) for space in spaces]
    return Page.build(items, total, pagination)


async def admin_get_space(db: AsyncSession, space_id: uuid.UUID) -> SpaceBusinessOut:
    return await _business_out(db, await _get_space(db, space_id))


async def admin_create_space(db: AsyncSession, admin: User, data: SpaceCreate) -> SpaceBusinessOut:
    """Peuplement initial par l'équipe PLAN SHAP (établissements sans compte)."""
    space = await _create(db, data, created_by=admin.id)
    await db.commit()
    return await _business_out(db, space)


async def admin_update_space(
    db: AsyncSession, space_id: uuid.UUID, data: SpaceUpdate
) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    await _apply_update(db, space, data)
    await db.commit()
    return await _business_out(db, space)


async def admin_publish(db: AsyncSession, space_id: uuid.UUID) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    if space.status in (SpaceStatus.PUBLISHED, SpaceStatus.ARCHIVED):
        raise BusinessRuleError("Ce lieu ne peut pas être publié", code="invalid_status")
    _ensure_publishable(space)

    first_publication = space.published_at is None
    space.status = SpaceStatus.PUBLISHED
    space.rejection_reason = None
    space.published_at = space.published_at or utcnow()

    # « Nouveau lieu » seulement à la première publication (pas après une suspension)
    if first_publication:
        await notifications_service.notify_space_published(db, space)
    await db.commit()
    return await _business_out(db, space)


async def admin_reject(db: AsyncSession, space_id: uuid.UUID, reason: str) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    if space.status != SpaceStatus.PENDING_REVIEW:
        raise BusinessRuleError("Seule une fiche en attente peut être refusée", code="invalid_status")
    space.status = SpaceStatus.REJECTED
    space.rejection_reason = reason
    await notifications_service.notify_space_rejected(db, space)
    await db.commit()
    return await _business_out(db, space)


async def admin_suspend(db: AsyncSession, space_id: uuid.UUID) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    if space.status != SpaceStatus.PUBLISHED:
        raise BusinessRuleError("Seul un lieu publié peut être suspendu", code="invalid_status")
    space.status = SpaceStatus.SUSPENDED
    await db.commit()
    return await _business_out(db, space)


async def admin_archive(db: AsyncSession, space_id: uuid.UUID) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    space.status = SpaceStatus.ARCHIVED
    space.featured_until = None
    await db.commit()
    return await _business_out(db, space)


async def admin_set_featured(
    db: AsyncSession, space_id: uuid.UUID, featured_until: datetime | None
) -> SpaceBusinessOut:
    space = await _get_space(db, space_id)
    if featured_until is not None and space.status != SpaceStatus.PUBLISHED:
        raise BusinessRuleError("Seul un lieu publié peut être mis en avant", code="invalid_status")
    space.featured_until = featured_until
    await db.commit()
    return await _business_out(db, space)


async def admin_list_managers(db: AsyncSession, space_id: uuid.UUID) -> list[SpaceManagerOut]:
    await _get_space(db, space_id)
    rows = await db.execute(
        select(SpaceManager, User)
        .join(User, User.id == SpaceManager.user_id)
        .where(SpaceManager.space_id == space_id)
        .order_by(
            case((SpaceManager.role == SpaceManagerRole.OWNER, 0), else_=1),
            SpaceManager.created_at,
            User.full_name,
        )
    )
    return [
        SpaceManagerOut(
            user_id=user.id,
            full_name=user.full_name,
            phone=user.phone,
            email=user.email,
            user_status=user.status,
            role=manager.role,
            created_at=manager.created_at,
        )
        for manager, user in rows
    ]


async def _owner_count(db: AsyncSession, space_id: uuid.UUID) -> int:
    return await db.scalar(
        select(func.count()).select_from(SpaceManager).where(
            SpaceManager.space_id == space_id, SpaceManager.role == SpaceManagerRole.OWNER
        )
    ) or 0


def _last_owner_error() -> BusinessRuleError:
    return BusinessRuleError(
        "Ce lieu doit garder au moins un propriétaire : ajoutez d'abord le nouveau propriétaire",
        code="last_owner",
    )


async def admin_add_manager(db: AsyncSession, space_id: uuid.UUID, data: SpaceManagerAdd) -> None:
    await _get_space(db, space_id)
    user = await db.get(User, data.user_id)
    if user is None:
        raise NotFoundError("Utilisateur introuvable")
    if not user.has_role(UserRole.SPACE_MANAGER):
        raise BusinessRuleError(
            "Cet utilisateur n'a pas de compte Établissement", code="not_space_manager"
        )

    existing = await db.scalar(
        select(SpaceManager).where(
            SpaceManager.space_id == space_id, SpaceManager.user_id == data.user_id
        )
    )
    if existing:
        # Le dernier propriétaire ne repasse pas éditeur (vérifié avant d'écrire)
        if (
            existing.role == SpaceManagerRole.OWNER
            and data.role != SpaceManagerRole.OWNER
            and await _owner_count(db, space_id) <= 1
        ):
            raise _last_owner_error()
        existing.role = data.role
    else:
        db.add(SpaceManager(space_id=space_id, user_id=data.user_id, role=data.role))
    await db.commit()


async def admin_remove_manager(db: AsyncSession, space_id: uuid.UUID, user_id: uuid.UUID) -> None:
    manager = await db.scalar(
        select(SpaceManager).where(SpaceManager.space_id == space_id, SpaceManager.user_id == user_id)
    )
    if manager is None:
        raise NotFoundError("Gestionnaire introuvable")
    # Toujours au moins un propriétaire (même règle que les organisateurs)
    if manager.role == SpaceManagerRole.OWNER and await _owner_count(db, space_id) <= 1:
        raise _last_owner_error()
    await db.execute(delete(SpaceManager).where(SpaceManager.id == manager.id))
    await db.commit()


# ======================================================================
# Note (appelée par le module reviews)
# ======================================================================

async def refresh_rating(db: AsyncSession, space_id: uuid.UUID) -> None:
    """
    Recalcule rating_avg et rating_count à partir des avis publiés.
    Ne commit pas : l'appelant (reviews) valide la transaction complète.
    """
    average, count = (
        await db.execute(
            select(func.coalesce(func.avg(Review.rating), 0), func.count(Review.id)).where(
                Review.space_id == space_id,
                Review.status == ReviewStatus.PUBLISHED,
            )
        )
    ).one()

    await db.execute(
        update(Space)
        .where(Space.id == space_id)
        .values(rating_avg=round(float(average), 1), rating_count=count)
    )