"""
Billetterie côté organisateur : /api/v1/business/...

  GET   /events/{event_id}/ticket-types    catégories (avec vendus / réservés / restants)
  POST  /events/{event_id}/ticket-types    créer une catégorie
  PATCH /ticket-types/{ticket_type_id}     modifier (prix verrouillé après la 1re vente)
  GET   /events/{event_id}/orders          commandes de l'événement (détail financier)
  GET   /events/{event_id}/tickets         billets émis (recherche par code / nom)

Propriétaires et gestionnaires de l'organisateur.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.core.enums import OrderStatus, TicketStatus
from app.core.pagination import Page, Pagination
from app.modules.ticketing import order_service, ticket_service
from app.modules.ticketing.schemas import (
    OrderBusinessOut,
    TicketBusinessOut,
    TicketTypeBusinessOut,
    TicketTypeCreate,
    TicketTypeUpdate,
)

router = APIRouter(tags=["Business · Billetterie"])


# --- Catégories de billets ---

@router.get("/events/{event_id}/ticket-types", response_model=list[TicketTypeBusinessOut])
async def list_ticket_types(
    event_id: uuid.UUID, user: CurrentUser, db: DbSession
) -> list[TicketTypeBusinessOut]:
    return await ticket_service.list_business_ticket_types(db, user, event_id)


@router.post(
    "/events/{event_id}/ticket-types",
    response_model=TicketTypeBusinessOut,
    status_code=status.HTTP_201_CREATED,
)
async def create_ticket_type(
    event_id: uuid.UUID, data: TicketTypeCreate, user: CurrentUser, db: DbSession
) -> TicketTypeBusinessOut:
    return await ticket_service.create_ticket_type(db, user, event_id, data)


@router.patch("/ticket-types/{ticket_type_id}", response_model=TicketTypeBusinessOut)
async def update_ticket_type(
    ticket_type_id: uuid.UUID, data: TicketTypeUpdate, user: CurrentUser, db: DbSession
) -> TicketTypeBusinessOut:
    """is_active = false pour retirer une catégorie de la vente."""
    return await ticket_service.update_ticket_type(db, user, ticket_type_id, data)


# --- Ventes ---

@router.get("/events/{event_id}/orders", response_model=Page[OrderBusinessOut])
async def list_event_orders(
    event_id: uuid.UUID,
    user: CurrentUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: OrderStatus | None = None,
) -> Page[OrderBusinessOut]:
    return await order_service.list_event_orders(db, user, event_id, pagination, status=status_filter)


@router.get("/events/{event_id}/tickets", response_model=Page[TicketBusinessOut])
async def list_event_tickets(
    event_id: uuid.UUID,
    user: CurrentUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: TicketStatus | None = None,
    q: str | None = None,
) -> Page[TicketBusinessOut]:
    """q : code du billet, nom du participant ou de l'acheteur."""
    return await ticket_service.list_event_tickets(
        db, user, event_id, pagination, status=status_filter, q=q
    )