"""
Routes des favoris de l'utilisateur connecté : /api/v1/me/favorites/...
L'onglet « Annonces » du prototype regroupe /announcements et /events
(le flux mélangé sera servi par le module feed).
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.core.pagination import Page, Pagination
from app.modules.announcements.schemas import AnnouncementCardOut
from app.modules.events.schemas import EventCardOut
from app.modules.favorites import service
from app.modules.favorites.schemas import FavoritesSummaryOut
from app.modules.geo.schemas import CityOut
from app.modules.spaces.schemas import SpaceCardOut

router = APIRouter(prefix="/me/favorites", tags=["Favoris"])


@router.get("/summary", response_model=FavoritesSummaryOut)
async def get_summary(user: CurrentUser, db: DbSession) -> FavoritesSummaryOut:
    """Compteurs pour le profil et les onglets de l'écran Favoris."""
    return await service.get_summary(db, user)


# --- Lieux (onglet « Établissements ») ---

@router.get("/spaces", response_model=Page[SpaceCardOut])
async def list_spaces(user: CurrentUser, db: DbSession, pagination: Pagination) -> Page[SpaceCardOut]:
    return await service.list_spaces(db, user, pagination)


@router.put("/spaces/{space_id}", status_code=status.HTTP_204_NO_CONTENT)
async def add_space(space_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.add_space(db, user, space_id)


@router.delete("/spaces/{space_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_space(space_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.remove_space(db, user, space_id)


# --- Annonces ---

@router.get("/announcements", response_model=Page[AnnouncementCardOut])
async def list_announcements(
    user: CurrentUser, db: DbSession, pagination: Pagination
) -> Page[AnnouncementCardOut]:
    return await service.list_announcements(db, user, pagination)


@router.put("/announcements/{announcement_id}", status_code=status.HTTP_204_NO_CONTENT)
async def add_announcement(announcement_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.add_announcement(db, user, announcement_id)


@router.delete("/announcements/{announcement_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_announcement(announcement_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.remove_announcement(db, user, announcement_id)


# --- Événements ---

@router.get("/events", response_model=Page[EventCardOut])
async def list_events(user: CurrentUser, db: DbSession, pagination: Pagination) -> Page[EventCardOut]:
    return await service.list_events(db, user, pagination)


@router.put("/events/{event_id}", status_code=status.HTTP_204_NO_CONTENT)
async def add_event(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.add_event(db, user, event_id)


@router.delete("/events/{event_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_event(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.remove_event(db, user, event_id)


# --- Destinations ---

@router.get("/cities", response_model=Page[CityOut])
async def list_cities(user: CurrentUser, db: DbSession, pagination: Pagination) -> Page[CityOut]:
    return await service.list_cities(db, user, pagination)


@router.put("/cities/{city_id}", status_code=status.HTTP_204_NO_CONTENT)
async def add_city(city_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.add_city(db, user, city_id)


@router.delete("/cities/{city_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_city(city_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.remove_city(db, user, city_id)