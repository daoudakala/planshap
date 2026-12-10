"""
Construction des requêtes de recherche d'annonces.

Requête publique : colonnes (Announcement, Space, distance_m).
Visibles : annonce publiée, lieu publié, date de fin non dépassée.
Tous les filtres s'appuient sur core/filters.py (comportement identique
aux lieux et, demain, aux événements).
"""

import uuid
from datetime import datetime

from sqlalchemy import Select, case, exists, func, null, or_, select

from app.core.enums import AnnouncementStatus, SpaceStatus
from app.core.filters import (
    PriceFilter,
    distance_from,
    period_overlaps,
    resolve_date_range,
    text_match,
    within_radius,
)
from app.modules.announcements.models import Announcement, AnnouncementCategoryLink
from app.modules.announcements.schemas import AnnouncementSearchParams, AnnouncementSort
from app.modules.catalog.models import EventCategory
from app.modules.spaces.models import Space


def _not_ended(now: datetime):  # noqa: ANN202
    return func.coalesce(Announcement.ends_at, Announcement.starts_at) >= now


def build_public_query(
    params: AnnouncementSearchParams,
    *,
    now: datetime,
    local_moment: datetime,
) -> Select:
    distance = None
    if params.has_position:
        distance = distance_from(Space.location, params.lat, params.lng)
        distance_column = func.round(distance).label("distance_m")
    else:
        distance_column = null().label("distance_m")

    query = (
        select(Announcement, Space, distance_column)
        .join(Space, Space.id == Announcement.space_id)
        .where(
            Announcement.status == AnnouncementStatus.PUBLISHED,
            Space.status == SpaceStatus.PUBLISHED,
            _not_ended(now),
        )
    )

    # --- Texte : titre de l'annonce OU nom du lieu ---
    similarity = None
    if params.q and params.q.strip():
        term = params.q.strip()
        title_condition, similarity = text_match(Announcement.title, term)
        space_condition, _ = text_match(Space.name, term)
        query = query.where(or_(title_condition, space_condition))

    # --- Type, catégories (chips : une catégorie suffit), lieu ---
    if params.types:
        query = query.where(Announcement.type.in_(params.types))

    if params.event_category_ids or params.event_category_slugs:
        link_query = select(AnnouncementCategoryLink.announcement_id).where(
            AnnouncementCategoryLink.announcement_id == Announcement.id
        )
        conditions = []
        if params.event_category_ids:
            conditions.append(AnnouncementCategoryLink.event_category_id.in_(params.event_category_ids))
        if params.event_category_slugs:
            conditions.append(
                AnnouncementCategoryLink.event_category_id.in_(
                    select(EventCategory.id).where(EventCategory.slug.in_(params.event_category_slugs))
                )
            )
        query = query.where(exists(link_query.where(or_(*conditions))))

    if params.space_id:
        query = query.where(Announcement.space_id == params.space_id)

    # --- Localisation (héritée du lieu) ---
    if params.neighborhood_id:
        query = query.where(Space.neighborhood_id == params.neighborhood_id)
    elif params.commune_id:
        query = query.where(Space.commune_id == params.commune_id)
    elif params.city_id:
        query = query.where(Space.city_id == params.city_id)

    if params.has_position:
        query = query.where(Space.location.is_not(None))
        if params.radius_km:
            query = query.where(within_radius(Space.location, params.lat, params.lng, params.radius_km))

    # --- Prix ---
    if params.price == PriceFilter.FREE:
        query = query.where(Announcement.is_free.is_(True))
    elif params.price == PriceFilter.PAID:
        query = query.where(Announcement.is_free.is_(False))
    if params.price_min is not None:
        query = query.where(Announcement.price_from >= params.price_min)
    if params.price_max is not None:
        query = query.where(Announcement.price_from <= params.price_max)

    # --- Date (préréglages en heure locale) ---
    period = resolve_date_range(
        params.date_preset,
        date_from=params.date_from,
        date_to=params.date_to,
        now=local_moment,
    )
    if period:
        query = query.where(period_overlaps(Announcement.starts_at, Announcement.ends_at, period))

    # --- À la une ---
    is_featured = case((Announcement.featured_until > now, 1), else_=0)
    if params.featured_only:
        query = query.where(Announcement.featured_until > now)

    # --- Tri (Announcement.id en dernier : pagination stable) ---
    if params.sort == AnnouncementSort.DISTANCE and distance is not None:
        order = [distance.asc(), Announcement.starts_at.asc()]
    elif params.sort == AnnouncementSort.DATE:
        order = [Announcement.starts_at.asc()]
    elif params.sort == AnnouncementSort.PRICE:
        price_order = case((Announcement.is_free.is_(True), 0), else_=Announcement.price_from)
        order = [price_order.asc().nulls_last(), Announcement.starts_at.asc()]
    elif params.sort == AnnouncementSort.POPULAR:
        order = [Announcement.view_count.desc(), Announcement.starts_at.asc()]
    elif similarity is not None:
        order = [similarity.desc(), is_featured.desc(), Announcement.starts_at.asc()]
    else:
        order = [is_featured.desc(), Announcement.starts_at.asc()]

    return query.order_by(*order, Announcement.id)


def build_admin_query(
    *,
    status: AnnouncementStatus | None = None,
    q: str | None = None,
    space_id: uuid.UUID | None = None,
) -> Select:
    query = select(Announcement)
    if status:
        query = query.where(Announcement.status == status)
    if q and q.strip():
        condition, _ = text_match(Announcement.title, q.strip())
        query = query.where(condition)
    if space_id:
        query = query.where(Announcement.space_id == space_id)
    return query.order_by(Announcement.updated_at.desc(), Announcement.id)