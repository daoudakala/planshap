"""
Logique du module events.

- Public   : recherche filtrée, fiche par slug, cartes par identifiants
- Business : création, modification, soumission, annulation, clôture
             (propriétaires et gestionnaires de l'organisateur)
- Admin    : file de validation, publication, refus, suspension, clôture,
             annulation, mise en avant
- Pour les autres modules : get_event(), get_published_event(), set_pricing()

Validation PLAN SHAP obligatoire avant publication (l'événement vend des billets).
"""

import uuid
from dataclasses import dataclass, field
from datetime import datetime

from sqlalchemy import delete, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import EventStatus, OrganizerStatus, VerificationLevel
from app.core.exceptions import BadRequestError, BusinessRuleError, NotFoundError
from app.core.filters import local_now, local_tz
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import (
    ORGANIZER_MANAGERS,
    ORGANIZER_OWNER_ONLY,
    ensure_organizer_access,
)
from app.core.utils import slugify, utcnow
from app.modules.catalog import service as catalog_service
from app.modules.catalog.models import EventCategory
from app.modules.events import search
from app.modules.events.models import Event, EventCategoryLink
from app.modules.events.schemas import (
    EventBusinessOut,
    EventCardOut,
    EventCategoryOut,
    EventCreate,
    EventDetailOut,
    EventOrganizerOut,
    EventSearchParams,
    EventUpdate,
    EventVenueOut,
)
from app.modules.favorites.models import FavoriteEvent
from app.modules.geo import service as geo_service
from app.modules.geo.models import City, Commune, Neighborhood
from app.modules.geo.schemas import Coordinates
from app.modules.notifications import service as notifications_service
from app.modules.organizers import service as organizers_service
from app.modules.organizers.models import Organizer, OrganizerMember
from app.modules.spaces import service as spaces_service
from app.modules.spaces.models import Space
from app.modules.users.models import User

PUBLIC_STATUSES = (EventStatus.PUBLISHED, EventStatus.CLOSED)
# Statuts où l'événement doit garder les informations exigées à la soumission
_MUST_STAY_COMPLETE = (EventStatus.PUBLISHED, EventStatus.PENDING_REVIEW)
VENUE_FIELDS = ("space_id", "venue_name", "address", "city_id", "commune_id", "neighborhood_id", "coordinates")


# ======================================================================
# Chargement en lot
# ======================================================================

@dataclass
class _Refs:
    organizers: dict[uuid.UUID, Organizer] = field(default_factory=dict)
    space_slugs: dict[uuid.UUID, str] = field(default_factory=dict)
    city_names: dict[uuid.UUID, str] = field(default_factory=dict)
    commune_names: dict[uuid.UUID, str] = field(default_factory=dict)
    neighborhood_names: dict[uuid.UUID, str] = field(default_factory=dict)
    categories: dict[uuid.UUID, list[EventCategoryOut]] = field(default_factory=dict)


async def _names(db: AsyncSession, model, ids) -> dict[uuid.UUID, str]:  # noqa: ANN001
    wanted = {i for i in ids if i}
    if not wanted:
        return {}
    rows = await db.execute(select(model.id, model.name).where(model.id.in_(wanted)))
    return {row.id: row.name for row in rows}


async def _load_refs(db: AsyncSession, events: list[Event]) -> _Refs:
    refs = _Refs()
    if not events:
        return refs

    organizers = await db.scalars(
        select(Organizer).where(Organizer.id.in_({e.organizer_id for e in events}))
    )
    refs.organizers = {o.id: o for o in organizers}

    space_ids = {e.space_id for e in events if e.space_id}
    if space_ids:
        rows = await db.execute(select(Space.id, Space.slug).where(Space.id.in_(space_ids)))
        refs.space_slugs = {row.id: row.slug for row in rows}

    refs.city_names = await _names(db, City, (e.city_id for e in events))
    refs.commune_names = await _names(db, Commune, (e.commune_id for e in events))
    refs.neighborhood_names = await _names(db, Neighborhood, (e.neighborhood_id for e in events))

    rows = await db.execute(
        select(EventCategoryLink.event_id, EventCategory)
        .join(EventCategory, EventCategory.id == EventCategoryLink.event_category_id)
        .where(EventCategoryLink.event_id.in_([e.id for e in events]))
        .order_by(EventCategory.sort_order)
    )
    for event_id, category in rows:
        refs.categories.setdefault(event_id, []).append(
            EventCategoryOut(
                id=category.id,
                name=category.name,
                slug=category.slug,
                icon=category.icon,
                color=category.color,
            )
        )
    return refs


async def _favorite_ids(db: AsyncSession, viewer: User | None, ids: list[uuid.UUID]) -> set[uuid.UUID]:
    if viewer is None or not ids:
        return set()
    rows = await db.scalars(
        select(FavoriteEvent.event_id).where(
            FavoriteEvent.user_id == viewer.id, FavoriteEvent.event_id.in_(ids)
        )
    )
    return set(rows)


# ======================================================================
# Mise en forme
# ======================================================================

def share_url(slug: str) -> str:
    return f"{settings.PUBLIC_WEB_URL.rstrip('/')}/evenements/{slug}"


def _card_data(e: Event, refs: _Refs, now: datetime, distance_m: float | None = None) -> dict:
    org = refs.organizers[e.organizer_id]
    return {
        "id": e.id,
        "slug": e.slug,
        "title": e.title,
        "cover_url": e.cover_url,
        "starts_at": e.starts_at,
        "ends_at": e.ends_at,
        "is_free": e.is_free,
        "price_from": e.price_from,
        "categories": refs.categories.get(e.id, []),
        "venue": EventVenueOut(
            name=e.venue_name,
            space_id=e.space_id,
            space_slug=refs.space_slugs.get(e.space_id) if e.space_id else None,
            city_name=refs.city_names.get(e.city_id, ""),
            commune_name=refs.commune_names.get(e.commune_id),
        ),
        "organizer": EventOrganizerOut(
            id=org.id,
            slug=org.slug,
            name=org.name,
            logo_url=org.logo_url,
            is_verified=org.verification_level >= VerificationLevel.IDENTITY_VERIFIED,
        ),
        "distance_m": int(distance_m) if distance_m is not None else None,
        "is_featured": bool(e.featured_until and e.featured_until > now),
        "is_past": e.ends_at < now,
    }


def _detail_data(e: Event, refs: _Refs, now: datetime) -> dict:
    org = refs.organizers[e.organizer_id]
    data = _card_data(e, refs, now)
    data.update(
        {
            "description": e.description,
            "address": e.address,
            "neighborhood_name": refs.neighborhood_names.get(e.neighborhood_id),
            "coordinates": geo_service.geom_to_coordinates(e.location),
            "min_age": e.min_age,
            "contact_phone": org.phone,
            "contact_whatsapp": org.whatsapp,
            "share_url": share_url(e.slug),
            "video_url": e.video_url,
            "video_duration_seconds": e.video_duration_seconds,
        }
    )
    return data


async def _business_out(db: AsyncSession, e: Event) -> EventBusinessOut:
    refs = await _load_refs(db, [e])
    data = _detail_data(e, refs, utcnow())
    data.update(
        {
            "city_id": e.city_id,
            "commune_id": e.commune_id,
            "neighborhood_id": e.neighborhood_id,
            "status": e.status,
            "capacity": e.capacity,
            "rejection_reason": e.rejection_reason,
            "cancellation_reason": e.cancellation_reason,
            "cancelled_at": e.cancelled_at,
            "view_count": e.view_count,
            "submitted_at": e.submitted_at,
            "published_at": e.published_at,
            "featured_until": e.featured_until,
            "created_at": e.created_at,
            "updated_at": e.updated_at,
        }
    )
    return EventBusinessOut(**data)


# ======================================================================
# Public
# ======================================================================

async def search_events(
    db: AsyncSession,
    params: EventSearchParams,
    pagination: PaginationParams,
    viewer: User | None = None,
) -> Page[EventCardOut]:
    now = utcnow()
    query = search.build_public_query(params, now=now, local_moment=local_now())
    rows, total = await paginate(db, query, pagination, scalars=False)

    events = [row[0] for row in rows]
    refs = await _load_refs(db, events)
    favorites = await _favorite_ids(db, viewer, [e.id for e in events])

    items = [
        EventCardOut(**_card_data(e, refs, now, distance), is_favorite=e.id in favorites)
        for e, distance in rows
    ]
    return Page.build(items, total, pagination)


def _public_event_query(slug: str | None = None, event_id: uuid.UUID | None = None):  # noqa: ANN202
    query = (
        select(Event)
        .join(Organizer, Organizer.id == Event.organizer_id)
        .where(Event.status.in_(PUBLIC_STATUSES), Organizer.status == OrganizerStatus.ACTIVE)
    )
    if slug:
        query = query.where(Event.slug == slug)
    if event_id:
        query = query.where(Event.id == event_id)
    return query


async def get_public_event(db: AsyncSession, slug: str, viewer: User | None = None) -> EventDetailOut:
    """Un événement passé ou clôturé reste consultable (lien partagé), avec is_past = true."""
    event = await db.scalar(_public_event_query(slug=slug))
    if event is None:
        raise NotFoundError("Événement introuvable")

    await db.execute(
        update(Event).where(Event.id == event.id).values(view_count=Event.view_count + 1)
    )
    await db.commit()

    refs = await _load_refs(db, [event])
    data = _detail_data(event, refs, utcnow())
    data["is_favorite"] = event.id in await _favorite_ids(db, viewer, [event.id])
    return EventDetailOut(**data)


async def get_event_cards(
    db: AsyncSession, ids: list[uuid.UUID], viewer: User | None = None
) -> list[EventCardOut]:
    """Cartes des événements visibles, dans l'ordre demandé (favorites, feed)."""
    if not ids:
        return []
    events = list(await db.scalars(_public_event_query().where(Event.id.in_(ids))))
    refs = await _load_refs(db, events)
    favorites = await _favorite_ids(db, viewer, [e.id for e in events])
    now = utcnow()
    by_id = {
        e.id: EventCardOut(**_card_data(e, refs, now), is_favorite=e.id in favorites)
        for e in events
    }
    return [by_id[i] for i in ids if i in by_id]


# ======================================================================
# Pour les autres modules
# ======================================================================

async def get_event(db: AsyncSession, event_id: uuid.UUID) -> Event:
    event = await db.get(Event, event_id)
    if event is None:
        raise NotFoundError("Événement introuvable")
    return event


async def get_published_event(db: AsyncSession, event_id: uuid.UUID) -> Event:
    """Utilisé par favorites et ticketing : événement publié, organisateur actif."""
    event = await db.scalar(
        _public_event_query(event_id=event_id).where(Event.status == EventStatus.PUBLISHED)
    )
    if event is None:
        raise NotFoundError("Événement introuvable")
    return event


async def set_pricing(
    db: AsyncSession,
    event_id: uuid.UUID,
    *,
    price_from: int | None,
    is_free: bool | None,
) -> None:
    """
    Appelé par ticketing quand les catégories de billets changent. Ne commit pas.
    price_from : plus petit prix payant (« À partir de ») ; is_free : None = inchangé.
    """
    values: dict = {"price_from": price_from}
    if is_free is not None:
        values["is_free"] = is_free
    await db.execute(update(Event).where(Event.id == event_id).values(**values))


# ======================================================================
# Outils d'écriture
# ======================================================================

async def _unique_slug(db: AsyncSession, base: str) -> str:
    slug, suffix = base, 2
    while await db.scalar(select(Event.id).where(Event.slug == slug)):
        slug = f"{base}-{suffix}"
        suffix += 1
    return slug


async def _venue_from_space(db: AsyncSession, space_id: uuid.UUID) -> dict:
    space = await spaces_service.get_published_space(db, space_id)
    return {
        "space_id": space.id,
        "venue_name": space.name,
        "address": space.address,
        "city_id": space.city_id,
        "commune_id": space.commune_id,
        "neighborhood_id": space.neighborhood_id,
        "location": space.location,
    }


def _coordinates(value: Coordinates | dict | None) -> Coordinates | None:
    """model_dump() transforme les coordonnées en dict : on les reconvertit avant PostGIS."""
    if value is None or isinstance(value, Coordinates):
        return value
    return Coordinates(**value)


async def _venue_free(db: AsyncSession, values: dict) -> dict:
    if not values.get("venue_name") or not values.get("city_id"):
        raise BadRequestError(
            "Un lieu libre nécessite au minimum un nom et une ville", code="invalid_venue"
        )
    await geo_service.validate_location(
        db,
        city_id=values["city_id"],
        commune_id=values.get("commune_id"),
        neighborhood_id=values.get("neighborhood_id"),
    )
    return {
        "space_id": None,
        "venue_name": values["venue_name"].strip(),
        "address": values.get("address"),
        "city_id": values["city_id"],
        "commune_id": values.get("commune_id"),
        "neighborhood_id": values.get("neighborhood_id"),
        "location": geo_service.coordinates_to_geom(_coordinates(values.get("coordinates"))),
    }


async def _replace_categories(db: AsyncSession, event_id: uuid.UUID, ids: list[uuid.UUID]) -> None:
    valid_ids = await catalog_service.filter_active_event_category_ids(db, ids)
    await db.execute(delete(EventCategoryLink).where(EventCategoryLink.event_id == event_id))
    db.add_all(EventCategoryLink(event_id=event_id, event_category_id=cid) for cid in valid_ids)


async def _ensure_submittable(db: AsyncSession, e: Event) -> None:
    missing = []
    if not e.cover_url:
        missing.append("affiche")
    if not e.description:
        missing.append("description")
    if e.location is None:
        missing.append("coordonnées GPS du lieu")
    if e.starts_at <= utcnow():
        missing.append("date de début dans le futur")
    has_category = await db.scalar(
        select(EventCategoryLink.event_id).where(EventCategoryLink.event_id == e.id).limit(1)
    )
    if not has_category:
        missing.append("au moins une catégorie")
    if missing:
        raise BusinessRuleError(
            "Informations manquantes : " + ", ".join(missing),
            code="event_incomplete",
            details={"missing": missing},
        )


async def _get_managed(
    db: AsyncSession, user: User, event_id: uuid.UUID, allowed=ORGANIZER_MANAGERS  # noqa: ANN001
) -> Event:
    event = await get_event(db, event_id)
    await ensure_organizer_access(db, user, event.organizer_id, allowed=allowed)
    return event


def _cancel(e: Event, reason: str) -> None:
    if e.status in (EventStatus.CANCELLED, EventStatus.CLOSED):
        raise BusinessRuleError("Cet événement est déjà annulé ou clôturé", code="invalid_status")
    e.status = EventStatus.CANCELLED
    e.cancellation_reason = reason
    e.cancelled_at = utcnow()
    e.featured_until = None
    # Remboursements : /admin/finance/events/{id}/refund (module finance)


async def _apply_update(db: AsyncSession, e: Event, data: EventUpdate) -> None:
    if e.status in (EventStatus.CANCELLED, EventStatus.CLOSED):
        raise BusinessRuleError("Un événement annulé ou clôturé n'est plus modifiable", code="invalid_status")

    changes = data.model_dump(exclude_unset=True)
    category_ids = changes.pop("event_category_ids", None)
    venue_changes = {k: changes.pop(k) for k in VENUE_FIELDS if k in changes}

    for required in ("title", "starts_at", "ends_at", "is_free"):
        if required in changes and changes[required] is None:
            changes.pop(required)

    starts_at = changes.get("starts_at", e.starts_at)
    ends_at = changes.get("ends_at", e.ends_at)
    if ends_at <= starts_at:
        raise BusinessRuleError("La fin doit être postérieure au début", code="invalid_period")

    # Lieu : rattachement à un lieu PLAN SHAP, ou modification du lieu libre
    venue: dict | None = None
    if venue_changes:
        if venue_changes.get("space_id"):
            venue = await _venue_from_space(db, venue_changes["space_id"])
        else:
            current = {
                "venue_name": e.venue_name,
                "address": e.address,
                "city_id": e.city_id,
                "commune_id": e.commune_id,
                "neighborhood_id": e.neighborhood_id,
                "coordinates": geo_service.geom_to_coordinates(e.location),
            }
            current.update({k: v for k, v in venue_changes.items() if k != "space_id"})
            venue = await _venue_free(db, current)

    # Publié ou en attente : l'événement garde ce qui a été exigé pour le soumettre.
    # Vérifié avant toute écriture : en cas de refus, l'objet en session reste intact.
    if e.status in _MUST_STAY_COMPLETE:
        missing = []
        if not changes.get("cover_url", e.cover_url):
            missing.append("affiche")
        if not changes.get("description", e.description):
            missing.append("description")
        if (venue["location"] if venue is not None else e.location) is None:
            missing.append("coordonnées GPS du lieu")
        if category_ids is not None and not await catalog_service.filter_active_event_category_ids(db, category_ids):
            missing.append("au moins une catégorie")
        if missing:
            raise BusinessRuleError(
                "Un événement publié ou en attente doit rester complet : " + ", ".join(missing),
                code="event_incomplete",
                details={"missing": missing},
            )

    if venue is not None:
        for key, value in venue.items():
            setattr(e, key, value)

    if "title" in changes:
        changes["title"] = changes["title"].strip()
    for key, value in changes.items():
        setattr(e, key, value)
    if category_ids is not None:
        await _replace_categories(db, e.id, category_ids)
    e.updated_at = utcnow()


# ======================================================================
# Business (équipe organisatrice)
# ======================================================================

async def create_event(db: AsyncSession, user: User, data: EventCreate) -> EventBusinessOut:
    await ensure_organizer_access(db, user, data.organizer_id, allowed=ORGANIZER_MANAGERS)
    organizer = await organizers_service.get_organizer(db, data.organizer_id)
    organizers_service.ensure_active(organizer)

    venue = (
        await _venue_from_space(db, data.space_id)
        if data.space_id
        else await _venue_free(db, data.model_dump(include=set(VENUE_FIELDS)))
    )

    day = data.starts_at.astimezone(local_tz()).strftime("%d-%m-%Y")
    event = Event(
        id=uuid.uuid4(),
        slug=await _unique_slug(db, slugify(f"{data.title} {day}")),
        organizer_id=data.organizer_id,
        title=data.title.strip(),
        description=data.description,
        cover_url=data.cover_url,
        video_url=data.video_url,
        video_duration_seconds=data.video_duration_seconds,
        starts_at=data.starts_at,
        ends_at=data.ends_at,
        capacity=data.capacity,
        is_free=data.is_free,
        min_age=data.min_age,
        status=EventStatus.DRAFT,
        created_by=user.id,
        **venue,
    )
    db.add(event)
    await db.flush()
    await _replace_categories(db, event.id, data.event_category_ids)

    await db.commit()
    return await _business_out(db, event)


async def list_my_events(
    db: AsyncSession,
    user: User,
    pagination: PaginationParams,
    *,
    organizer_id: uuid.UUID | None = None,
    status: EventStatus | None = None,
) -> Page[EventBusinessOut]:
    query = (
        select(Event)
        .join(OrganizerMember, OrganizerMember.organizer_id == Event.organizer_id)
        .where(OrganizerMember.user_id == user.id, OrganizerMember.role.in_(ORGANIZER_MANAGERS))
    )
    if organizer_id:
        query = query.where(Event.organizer_id == organizer_id)
    if status:
        query = query.where(Event.status == status)
    query = query.order_by(Event.starts_at.desc(), Event.id)

    events, total = await paginate(db, query, pagination)
    items = [await _business_out(db, e) for e in events]
    return Page.build(items, total, pagination)


async def get_my_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> EventBusinessOut:
    return await _business_out(db, await _get_managed(db, user, event_id))


async def update_my_event(
    db: AsyncSession, user: User, event_id: uuid.UUID, data: EventUpdate
) -> EventBusinessOut:
    event = await _get_managed(db, user, event_id)
    await _apply_update(db, event, data)
    await db.commit()
    return await _business_out(db, event)


async def submit_my_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> EventBusinessOut:
    event = await _get_managed(db, user, event_id)
    if event.status not in (EventStatus.DRAFT, EventStatus.REJECTED):
        raise BusinessRuleError(
            "Seul un événement en brouillon ou refusé peut être soumis", code="invalid_status"
        )
    organizers_service.ensure_active(await organizers_service.get_organizer(db, event.organizer_id))
    await _ensure_submittable(db, event)

    event.status = EventStatus.PENDING_REVIEW
    event.submitted_at = utcnow()
    event.rejection_reason = None
    await db.commit()
    return await _business_out(db, event)


async def cancel_my_event(
    db: AsyncSession, user: User, event_id: uuid.UUID, reason: str
) -> EventBusinessOut:
    """Réservé au propriétaire : l'annulation entraîne des remboursements."""
    event = await _get_managed(db, user, event_id, allowed=ORGANIZER_OWNER_ONLY)
    _cancel(event, reason)
    await notifications_service.notify_event_cancelled(db, event)
    await db.commit()
    return await _business_out(db, event)


async def close_my_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> EventBusinessOut:
    """Clôture après la fin de l'événement (prépare le bilan financier)."""
    event = await _get_managed(db, user, event_id)
    if event.status != EventStatus.PUBLISHED:
        raise BusinessRuleError("Seul un événement publié peut être clôturé", code="invalid_status")
    if event.ends_at > utcnow():
        raise BusinessRuleError("L'événement n'est pas encore terminé", code="event_not_ended")
    event.status = EventStatus.CLOSED
    event.featured_until = None
    await db.commit()
    return await _business_out(db, event)


# ======================================================================
# Administration
# ======================================================================

async def admin_list_events(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: EventStatus | None = None,
    q: str | None = None,
    organizer_id: uuid.UUID | None = None,
) -> Page[EventBusinessOut]:
    query = search.build_admin_query(status=status, q=q, organizer_id=organizer_id)
    events, total = await paginate(db, query, pagination)
    items = [await _business_out(db, e) for e in events]
    return Page.build(items, total, pagination)


async def admin_get_event(db: AsyncSession, event_id: uuid.UUID) -> EventBusinessOut:
    return await _business_out(db, await get_event(db, event_id))


async def admin_publish(db: AsyncSession, event_id: uuid.UUID) -> EventBusinessOut:
    event = await get_event(db, event_id)
    if event.status not in (EventStatus.PENDING_REVIEW, EventStatus.SUSPENDED):
        raise BusinessRuleError(
            "Seul un événement en attente ou suspendu peut être publié", code="invalid_status"
        )
    organizers_service.ensure_active(await organizers_service.get_organizer(db, event.organizer_id))
    if event.status == EventStatus.PENDING_REVIEW:
        await _ensure_submittable(db, event)

    first_publication = event.published_at is None
    event.status = EventStatus.PUBLISHED
    event.rejection_reason = None
    event.published_at = event.published_at or utcnow()

    # « Nouvel événement » seulement à la première publication (pas après une suspension)
    if first_publication:
        await notifications_service.notify_event_published(db, event)
    await db.commit()
    return await _business_out(db, event)


async def admin_reject(db: AsyncSession, event_id: uuid.UUID, reason: str) -> EventBusinessOut:
    event = await get_event(db, event_id)
    if event.status != EventStatus.PENDING_REVIEW:
        raise BusinessRuleError("Seul un événement en attente peut être refusé", code="invalid_status")
    event.status = EventStatus.REJECTED
    event.rejection_reason = reason
    await notifications_service.notify_event_rejected(db, event)
    await db.commit()
    return await _business_out(db, event)


async def admin_suspend(db: AsyncSession, event_id: uuid.UUID) -> EventBusinessOut:
    """Retire l'événement des listes et stoppe les ventes, sans l'annuler."""
    event = await get_event(db, event_id)
    if event.status != EventStatus.PUBLISHED:
        raise BusinessRuleError("Seul un événement publié peut être suspendu", code="invalid_status")
    event.status = EventStatus.SUSPENDED
    await db.commit()
    return await _business_out(db, event)


async def admin_cancel(db: AsyncSession, event_id: uuid.UUID, reason: str) -> EventBusinessOut:
    event = await get_event(db, event_id)
    _cancel(event, reason)
    await notifications_service.notify_event_cancelled(db, event)
    await db.commit()
    return await _business_out(db, event)


async def admin_close(db: AsyncSession, event_id: uuid.UUID) -> EventBusinessOut:
    event = await get_event(db, event_id)
    if event.status not in (EventStatus.PUBLISHED, EventStatus.SUSPENDED):
        raise BusinessRuleError("Cet événement ne peut pas être clôturé", code="invalid_status")
    event.status = EventStatus.CLOSED
    event.featured_until = None
    await db.commit()
    return await _business_out(db, event)


async def admin_set_featured(
    db: AsyncSession, event_id: uuid.UUID, featured_until: datetime | None
) -> EventBusinessOut:
    event = await get_event(db, event_id)
    if featured_until is not None and event.status != EventStatus.PUBLISHED:
        raise BusinessRuleError("Seul un événement publié peut être mis à la une", code="invalid_status")
    event.featured_until = featured_until
    await db.commit()
    return await _business_out(db, event)