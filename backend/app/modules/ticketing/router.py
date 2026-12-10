"""
Billetterie côté acheteur (cahier des charges §19–20) :

  GET  /events/{event_id}/ticket-types   Choisir les billets (sans compte)
  POST /orders                           Créer la commande (récapitulatif)
  GET  /me/orders                        Mes commandes
  GET  /me/orders/{order_id}             Détail / confirmation
  POST /me/orders/{order_id}/cancel      Annuler avant paiement
  GET  /me/tickets                       Mes billets (à venir / passés)
  GET  /me/tickets/{ticket_id}           Billet numérique + QR
"""

import uuid
from enum import Enum

from fastapi import APIRouter, Depends, status

from app.core.config import settings
from app.core.deps import CurrentUser, DbSession
from app.core.pagination import Page, Pagination
from app.core.rate_limit import rate_limit
from app.modules.ticketing import order_service, ticket_service
from app.modules.ticketing.schemas import OrderCreate, OrderOut, TicketOut, TicketTypePublicOut

router = APIRouter(tags=["Billetterie"])


class TicketScope(str, Enum):
    UPCOMING = "upcoming"
    PAST = "past"
    ALL = "all"


@router.get("/events/{event_id}/ticket-types", response_model=list[TicketTypePublicOut])
async def list_ticket_types(event_id: uuid.UUID, db: DbSession) -> list[TicketTypePublicOut]:
    """Catégories en vente, avec disponibilité (« Dernières places », « Complet »…)."""
    return await order_service.list_ticket_types_for_purchase(db, event_id)


# --- Commandes ---

@router.post(
    "/orders",
    response_model=OrderOut,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(rate_limit("orders", settings.RATE_LIMIT_PAYMENT))],
)
async def create_order(data: OrderCreate, user: CurrentUser, db: DbSession) -> OrderOut:
    """
    Réserve les places pour ORDER_EXPIRATION_MINUTES.
    Commande gratuite : billets émis immédiatement (status = paid).
    """
    return await order_service.create_order(db, user, data)


@router.get("/me/orders", response_model=Page[OrderOut])
async def list_my_orders(user: CurrentUser, db: DbSession, pagination: Pagination) -> Page[OrderOut]:
    return await order_service.list_my_orders(db, user, pagination)


@router.get("/me/orders/{order_id}", response_model=OrderOut)
async def get_my_order(order_id: uuid.UUID, user: CurrentUser, db: DbSession) -> OrderOut:
    return await order_service.get_my_order(db, user, order_id)


@router.post("/me/orders/{order_id}/cancel", response_model=OrderOut)
async def cancel_my_order(order_id: uuid.UUID, user: CurrentUser, db: DbSession) -> OrderOut:
    """Annulation avant paiement : les places sont libérées immédiatement."""
    return await order_service.cancel_my_order(db, user, order_id)


# --- Billets ---

@router.get("/me/tickets", response_model=Page[TicketOut])
async def list_my_tickets(
    user: CurrentUser,
    db: DbSession,
    pagination: Pagination,
    scope: TicketScope = TicketScope.UPCOMING,
) -> Page[TicketOut]:
    """Onglet « Mes billets » : à venir par défaut (les plus proches d'abord)."""
    upcoming = {TicketScope.UPCOMING: True, TicketScope.PAST: False, TicketScope.ALL: None}[scope]
    return await ticket_service.list_my_tickets(db, user, pagination, upcoming=upcoming)


@router.get("/me/tickets/{ticket_id}", response_model=TicketOut)
async def get_my_ticket(ticket_id: uuid.UUID, user: CurrentUser, db: DbSession) -> TicketOut:
    """Billet numérique : code, QR signé (si valide), événement, lieu."""
    return await ticket_service.get_my_ticket(db, user, ticket_id)