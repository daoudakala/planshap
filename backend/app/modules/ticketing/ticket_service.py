"""
Billets et catégories de billets.

- Catégories (organisateur) : création, modification, disponibilité, prix « À partir de »
- Émission des billets (appelée par order_service, dans sa transaction)
- « Mes billets » (acheteur) et liste des billets d'un événement (organisateur)

Disponibilité calculée : AVAILABLE / LOW (« Dernières places ») / SOLD_OUT /
NOT_STARTED / ENDED. Un billet valide dont l'événement est terminé est
présenté comme EXPIRED (sans écriture en base).
"""

import uuid
from datetime import datetime

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, TicketStatus
from app.core.exceptions import BusinessRuleError, NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import ORGANIZER_MANAGERS, ensure_organizer_access
from app.core.utils import generate_ticket_code, utcnow
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.organizers import service as organizers_service
from app.modules.geo.models import City, Commune
from app.modules.ticketing import qr
from app.modules.ticketing.models import Order, OrderItem, Ticket, TicketType
from app.modules.ticketing.schemas import (
    Availability,
    TicketBusinessOut,
    TicketEventOut,
    TicketOut,
    TicketTypeBusinessOut,
    TicketTypeCreate,
    TicketTypePublicOut,
    TicketTypeUpdate,
)
from app.modules.users.models import User

CLOSED_EVENT_STATUSES = (EventStatus.CANCELLED, EventStatus.CLOSED)


# ======================================================================
# Disponibilité
# ======================================================================

def low_stock_threshold(quantity: int) -> int:
    """« Dernières places » : 10 % de la jauge, entre 5 et 20 places."""
    return min(20, max(5, quantity // 10))


def availability(tt: TicketType, event: Event, now: datetime) -> Availability:
    if not tt.is_active or event.ends_at <= now or (tt.sales_end_at and tt.sales_end_at <= now):
        return Availability.ENDED
    if tt.sales_start_at and tt.sales_start_at > now:
        return Availability.NOT_STARTED
    if tt.available <= 0:
        return Availability.SOLD_OUT
    if tt.available <= low_stock_threshold(tt.quantity):
        return Availability.LOW
    return Availability.AVAILABLE


def _public_out(tt: TicketType, event: Event, now: datetime) -> TicketTypePublicOut:
    state = availability(tt, event, now)
    return TicketTypePublicOut(
        id=tt.id,
        name=tt.name,
        description=tt.description,
        price=tt.price,
        availability=state,
        remaining=tt.available if state == Availability.LOW else None,
        max_per_order=tt.max_per_order,
        requires_attendee_name=tt.requires_attendee_name,
        sales_start_at=tt.sales_start_at,
        sales_end_at=tt.sales_end_at,
    )


def _business_out(tt: TicketType, event: Event, now: datetime) -> TicketTypeBusinessOut:
    return TicketTypeBusinessOut(
        id=tt.id,
        event_id=tt.event_id,
        name=tt.name,
        description=tt.description,
        price=tt.price,
        quantity=tt.quantity,
        sold_count=tt.sold_count,
        reserved_count=tt.reserved_count,
        available=tt.available,
        availability=availability(tt, event, now),
        sales_start_at=tt.sales_start_at,
        sales_end_at=tt.sales_end_at,
        max_per_order=tt.max_per_order,
        requires_attendee_name=tt.requires_attendee_name,
        sort_order=tt.sort_order,
        is_active=tt.is_active,
        created_at=tt.created_at,
    )


async def _event_types(db: AsyncSession, event_id: uuid.UUID, active_only: bool) -> list[TicketType]:
    query = select(TicketType).where(TicketType.event_id == event_id)
    if active_only:
        query = query.where(TicketType.is_active.is_(True))
    return list(await db.scalars(query.order_by(TicketType.sort_order, TicketType.price, TicketType.name)))


# ======================================================================
# Catégories : public
# ======================================================================

async def list_public_ticket_types(db: AsyncSession, event_id: uuid.UUID) -> list[TicketTypePublicOut]:
    """Écran « Choisir les billets ». Les réservations expirées ont été libérées par l'appelant."""
    event = await events_service.get_published_event(db, event_id)
    now = utcnow()
    return [_public_out(tt, event, now) for tt in await _event_types(db, event.id, active_only=True)]


# ======================================================================
# Catégories : organisateur
# ======================================================================

async def _get_managed_event(db: AsyncSession, user: User, event_id: uuid.UUID) -> Event:
    event = await events_service.get_event(db, event_id)
    await ensure_organizer_access(db, user, event.organizer_id, allowed=ORGANIZER_MANAGERS)
    return event


async def _refresh_pricing(db: AsyncSession, event_id: uuid.UUID) -> None:
    prices = [tt.price for tt in await _event_types(db, event_id, active_only=True)]
    paid = [p for p in prices if p > 0]
    await events_service.set_pricing(
        db,
        event_id,
        price_from=min(paid) if paid else None,
        is_free=(not paid) if prices else None,
    )


async def _check_capacity(
    db: AsyncSession, event: Event, *, exclude_id: uuid.UUID | None, new_quantity: int
) -> None:
    """La somme des quantités ne dépasse pas la jauge de l'événement (si définie)."""
    if event.capacity is None:
        return
    query = select(func.coalesce(func.sum(TicketType.quantity), 0)).where(
        TicketType.event_id == event.id, TicketType.is_active.is_(True)
    )
    if exclude_id:
        query = query.where(TicketType.id != exclude_id)
    total = (await db.scalar(query)) + new_quantity
    if total > event.capacity:
        raise BusinessRuleError(
            f"Le total des billets ({total}) dépasse la jauge de l'événement ({event.capacity})",
            code="capacity_exceeded",
        )


async def _ensure_can_price(db: AsyncSession, event: Event, price: int) -> None:
    """Une catégorie payante n'est créée (ou rendue payante) que si l'organisateur peut vendre
    (niveau 4, actif) : sinon l'événement afficherait un prix que personne ne peut payer."""
    if price > 0:
        organizers_service.ensure_can_sell(await organizers_service.get_organizer(db, event.organizer_id))


def _ensure_sales_window(start: datetime | None, end: datetime | None) -> None:
    if start and end and end <= start:
        raise BusinessRuleError("La fin de vente doit être postérieure au début", code="invalid_period")


async def list_business_ticket_types(
    db: AsyncSession, user: User, event_id: uuid.UUID
) -> list[TicketTypeBusinessOut]:
    event = await _get_managed_event(db, user, event_id)
    now = utcnow()
    return [_business_out(tt, event, now) for tt in await _event_types(db, event.id, active_only=False)]


async def create_ticket_type(
    db: AsyncSession, user: User, event_id: uuid.UUID, data: TicketTypeCreate
) -> TicketTypeBusinessOut:
    event = await _get_managed_event(db, user, event_id)
    if event.status in CLOSED_EVENT_STATUSES:
        raise BusinessRuleError("Événement annulé ou clôturé", code="invalid_status")
    _ensure_sales_window(data.sales_start_at, data.sales_end_at)
    await _ensure_can_price(db, event, data.price)
    await _check_capacity(db, event, exclude_id=None, new_quantity=data.quantity)

    tt = TicketType(event_id=event.id, **data.model_dump())
    tt.name = tt.name.strip()
    db.add(tt)
    await db.flush()
    await _refresh_pricing(db, event.id)
    await db.commit()
    await db.refresh(tt)
    return _business_out(tt, event, utcnow())


async def update_ticket_type(
    db: AsyncSession, user: User, ticket_type_id: uuid.UUID, data: TicketTypeUpdate
) -> TicketTypeBusinessOut:
    tt = await db.scalar(select(TicketType).where(TicketType.id == ticket_type_id).with_for_update())
    if tt is None:
        raise NotFoundError("Catégorie de billets introuvable")
    event = await _get_managed_event(db, user, tt.event_id)
    if event.status in CLOSED_EVENT_STATUSES:
        raise BusinessRuleError("Événement annulé ou clôturé", code="invalid_status")

    changes = data.model_dump(exclude_unset=True)
    engaged = tt.sold_count + tt.reserved_count

    if "price" in changes and changes["price"] is not None and changes["price"] != tt.price and engaged:
        raise BusinessRuleError(
            "Le prix ne peut plus changer : des billets ont déjà été vendus ou réservés. "
            "Créez une nouvelle catégorie.",
            code="price_locked",
        )
    if "price" in changes and changes["price"] is not None:
        await _ensure_can_price(db, event, changes["price"])

    new_quantity = changes.get("quantity") if changes.get("quantity") is not None else tt.quantity
    if new_quantity < engaged:
        raise BusinessRuleError(
            f"La quantité ne peut pas descendre sous {engaged} (billets vendus ou réservés)",
            code="quantity_too_low",
        )
    # Jauge : vérifiée si la quantité change, ou si une catégorie inactive est remise en vente
    # (une catégorie inactive ne compte pas dans la jauge : la réactiver peut la dépasser)
    reactivated = changes.get("is_active") is True and not tt.is_active
    if changes.get("quantity") is not None or reactivated:
        will_be_active = changes.get("is_active", tt.is_active) is not False
        if will_be_active:
            await _check_capacity(db, event, exclude_id=tt.id, new_quantity=new_quantity)

    _ensure_sales_window(changes.get("sales_start_at", tt.sales_start_at), changes.get("sales_end_at", tt.sales_end_at))

    for key, value in changes.items():
        if value is None and key in ("name", "price", "quantity", "max_per_order",
                                     "requires_attendee_name", "sort_order", "is_active"):
            continue
        setattr(tt, key, value.strip() if key == "name" else value)

    tt.updated_at = utcnow()
    await db.flush()
    await _refresh_pricing(db, event.id)
    await db.commit()
    return _business_out(tt, event, utcnow())


# ======================================================================
# Émission (appelée par order_service, sans commit)
# ======================================================================

async def _unique_codes(db: AsyncSession, count: int) -> list[str]:
    codes: set[str] = set()
    while len(codes) < count:
        candidates = {generate_ticket_code() for _ in range(count - len(codes))} - codes
        taken = set(await db.scalars(select(Ticket.code).where(Ticket.code.in_(candidates))))
        codes |= candidates - taken
    return list(codes)


async def issue_tickets(db: AsyncSession, order: Order, items: list[OrderItem]) -> list[Ticket]:
    codes = iter(await _unique_codes(db, sum(i.quantity for i in items)))
    tickets: list[Ticket] = []
    for item in items:
        for index in range(item.quantity):
            ticket = Ticket(
                code=next(codes),
                order_id=order.id,
                order_item_id=item.id,
                event_id=order.event_id,
                ticket_type_id=item.ticket_type_id,
                owner_id=order.user_id,
                attendee_name=item.attendee_names[index] if item.attendee_names else None,
                price=item.unit_price,
                status=TicketStatus.VALID,
            )
            db.add(ticket)
            tickets.append(ticket)
    await db.flush()
    return tickets


async def set_order_tickets_status(
    db: AsyncSession, order_id: uuid.UUID, status: TicketStatus, reason: str | None = None
) -> int:
    """Annulation / remboursement des billets valides d'une commande. Sans commit."""
    tickets = list(
        await db.scalars(
            select(Ticket).where(Ticket.order_id == order_id, Ticket.status == TicketStatus.VALID)
        )
    )
    for ticket in tickets:
        ticket.status = status
        ticket.status_reason = reason
        ticket.cancelled_at = utcnow()
    return len(tickets)


# ======================================================================
# « Mes billets »
# ======================================================================

def _display_status(ticket: Ticket, event: Event, now: datetime) -> TicketStatus:
    if ticket.status == TicketStatus.VALID and event.ends_at <= now:
        return TicketStatus.EXPIRED
    return ticket.status


async def _ticket_outs(db: AsyncSession, tickets: list[Ticket]) -> list[TicketOut]:
    if not tickets:
        return []
    events = {
        e.id: e for e in await db.scalars(select(Event).where(Event.id.in_({t.event_id for t in tickets})))
    }
    city_names = dict(
        (await db.execute(select(City.id, City.name).where(City.id.in_({e.city_id for e in events.values()})))).all()
    )
    commune_ids = {e.commune_id for e in events.values() if e.commune_id}
    commune_names = dict(
        (await db.execute(select(Commune.id, Commune.name).where(Commune.id.in_(commune_ids)))).all()
    ) if commune_ids else {}
    items = {
        i.id: i for i in await db.scalars(
            select(OrderItem).where(OrderItem.id.in_({t.order_item_id for t in tickets}))
        )
    }
    references = dict(
        (await db.execute(
            select(Order.id, Order.reference).where(Order.id.in_({t.order_id for t in tickets}))
        )).all()
    )

    now = utcnow()
    outs = []
    for t in tickets:
        event = events[t.event_id]
        status = _display_status(t, event, now)
        usable = status == TicketStatus.VALID and event.status not in CLOSED_EVENT_STATUSES
        outs.append(
            TicketOut(
                id=t.id,
                code=t.code,
                status=status,
                ticket_type_name=items[t.order_item_id].ticket_type_name,
                price=t.price,
                attendee_name=t.attendee_name,
                event=TicketEventOut(
                    id=event.id,
                    slug=event.slug,
                    title=event.title,
                    cover_url=event.cover_url,
                    starts_at=event.starts_at,
                    ends_at=event.ends_at,
                    venue_name=event.venue_name,
                    address=event.address,
                    city_name=city_names.get(event.city_id, ""),
                    commune_name=commune_names.get(event.commune_id),
                ),
                order_reference=references[t.order_id],
                qr_token=qr.sign(t.id, t.event_id, t.qr_version) if usable else None,
                used_at=t.used_at,
                created_at=t.created_at,
            )
        )
    return outs


async def list_my_tickets(
    db: AsyncSession, user: User, pagination: PaginationParams, *, upcoming: bool | None = None
) -> Page[TicketOut]:
    """upcoming=True : à venir (plus proches d'abord) ; False : passés ; None : tous."""
    now = utcnow()
    query = select(Ticket).join(Event, Event.id == Ticket.event_id).where(Ticket.owner_id == user.id)
    if upcoming is True:
        query = query.where(Event.ends_at > now).order_by(Event.starts_at.asc(), Ticket.created_at)
    elif upcoming is False:
        query = query.where(Event.ends_at <= now).order_by(Event.starts_at.desc(), Ticket.created_at)
    else:
        query = query.order_by((Event.ends_at <= now).asc(), Event.starts_at.asc(), Ticket.created_at)
    tickets, total = await paginate(db, query.order_by(Ticket.id), pagination)
    return Page.build(await _ticket_outs(db, tickets), total, pagination)


async def get_my_ticket(db: AsyncSession, user: User, ticket_id: uuid.UUID) -> TicketOut:
    ticket = await db.get(Ticket, ticket_id)
    if ticket is None or ticket.owner_id != user.id:
        raise NotFoundError("Billet introuvable")
    return (await _ticket_outs(db, [ticket]))[0]


# ======================================================================
# Billets d'un événement (organisateur)
# ======================================================================

async def list_event_tickets(
    db: AsyncSession,
    user: User,
    event_id: uuid.UUID,
    pagination: PaginationParams,
    *,
    status: TicketStatus | None = None,
    q: str | None = None,
) -> Page[TicketBusinessOut]:
    await _get_managed_event(db, user, event_id)

    query = (
        select(Ticket, Order.buyer_name, Order.reference, OrderItem.ticket_type_name)
        .join(Order, Order.id == Ticket.order_id)
        .join(OrderItem, OrderItem.id == Ticket.order_item_id)
        .where(Ticket.event_id == event_id)
    )
    if status:
        query = query.where(Ticket.status == status)
    if q and q.strip():
        term = f"%{q.strip()}%"
        query = query.where(
            or_(Ticket.code.ilike(term), Ticket.attendee_name.ilike(term), Order.buyer_name.ilike(term))
        )
    rows, total = await paginate(
        db, query.order_by(Ticket.created_at.desc(), Ticket.id), pagination, scalars=False
    )
    items = [
        TicketBusinessOut(
            id=t.id,
            code=t.code,
            status=t.status,
            ticket_type_name=type_name,
            price=t.price,
            attendee_name=t.attendee_name,
            buyer_name=buyer_name,
            order_reference=reference,
            used_at=t.used_at,
            created_at=t.created_at,
        )
        for t, buyer_name, reference, type_name in rows
    ]
    return Page.build(items, total, pagination)