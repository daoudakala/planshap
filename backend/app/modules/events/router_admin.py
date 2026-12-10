"""
Routes d'administration des événements : /api/v1/admin/events/...
File de validation (?status_filter=pending_review), publication, refus,
suspension, annulation, clôture, mise à la une.
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import EventStatus
from app.core.pagination import Page, Pagination
from app.modules.events import service
from app.modules.events.schemas import (
    EventBusinessOut,
    EventCancel,
    EventFeature,
    EventReject,
)

router = APIRouter(prefix="/events", tags=["Admin · Événements"])


@router.get("", response_model=Page[EventBusinessOut])
async def list_events(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: EventStatus | None = None,
    q: str | None = None,
    organizer_id: uuid.UUID | None = None,
) -> Page[EventBusinessOut]:
    """pending_review : file de validation, du plus ancien au plus récent."""
    return await service.admin_list_events(
        db, pagination, status=status_filter, q=q, organizer_id=organizer_id
    )


@router.get("/{event_id}", response_model=EventBusinessOut)
async def get_event(event_id: uuid.UUID, _: AdminUser, db: DbSession) -> EventBusinessOut:
    return await service.admin_get_event(db, event_id)


@router.post("/{event_id}/publish", response_model=EventBusinessOut)
async def publish_event(event_id: uuid.UUID, _: AdminUser, db: DbSession) -> EventBusinessOut:
    return await service.admin_publish(db, event_id)


@router.post("/{event_id}/reject", response_model=EventBusinessOut)
async def reject_event(
    event_id: uuid.UUID, data: EventReject, _: AdminUser, db: DbSession
) -> EventBusinessOut:
    return await service.admin_reject(db, event_id, data.reason)


@router.post("/{event_id}/suspend", response_model=EventBusinessOut)
async def suspend_event(event_id: uuid.UUID, _: AdminUser, db: DbSession) -> EventBusinessOut:
    return await service.admin_suspend(db, event_id)


@router.post("/{event_id}/cancel", response_model=EventBusinessOut)
async def cancel_event(
    event_id: uuid.UUID, data: EventCancel, _: AdminUser, db: DbSession
) -> EventBusinessOut:
    return await service.admin_cancel(db, event_id, data.reason)


@router.post("/{event_id}/close", response_model=EventBusinessOut)
async def close_event(event_id: uuid.UUID, _: AdminUser, db: DbSession) -> EventBusinessOut:
    return await service.admin_close(db, event_id)


@router.put("/{event_id}/featured", response_model=EventBusinessOut)
async def set_featured(
    event_id: uuid.UUID, data: EventFeature, _: AdminUser, db: DbSession
) -> EventBusinessOut:
    return await service.admin_set_featured(db, event_id, data.featured_until)