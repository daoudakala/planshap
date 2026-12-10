"""
Construction des requêtes de recherche d'événements.

Requête publique : colonnes (Event, distance_m).
Visibles : événement publié, organisateur actif, fin non dépassée.
Filtres identiques aux annonces (core/filters.py) ; localisation lue
directement sur l'événement (dénormalisée), sans jointure.
"""

import uuid
from datetime import datetime

from sqlalchemy import Select, case, exists, func, null, or_, select

from app.core.enums import EventStatus, OrganizerStatus
from app.core.filters import (
    PriceFilter,
    distance_from,
    period_overlaps,
    resolve_date_range,
    text_match,
    within_radius,
)
from app.modules.catalog.models import EventCategory
from app.modules.events.models import Event, EventCategoryLink
from app.modules.events.schemas import EventSearchParams, EventSort
from app.modules.organizers.models import Organizer


def build_public_query(
    params: EventSearchParams,
    *,
    now: datetime,
    local_moment: datetime,
) -> Select:
    distance = None
    if params.has_position:
        distance = distance_from(Event.location, params.lat, params.lng)
        distance_column = func.round(distance).label("distance_m")
    else:
        distance_column = null().label("distance_m")

    query = (
        select(Event, distance_column)
        .join(Organizer, Organizer.id == Event.organizer_id)
        .where(
            Event.status == EventStatus.PUBLISHED,
            Organizer.status == OrganizerStatus.ACTIVE,
            Event.ends_at >= now,
        )
    )

    # --- Texte : titre, lieu ou organisateur ---
    similarity = None
    if params.q and params.q.strip():
        term = params.q.strip()
        title_condition, similarity = text_match(Event.title, term)
        venue_condition, _ = text_match(Event.venue_name, term)
        organizer_condition, _ = text_match(Organizer.name, term)
        query = query.where(or_(title_condition, venue_condition, organizer_condition))

    # --- Catégories (chips : une suffit) ---
    if params.event_category_ids or params.event_category_slugs:
        conditions = []
        if params.event_category_ids:
            conditions.append(EventCategoryLink.event_category_id.in_(params.event_category_ids))
        if params.event_category_slugs:
            conditions.append(
                EventCategoryLink.event_category_id.in_(
                    select(EventCategory.id).where(EventCategory.slug.in_(params.event_category_slugs))
                )
            )
        query = query.where(
            exists(
                select(EventCategoryLink.event_id).where(
                    EventCategoryLink.event_id == Event.id, or_(*conditions)
                )
            )
        )

    if params.organizer_id:
        query = query.where(Event.organizer_id == params.organizer_id)
    if params.space_id:
        query = query.where(Event.space_id == params.space_id)

    # --- Localisation ---
    if params.neighborhood_id:
        query = query.where(Event.neighborhood_id == params.neighborhood_id)
    elif params.commune_id:
        query = query.where(Event.commune_id == params.commune_id)
    elif params.city_id:
        query = query.where(Event.city_id == params.city_id)

    if params.has_position:
        query = query.where(Event.location.is_not(None))
        if params.radius_km:
            query = query.where(within_radius(Event.location, params.lat, params.lng, params.radius_km))

    # --- Prix ---
    if params.price == PriceFilter.FREE:
        query = query.where(Event.is_free.is_(True))
    elif params.price == PriceFilter.PAID:
        query = query.where(Event.is_free.is_(False))
    if params.price_min is not None:
        query = query.where(Event.price_from >= params.price_min)
    if params.price_max is not None:
        query = query.where(Event.price_from <= params.price_max)

    # --- Date ---
    period = resolve_date_range(
        params.date_preset,
        date_from=params.date_from,
        date_to=params.date_to,
        now=local_moment,
    )
    if period:
        query = query.where(period_overlaps(Event.starts_at, Event.ends_at, period))

    # --- À la une ---
    is_featured = case((Event.featured_until > now, 1), else_=0)
    if params.featured_only:
        query = query.where(Event.featured_until > now)

    # --- Tri ---
    if params.sort == EventSort.DISTANCE and distance is not None:
        order = [distance.asc(), Event.starts_at.asc()]
    elif params.sort == EventSort.DATE:
        order = [Event.starts_at.asc()]
    elif params.sort == EventSort.PRICE:
        price_order = case((Event.is_free.is_(True), 0), else_=Event.price_from)
        order = [price_order.asc().nulls_last(), Event.starts_at.asc()]
    elif params.sort == EventSort.POPULAR:
        order = [Event.view_count.desc(), Event.starts_at.asc()]
    elif similarity is not None:
        order = [similarity.desc(), is_featured.desc(), Event.starts_at.asc()]
    else:
        order = [is_featured.desc(), Event.starts_at.asc()]

    return query.order_by(*order, Event.id)


def build_admin_query(
    *,
    status: EventStatus | None = None,
    q: str | None = None,
    organizer_id: uuid.UUID | None = None,
) -> Select:
    """Back-office : tous statuts. File de validation : status=pending_review, plus anciens d'abord."""
    query = select(Event)
    if status:
        query = query.where(Event.status == status)
    if q and q.strip():
        condition, _ = text_match(Event.title, q.strip())
        query = query.where(condition)
    if organizer_id:
        query = query.where(Event.organizer_id == organizer_id)

    if status == EventStatus.PENDING_REVIEW:
        return query.order_by(Event.submitted_at.asc(), Event.id)
    return query.order_by(Event.updated_at.desc(), Event.id)