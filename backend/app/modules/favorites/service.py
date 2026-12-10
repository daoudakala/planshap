"""
Logique du module favorites.

- Ajout idempotent (INSERT … ON CONFLICT DO NOTHING) : un double appui
  sur le cœur ne provoque jamais d'erreur.
- Retrait idempotent : retirer un favori absent ne provoque pas d'erreur.
- Listes et compteurs : seuls les éléments encore visibles sont pris en compte.
"""

import uuid

from sqlalchemy import delete, func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import AnnouncementStatus, EventStatus, OrganizerStatus, SpaceStatus
from app.core.pagination import Page, PaginationParams, paginate
from app.modules.announcements import service as announcements_service
from app.modules.announcements.models import Announcement
from app.modules.announcements.schemas import AnnouncementCardOut
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.events.schemas import EventCardOut
from app.modules.favorites.models import (
    FavoriteAnnouncement,
    FavoriteCity,
    FavoriteEvent,
    FavoriteSpace,
)
from app.modules.favorites.schemas import FavoritesSummaryOut
from app.modules.geo import service as geo_service
from app.modules.geo.models import City
from app.modules.geo.schemas import CityOut
from app.modules.organizers.models import Organizer
from app.modules.spaces import service as spaces_service
from app.modules.spaces.models import Space
from app.modules.spaces.schemas import SpaceCardOut
from app.modules.users.models import User


# ======================================================================
# Lieux
# ======================================================================

async def add_space(db: AsyncSession, user: User, space_id: uuid.UUID) -> None:
    await spaces_service.get_published_space(db, space_id)
    await db.execute(
        insert(FavoriteSpace)
        .values(user_id=user.id, space_id=space_id)
        .on_conflict_do_nothing(index_elements=["user_id", "space_id"])
    )
    await db.commit()


async def remove_space(db: AsyncSession, user: User, space_id: uuid.UUID) -> None:
    await db.execute(
        delete(FavoriteSpace).where(
            FavoriteSpace.user_id == user.id, FavoriteSpace.space_id == space_id
        )
    )
    await db.commit()


def _visible_spaces_query(user: User):  # noqa: ANN202
    return (
        select(FavoriteSpace.space_id)
        .join(Space, Space.id == FavoriteSpace.space_id)
        .where(FavoriteSpace.user_id == user.id, Space.status == SpaceStatus.PUBLISHED)
    )


async def list_spaces(
    db: AsyncSession, user: User, pagination: PaginationParams
) -> Page[SpaceCardOut]:
    """Lieux favoris publiés, du plus récemment ajouté au plus ancien."""
    query = _visible_spaces_query(user).order_by(
        FavoriteSpace.created_at.desc(), FavoriteSpace.space_id
    )
    space_ids, total = await paginate(db, query, pagination)

    cards = await spaces_service.get_space_cards(db, space_ids)
    items = [card.model_copy(update={"is_favorite": True}) for card in cards]
    return Page.build(items, total, pagination)


# ======================================================================
# Annonces
# ======================================================================

async def add_announcement(db: AsyncSession, user: User, announcement_id: uuid.UUID) -> None:
    await announcements_service.get_published_announcement(db, announcement_id)
    await db.execute(
        insert(FavoriteAnnouncement)
        .values(user_id=user.id, announcement_id=announcement_id)
        .on_conflict_do_nothing(index_elements=["user_id", "announcement_id"])
    )
    await db.commit()


async def remove_announcement(db: AsyncSession, user: User, announcement_id: uuid.UUID) -> None:
    await db.execute(
        delete(FavoriteAnnouncement).where(
            FavoriteAnnouncement.user_id == user.id,
            FavoriteAnnouncement.announcement_id == announcement_id,
        )
    )
    await db.commit()


def _visible_announcements_query(user: User):  # noqa: ANN202
    return (
        select(FavoriteAnnouncement.announcement_id)
        .join(Announcement, Announcement.id == FavoriteAnnouncement.announcement_id)
        .join(Space, Space.id == Announcement.space_id)
        .where(
            FavoriteAnnouncement.user_id == user.id,
            Announcement.status == AnnouncementStatus.PUBLISHED,
            Space.status == SpaceStatus.PUBLISHED,
        )
    )


async def list_announcements(
    db: AsyncSession, user: User, pagination: PaginationParams
) -> Page[AnnouncementCardOut]:
    """À venir ou en cours d'abord (par date), puis les terminées (is_past = true)."""
    ended = func.coalesce(Announcement.ends_at, Announcement.starts_at) < func.now()
    query = _visible_announcements_query(user).order_by(
        ended.asc(),
        Announcement.starts_at.asc(),
        FavoriteAnnouncement.announcement_id,
    )
    announcement_ids, total = await paginate(db, query, pagination)

    cards = await announcements_service.get_announcement_cards(db, announcement_ids)
    items = [card.model_copy(update={"is_favorite": True}) for card in cards]
    return Page.build(items, total, pagination)


# ======================================================================
# Événements
# ======================================================================

async def add_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> None:
    await events_service.get_published_event(db, event_id)
    await db.execute(
        insert(FavoriteEvent)
        .values(user_id=user.id, event_id=event_id)
        .on_conflict_do_nothing(index_elements=["user_id", "event_id"])
    )
    await db.commit()


async def remove_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> None:
    await db.execute(
        delete(FavoriteEvent).where(FavoriteEvent.user_id == user.id, FavoriteEvent.event_id == event_id)
    )
    await db.commit()


def _visible_events_query(user: User):  # noqa: ANN202
    return (
        select(FavoriteEvent.event_id)
        .join(Event, Event.id == FavoriteEvent.event_id)
        .join(Organizer, Organizer.id == Event.organizer_id)
        .where(
            FavoriteEvent.user_id == user.id,
            Event.status.in_((EventStatus.PUBLISHED, EventStatus.CLOSED)),
            Organizer.status == OrganizerStatus.ACTIVE,
        )
    )


async def list_events(db: AsyncSession, user: User, pagination: PaginationParams) -> Page[EventCardOut]:
    """À venir ou en cours d'abord (par date), puis les passés (is_past = true)."""
    ended = Event.ends_at < func.now()
    query = _visible_events_query(user).order_by(
        ended.asc(), Event.starts_at.asc(), FavoriteEvent.event_id
    )
    event_ids, total = await paginate(db, query, pagination)

    cards = await events_service.get_event_cards(db, event_ids)
    items = [card.model_copy(update={"is_favorite": True}) for card in cards]
    return Page.build(items, total, pagination)


# ======================================================================
# Destinations
# ======================================================================

async def add_city(db: AsyncSession, user: User, city_id: uuid.UUID) -> None:
    # Vérifie que la ville existe et est active (erreur invalid_location sinon)
    await geo_service.validate_location(db, city_id=city_id, commune_id=None, neighborhood_id=None)
    await db.execute(
        insert(FavoriteCity)
        .values(user_id=user.id, city_id=city_id)
        .on_conflict_do_nothing(index_elements=["user_id", "city_id"])
    )
    await db.commit()


async def remove_city(db: AsyncSession, user: User, city_id: uuid.UUID) -> None:
    await db.execute(
        delete(FavoriteCity).where(
            FavoriteCity.user_id == user.id, FavoriteCity.city_id == city_id
        )
    )
    await db.commit()


def _visible_cities_query(user: User):  # noqa: ANN202
    return (
        select(FavoriteCity.city_id)
        .join(City, City.id == FavoriteCity.city_id)
        .where(FavoriteCity.user_id == user.id, City.is_active.is_(True))
    )


async def list_cities(
    db: AsyncSession, user: User, pagination: PaginationParams
) -> Page[CityOut]:
    query = _visible_cities_query(user).order_by(
        FavoriteCity.created_at.desc(), FavoriteCity.city_id
    )
    city_ids, total = await paginate(db, query, pagination)

    # Peu de villes au total : on réutilise la liste du service geo
    cities = {c.id: c for c in await geo_service.list_cities(db)}
    items = [cities[cid] for cid in city_ids if cid in cities]
    return Page.build(items, total, pagination)


# ======================================================================
# Compteurs
# ======================================================================

async def _count(db: AsyncSession, query) -> int:  # noqa: ANN001
    return await db.scalar(select(func.count()).select_from(query.subquery())) or 0


async def get_summary(db: AsyncSession, user: User) -> FavoritesSummaryOut:
    spaces_count = await _count(db, _visible_spaces_query(user))
    announcements_count = await _count(db, _visible_announcements_query(user))
    events_count = await _count(db, _visible_events_query(user))
    cities_count = await _count(db, _visible_cities_query(user))

    return FavoritesSummaryOut(
        spaces=spaces_count,
        cities=cities_count,
        events=events_count,
        announcements=announcements_count,
        total=spaces_count + announcements_count + events_count + cities_count,
    )