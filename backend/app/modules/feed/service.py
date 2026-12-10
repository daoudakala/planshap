"""
Logique du module feed (aucune table propre).

- Accueil : catégories, « Près de vous », « Annonces à la une », destinations.
- Flux unifié de l'onglet Annonces : annonces + événements mélangés,
  mêmes filtres (core/filters.py via les services announcements et events).

Fusion paginée : chaque source renvoie ses offset+limit premiers résultats
triés de la même façon ; on fusionne puis on découpe la page.
Exact, et borné par FEED_MAX_WINDOW.
"""

import heapq
import math
from collections.abc import Callable

from pydantic import ValidationError
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import BadRequestError
from app.core.pagination import Page, PaginationParams
from app.modules.announcements import service as announcements_service
from app.modules.announcements.models import Announcement
from app.modules.announcements.schemas import (
    AnnouncementCardOut,
    AnnouncementSearchParams,
    AnnouncementSort,
)
from app.modules.catalog import service as catalog_service
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.events.schemas import EventCardOut, EventSearchParams, EventSort
from app.modules.feed.schemas import (
    FeedCardOut,
    FeedCategoryOut,
    FeedKind,
    FeedSearchParams,
    FeedSort,
    HomeOut,
)
from app.modules.geo import service as geo_service
from app.modules.spaces import service as spaces_service
from app.modules.spaces.schemas import SpaceSearchParams, SpaceSort
from app.modules.users.models import User

FEED_MAX_WINDOW = 300          # résultats accessibles par pagination dans le flux
HOME_NEARBY_LIMIT = 10
HOME_FEATURED_LIMIT = 10
HOME_NEARBY_RADIUS_KM = 10

_EVENT_SORT = {
    FeedSort.RELEVANCE: EventSort.RELEVANCE,
    FeedSort.DATE: EventSort.DATE,
    FeedSort.PRICE: EventSort.PRICE,
    FeedSort.DISTANCE: EventSort.DISTANCE,
    FeedSort.POPULAR: EventSort.POPULAR,
}
_ANNOUNCEMENT_SORT = {
    FeedSort.RELEVANCE: AnnouncementSort.RELEVANCE,
    FeedSort.DATE: AnnouncementSort.DATE,
    FeedSort.PRICE: AnnouncementSort.PRICE,
    FeedSort.DISTANCE: AnnouncementSort.DISTANCE,
    FeedSort.POPULAR: AnnouncementSort.POPULAR,
}


# ======================================================================
# Conversion vers la carte commune
# ======================================================================

def _categories(items) -> list[FeedCategoryOut]:  # noqa: ANN001
    return [
        FeedCategoryOut(id=c.id, name=c.name, slug=c.slug, icon=c.icon, color=c.color) for c in items
    ]


def _from_event(card: EventCardOut) -> FeedCardOut:
    return FeedCardOut(
        kind="event",
        id=card.id,
        slug=card.slug,
        title=card.title,
        image_url=card.cover_url,
        starts_at=card.starts_at,
        ends_at=card.ends_at,
        is_free=card.is_free,
        price_from=card.price_from,
        categories=_categories(card.categories),
        place_name=card.venue.name,
        place_slug=card.venue.space_slug,
        commune_name=card.venue.commune_name,
        city_name=card.venue.city_name,
        organizer_name=card.organizer.name,
        has_ticketing=True,
        distance_m=card.distance_m,
        is_featured=card.is_featured,
        is_past=card.is_past,
        is_favorite=card.is_favorite,
    )


def _from_announcement(card: AnnouncementCardOut) -> FeedCardOut:
    return FeedCardOut(
        kind="announcement",
        id=card.id,
        slug=card.slug,
        title=card.title,
        image_url=card.image_url,
        starts_at=card.starts_at,
        ends_at=card.ends_at,
        is_free=card.is_free,
        price_from=card.price_from,
        categories=_categories(card.categories),
        place_name=card.space.name,
        place_slug=card.space.slug,
        commune_name=card.space.commune_name,
        city_name=card.space.city_name,
        organizer_name=None,
        has_ticketing=False,
        distance_m=card.distance_m,
        is_featured=card.is_featured,
        is_past=card.is_past,
        is_favorite=card.is_favorite,
    )


# ======================================================================
# Clés de tri pour la fusion (même logique que les requêtes SQL)
# ======================================================================

def _sort_key(sort: FeedSort, views: dict) -> Callable[[FeedCardOut], tuple]:  # noqa: ANN001
    if sort == FeedSort.DATE:
        return lambda c: (c.starts_at, str(c.id))
    if sort == FeedSort.PRICE:
        return lambda c: (
            0 if c.is_free else (c.price_from if c.price_from is not None else math.inf),
            c.starts_at,
            str(c.id),
        )
    if sort == FeedSort.DISTANCE:
        return lambda c: (c.distance_m if c.distance_m is not None else math.inf, c.starts_at, str(c.id))
    if sort == FeedSort.POPULAR:
        return lambda c: (-views.get(c.id, 0), c.starts_at, str(c.id))
    return lambda c: (not c.is_featured, c.starts_at, str(c.id))


async def _view_counts(db: AsyncSession, cards: list[FeedCardOut]) -> dict:
    event_ids = [c.id for c in cards if c.kind == "event"]
    announcement_ids = [c.id for c in cards if c.kind == "announcement"]
    views: dict = {}
    if event_ids:
        views.update((await db.execute(select(Event.id, Event.view_count).where(Event.id.in_(event_ids)))).all())
    if announcement_ids:
        views.update(
            (await db.execute(
                select(Announcement.id, Announcement.view_count).where(Announcement.id.in_(announcement_ids))
            )).all()
        )
    return views


# ======================================================================
# Flux unifié
# ======================================================================

def _common_filters(params: FeedSearchParams) -> dict:
    return params.model_dump(
        include={
            "q", "event_category_ids", "event_category_slugs", "city_id", "commune_id",
            "neighborhood_id", "lat", "lng", "radius_km", "price", "price_min", "price_max",
            "date_preset", "date_from", "date_to", "featured_only",
        }
    )


async def search_feed(
    db: AsyncSession,
    params: FeedSearchParams,
    pagination: PaginationParams,
    viewer: User | None = None,
) -> Page[FeedCardOut]:
    window = pagination.offset + pagination.limit
    if window > FEED_MAX_WINDOW:
        raise BadRequestError(
            f"Le fil est limité aux {FEED_MAX_WINDOW} premiers résultats : affinez vos filtres",
            code="feed_window_exceeded",
        )
    head = PaginationParams(limit=window, offset=0)
    filters = _common_filters(params)

    try:
        event_params = EventSearchParams(**filters, sort=_EVENT_SORT[params.sort])
        announcement_params = AnnouncementSearchParams(**filters, sort=_ANNOUNCEMENT_SORT[params.sort])
    except ValidationError as exc:
        raise BadRequestError(
            "Paramètres de recherche invalides",
            code="invalid_search",
            details=[e["msg"] for e in exc.errors()],
        ) from exc

    sources: list[list[FeedCardOut]] = []
    total = 0
    if params.kind in (FeedKind.ALL, FeedKind.EVENTS):
        page = await events_service.search_events(db, event_params, head, viewer)
        sources.append([_from_event(c) for c in page.items])
        total += page.total
    if params.kind in (FeedKind.ALL, FeedKind.ANNOUNCEMENTS):
        page = await announcements_service.search_announcements(db, announcement_params, head, viewer)
        sources.append([_from_announcement(c) for c in page.items])
        total += page.total

    all_cards = [card for source in sources for card in source]
    views = await _view_counts(db, all_cards) if params.sort == FeedSort.POPULAR else {}
    merged = list(heapq.merge(*sources, key=_sort_key(params.sort, views)))

    items = merged[pagination.offset:window]
    return Page.build(items, min(total, FEED_MAX_WINDOW), pagination)


# ======================================================================
# Accueil
# ======================================================================

async def _nearby_spaces(
    db: AsyncSession,
    *,
    lat: float | None,
    lng: float | None,
    city_id,  # noqa: ANN001
    commune_id,  # noqa: ANN001
    viewer: User | None,
):  # noqa: ANN202
    limit = PaginationParams(limit=HOME_NEARBY_LIMIT, offset=0)

    if lat is not None and lng is not None:
        # 1. Autour de moi (rayon), 2. à défaut : les plus proches, sans limite de rayon
        nearby = await spaces_service.search_spaces(
            db,
            SpaceSearchParams(lat=lat, lng=lng, radius_km=HOME_NEARBY_RADIUS_KM, sort=SpaceSort.DISTANCE),
            limit,
            viewer,
        )
        if nearby.items:
            return nearby.items
        return (
            await spaces_service.search_spaces(
                db, SpaceSearchParams(lat=lat, lng=lng, sort=SpaceSort.DISTANCE), limit, viewer
            )
        ).items

    # Ville / commune choisie (« Choisir une ville / commune »), sinon les mieux notés
    params = SpaceSearchParams(
        city_id=city_id if not commune_id else None,
        commune_id=commune_id,
        sort=SpaceSort.RATING if (city_id or commune_id) else SpaceSort.RELEVANCE,
    )
    return (await spaces_service.search_spaces(db, params, limit, viewer)).items


async def get_home(
    db: AsyncSession,
    *,
    lat: float | None = None,
    lng: float | None = None,
    city_id=None,  # noqa: ANN001
    commune_id=None,  # noqa: ANN001
    viewer: User | None = None,
) -> HomeOut:
    featured = await search_feed(
        db,
        FeedSearchParams(
            lat=lat,
            lng=lng,
            city_id=city_id if not commune_id else None,
            commune_id=commune_id,
            sort=FeedSort.RELEVANCE,
        ),
        PaginationParams(limit=HOME_FEATURED_LIMIT, offset=0),
        viewer,
    )

    return HomeOut(
        categories=await catalog_service.list_categories(db, home_only=True),
        event_categories=await catalog_service.list_event_categories(db),
        nearby_spaces=await _nearby_spaces(
            db, lat=lat, lng=lng, city_id=city_id, commune_id=commune_id, viewer=viewer
        ),
        featured=featured.items,
        destinations=await geo_service.list_cities(db, featured_only=True),
    )