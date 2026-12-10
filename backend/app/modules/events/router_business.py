"""
Routes de l'équipe organisatrice pour ses événements : /api/v1/business/events/...
Propriétaires et gestionnaires (les contrôleurs passent par /scan).
L'annulation est réservée au propriétaire (remboursements).
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.core.enums import EventStatus
from app.core.pagination import Page, Pagination
from app.modules.events import service
from app.modules.events.schemas import (
    EventBusinessOut,
    EventCancel,
    EventCreate,
    EventUpdate,
)

router = APIRouter(prefix="/events", tags=["Business · Événements"])


@router.post("", response_model=EventBusinessOut, status_code=status.HTTP_201_CREATED)
async def create_event(data: EventCreate, user: CurrentUser, db: DbSession) -> EventBusinessOut:
    """Crée un événement en brouillon pour un de mes organisateurs."""
    return await service.create_event(db, user, data)


@router.get("", response_model=Page[EventBusinessOut])
async def list_my_events(
    user: CurrentUser,
    db: DbSession,
    pagination: Pagination,
    organizer_id: uuid.UUID | None = None,
    status_filter: EventStatus | None = None,
) -> Page[EventBusinessOut]:
    return await service.list_my_events(
        db, user, pagination, organizer_id=organizer_id, status=status_filter
    )


@router.get("/{event_id}", response_model=EventBusinessOut)
async def get_my_event(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> EventBusinessOut:
    return await service.get_my_event(db, user, event_id)


@router.patch("/{event_id}", response_model=EventBusinessOut)
async def update_my_event(
    event_id: uuid.UUID, data: EventUpdate, user: CurrentUser, db: DbSession
) -> EventBusinessOut:
    return await service.update_my_event(db, user, event_id, data)


@router.post("/{event_id}/submit", response_model=EventBusinessOut)
async def submit_my_event(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> EventBusinessOut:
    """Soumet l'événement à la validation de l'équipe PLAN SHAP."""
    return await service.submit_my_event(db, user, event_id)


@router.post("/{event_id}/cancel", response_model=EventBusinessOut)
async def cancel_my_event(
    event_id: uuid.UUID, data: EventCancel, user: CurrentUser, db: DbSession
) -> EventBusinessOut:
    return await service.cancel_my_event(db, user, event_id, data.reason)


@router.post("/{event_id}/close", response_model=EventBusinessOut)
async def close_my_event(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> EventBusinessOut:
    """Clôture un événement terminé."""
    return await service.close_my_event(db, user, event_id)