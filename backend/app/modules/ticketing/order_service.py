"""
Commandes de billets (cahier des charges §19).

Garanties :
- Pas de survente : les catégories sont verrouillées (SELECT … FOR UPDATE,
  toujours dans l'ordre des identifiants pour éviter les interblocages),
  et la base refuse sold + reserved > quantity.
- Idempotence : une même clé (utilisateur, idempotency_key) renvoie la même commande.
- Expiration sans worker : les réservations expirées sont libérées avant
  chaque nouvelle réservation sur l'événement (et à la lecture).
- Anti-accaparement (§40) : au plus MAX_PENDING_ORDERS commandes en attente par utilisateur.
- Paiement tardif : un paiement confirmé après expiration est honoré s'il reste
  des places ; sinon la commande est marquée « remboursement requis ».

Gratuit (sous-total 0) : billets émis immédiatement, sans paiement.
"""

import uuid
from datetime import timedelta

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import OrderStatus, TicketStatus ;
from app.core.exceptions import (
    BadRequestError,
    BusinessRuleError,
    ConflictError,
    NotFoundError,
)
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import ORGANIZER_MANAGERS, ensure_organizer_access
from app.core.utils import random_code, utcnow
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.notifications import service as notifications_service
from app.modules.finance import commission as commission_service
from app.modules.organizers import service as organizers_service
from app.modules.ticketing import ticket_service
from app.modules.ticketing.models import Order, OrderItem, Ticket, TicketType
from app.modules.ticketing.schemas import (
    Availability,
    OrderBusinessOut,
    OrderCreate,
    OrderEventOut,
    OrderItemOut,
    OrderOut,
)
from app.modules.users.models import User

MAX_PENDING_ORDERS = 3
LATE_PAYMENT_NO_STOCK = "Paiement reçu après expiration, places épuisées : remboursement requis"


# ======================================================================
# Mise en forme
# ======================================================================

async def _load_items(db: AsyncSession, order_ids: list[uuid.UUID]) -> dict[uuid.UUID, list[OrderItem]]:
    items: dict[uuid.UUID, list[OrderItem]] = {}
    for item in await db.scalars(select(OrderItem).where(OrderItem.order_id.in_(order_ids))):
        items.setdefault(item.order_id, []).append(item)
    return items


async def _load_events(db: AsyncSession, event_ids: set[uuid.UUID]) -> dict[uuid.UUID, OrderEventOut]:
    return {
        e.id: OrderEventOut(
            id=e.id,
            slug=e.slug,
            title=e.title,
            cover_url=e.cover_url,
            starts_at=e.starts_at,
            ends_at=e.ends_at,
            venue_name=e.venue_name,
        )
        for e in await db.scalars(select(Event).where(Event.id.in_(event_ids)))
    }


def _order_data(order: Order, items: list[OrderItem], event: OrderEventOut) -> dict:
    return {
        "id": order.id,
        "reference": order.reference,
        "status": order.status,
        "event": event,
        "items": [
            OrderItemOut(
                ticket_type_id=i.ticket_type_id,
                ticket_type_name=i.ticket_type_name,
                quantity=i.quantity,
                unit_price=i.unit_price,
                line_total=i.unit_price * i.quantity,
                attendee_names=i.attendee_names,
            )
            for i in items
        ],
        "subtotal": order.subtotal,
        "currency": order.currency,
        "is_free": order.subtotal == 0,
        "expires_at": order.expires_at if order.status == OrderStatus.PENDING else None,
        "paid_at": order.paid_at,
        "created_at": order.created_at,
    }


async def build_order_outs(db: AsyncSession, orders: list[Order]) -> list[OrderOut]:
    if not orders:
        return []
    items = await _load_items(db, [o.id for o in orders])
    events = await _load_events(db, {o.event_id for o in orders})
    return [OrderOut(**_order_data(o, items.get(o.id, []), events[o.event_id])) for o in orders]


async def build_order_out(db: AsyncSession, order: Order) -> OrderOut:
    return (await build_order_outs(db, [order]))[0]


async def _business_outs(db: AsyncSession, orders: list[Order]) -> list[OrderBusinessOut]:
    if not orders:
        return []
    items = await _load_items(db, [o.id for o in orders])
    events = await _load_events(db, {o.event_id for o in orders})
    return [
        OrderBusinessOut(
            **_order_data(o, items.get(o.id, []), events[o.event_id]),
            buyer_name=o.buyer_name,
            buyer_phone=o.buyer_phone,
            buyer_email=o.buyer_email,
            commission_amount=o.commission_amount,
            payment_fee_amount=o.payment_fee_amount,
            net_amount=o.net_amount,
        )
        for o in orders
    ]


# ======================================================================
# Réservations : verrous et libération
# ======================================================================

async def _lock_ticket_types(db: AsyncSession, ids: set[uuid.UUID]) -> dict[uuid.UUID, TicketType]:
    """Verrouille les catégories, toujours dans le même ordre (évite les interblocages)."""
    rows = await db.scalars(
        select(TicketType).where(TicketType.id.in_(ids)).order_by(TicketType.id).with_for_update()
    )
    return {tt.id: tt for tt in rows}


async def _release_reservation(db: AsyncSession, order: Order) -> None:
    items = (await _load_items(db, [order.id])).get(order.id, [])
    types = await _lock_ticket_types(db, {i.ticket_type_id for i in items})
    for item in items:
        tt = types[item.ticket_type_id]
        tt.reserved_count = max(tt.reserved_count - item.quantity, 0)


async def release_expired_orders(
    db: AsyncSession, *, event_id: uuid.UUID | None = None, limit: int = 200
) -> int:
    """Passe en EXPIRED les commandes en attente dépassées et libère leurs places. Sans commit."""
    query = select(Order).where(Order.status == OrderStatus.PENDING, Order.expires_at < utcnow())
    if event_id:
        query = query.where(Order.event_id == event_id)
    orders = list(
        await db.scalars(query.order_by(Order.expires_at).limit(limit).with_for_update(skip_locked=True))
    )
    for order in orders:
        await _release_reservation(db, order)
        order.status = OrderStatus.EXPIRED
    if orders:
        await db.flush()
    return len(orders)


async def _unique_reference(db: AsyncSession) -> str:
    while True:
        reference = f"CMD-{utcnow().year}-{random_code(6)}"
        if not await db.scalar(select(Order.id).where(Order.reference == reference)):
            return reference


# ======================================================================
# Acheteur
# ======================================================================
async def _matches_request(db: AsyncSession, order: Order, data: OrderCreate) -> bool:
    """
    La commande existante correspond-elle exactement à la demande ?
    Même événement et mêmes lignes (type de billet, quantité, noms des participants).
    Les noms de OrderCreate sont déjà nettoyés par le validateur (strip).
    """
    if order.event_id != data.event_id:
        return False
    rows = (await db.scalars(select(OrderItem).where(OrderItem.order_id == order.id))).all()
    stored = {(row.ticket_type_id, row.quantity, tuple(row.attendee_names or ())) for row in rows}
    requested = {(item.ticket_type_id, item.quantity, tuple(item.attendee_names or ())) for item in data.items}
    return stored == requested

async def create_order(db: AsyncSession, user: User, data: OrderCreate) -> OrderOut:
    # 1. Idempotence : même clé → même commande
    existing = await db.scalar(
        select(Order).where(Order.user_id == user.id, Order.idempotency_key == data.idempotency_key)
    )
    if existing:
        # Même clé : même commande si la demande est identique (double appui, nouvel essai),
        # refus explicite sinon (une clé réutilisée ne doit jamais renvoyer un autre panier).
        if not await _matches_request(db, existing, data):
            raise ConflictError(
                "Cette clé de commande a déjà servi pour une autre demande", code="idempotency_conflict"
            )
        return await build_order_out(db, existing)

    # 2. Événement et organisateur
    event = await events_service.get_published_event(db, data.event_id)
    now = utcnow()
    if event.ends_at <= now:
        raise BusinessRuleError("Cet événement est terminé", code="event_ended")
    organizer = await organizers_service.get_organizer(db, event.organizer_id)

    # 3. Anti-accaparement
    pending = await db.scalar(
        select(func.count()).select_from(Order).where(
            Order.user_id == user.id, Order.status == OrderStatus.PENDING, Order.expires_at > now
        )
    )
    if pending >= MAX_PENDING_ORDERS:
        raise BusinessRuleError(
            "Vous avez déjà des commandes en attente de paiement : finalisez-les ou annulez-les",
            code="too_many_pending_orders",
        )

    # 4. Libération des réservations expirées, puis verrouillage des catégories
    await release_expired_orders(db, event_id=event.id)
    wanted = {item.ticket_type_id: item for item in data.items}
    types = await _lock_ticket_types(db, set(wanted))
    if len(types) != len(wanted) or any(tt.event_id != event.id for tt in types.values()):
        raise BadRequestError("Catégorie de billets inconnue pour cet événement", code="invalid_ticket_type")

    # 5. Contrôles par catégorie et calcul du sous-total
    subtotal, ticket_count = 0, 0
    for tt in types.values():
        item = wanted[tt.id]
        state = ticket_service.availability(tt, event, now)
        if state in (Availability.ENDED, Availability.NOT_STARTED):
            raise BusinessRuleError(f"« {tt.name} » n'est pas en vente", code="not_on_sale")
        if item.quantity > tt.max_per_order:
            raise BusinessRuleError(
                f"Maximum {tt.max_per_order} billet(s) « {tt.name} » par commande",
                code="max_per_order",
            )
        if item.quantity > tt.available:
            raise BusinessRuleError(
                f"Plus que {tt.available} place(s) en « {tt.name} »" if tt.available else f"« {tt.name} » est complet",
                code="sold_out",
                details={"ticket_type_id": str(tt.id), "available": tt.available},
            )
        if tt.requires_attendee_name and not item.attendee_names:
            raise BadRequestError(
                f"Le nom de chaque participant est requis pour « {tt.name} »",
                code="attendee_names_required",
            )
        subtotal += tt.price * item.quantity
        ticket_count += item.quantity

    # 6. Droit de vendre (payant : niveau 4) / organisateur actif (gratuit)
    if subtotal > 0:
        organizers_service.ensure_can_sell(organizer)
    else:
        organizers_service.ensure_active(organizer)

    # 7. Commission figée
    commission = await commission_service.quote(
        db,
        organizer_id=organizer.id,
        event_id=event.id,
        subtotal=subtotal,
        ticket_count=ticket_count,
    )

    order = Order(
        id=uuid.uuid4(),
        reference=await _unique_reference(db),
        user_id=user.id,
        event_id=event.id,
        organizer_id=organizer.id,
        status=OrderStatus.PENDING,
        subtotal=subtotal,
        commission_amount=commission.amount,
        payment_fee_amount=0,
        net_amount=subtotal - commission.amount,
        commission_percent=commission.percent,
        commission_fixed=commission.fixed_per_ticket,
        commission_rule_id=commission.rule_id,
        buyer_name=user.full_name,
        buyer_phone=user.phone,
        buyer_email=user.email,
        idempotency_key=data.idempotency_key,
        expires_at=now + timedelta(minutes=settings.ORDER_EXPIRATION_MINUTES) if subtotal > 0 else None,
    )
    db.add(order)
    await db.flush()

    # 8. Lignes + réservation (payant) ou vente directe (gratuit)
    items: list[OrderItem] = []
    for tt in types.values():
        item = wanted[tt.id]
        order_item = OrderItem(
            order_id=order.id,
            ticket_type_id=tt.id,
            ticket_type_name=tt.name,
            quantity=item.quantity,
            unit_price=tt.price,
            attendee_names=item.attendee_names,
        )
        db.add(order_item)
        items.append(order_item)
        if subtotal > 0:
            tt.reserved_count += item.quantity
        else:
            tt.sold_count += item.quantity
    await db.flush()

    if subtotal == 0:
        order.status = OrderStatus.PAID
        order.paid_at = now
        await ticket_service.issue_tickets(db, order, items)
        await notifications_service.notify_tickets_issued(db, order)

    try:
        await db.commit()
    except IntegrityError as exc:
        # Double envoi simultané avec la même clé : on renvoie la commande gagnante
        await db.rollback()
        winner = await db.scalar(
            select(Order).where(Order.user_id == user.id, Order.idempotency_key == data.idempotency_key)
        )
        if winner:
            if not await _matches_request(db, winner, data):
                raise ConflictError(
                    "Cette clé de commande a déjà servi pour une autre demande", code="idempotency_conflict"
                ) from exc
            return await build_order_out(db, winner)
        raise ConflictError("Commande impossible, réessayez") from exc

    return await build_order_out(db, order)


async def _get_my_order(db: AsyncSession, user: User, order_id: uuid.UUID, lock: bool = False) -> Order:
    query = select(Order).where(Order.id == order_id, Order.user_id == user.id)
    if lock:
        query = query.with_for_update()
    order = await db.scalar(query)
    if order is None:
        raise NotFoundError("Commande introuvable")
    return order


async def get_my_order(db: AsyncSession, user: User, order_id: uuid.UUID) -> OrderOut:
    order = await _get_my_order(db, user, order_id)
    if order.status == OrderStatus.PENDING and order.expires_at and order.expires_at < utcnow():
        await release_expired_orders(db, event_id=order.event_id)
        await db.commit()
        await db.refresh(order)
    return await build_order_out(db, order)


async def list_my_orders(db: AsyncSession, user: User, pagination: PaginationParams) -> Page[OrderOut]:
    query = select(Order).where(Order.user_id == user.id).order_by(Order.created_at.desc(), Order.id)
    orders, total = await paginate(db, query, pagination)
    return Page.build(await build_order_outs(db, orders), total, pagination)


async def cancel_my_order(db: AsyncSession, user: User, order_id: uuid.UUID) -> OrderOut:
    """Annulation avant paiement : les places sont libérées immédiatement."""
    order = await _get_my_order(db, user, order_id, lock=True)
    if order.status != OrderStatus.PENDING:
        raise BusinessRuleError("Seule une commande en attente de paiement peut être annulée", code="invalid_status")
    await _release_reservation(db, order)
    order.status = OrderStatus.CANCELLED
    order.cancelled_at = utcnow()
    await db.commit()
    return await build_order_out(db, order)


async def get_payable_order(db: AsyncSession, user: User, order_id: uuid.UUID) -> Order:
    """Utilisé par payments avant d'initier un paiement."""
    order = await _get_my_order(db, user, order_id)
    if order.status != OrderStatus.PENDING:
        raise BusinessRuleError("Cette commande n'est pas en attente de paiement", code="invalid_status")
    if order.subtotal <= 0:
        raise BusinessRuleError("Cette commande est gratuite", code="free_order")
    if order.expires_at and order.expires_at <= utcnow():
        raise BusinessRuleError("Le délai de paiement est dépassé, recommencez la commande", code="order_expired")
    return order


# ======================================================================
# Issue du paiement (appelées par payments, sans commit)
# ======================================================================

def requires_refund(order: Order) -> bool:
    return order.status != OrderStatus.PAID and order.failure_reason == LATE_PAYMENT_NO_STOCK


async def confirm_payment(db: AsyncSession, order_id: uuid.UUID, fee_amount: int) -> Order:
    """
    Paiement confirmé : places vendues, montants finalisés, billets émis.
    Idempotent (une commande déjà payée est renvoyée telle quelle).
    """
    order = await db.scalar(select(Order).where(Order.id == order_id).with_for_update())
    if order is None:
        raise NotFoundError("Commande introuvable")
    if order.status == OrderStatus.PAID:
        return order
    if order.status == OrderStatus.REFUNDED:
        raise BusinessRuleError("Commande déjà remboursée", code="invalid_status")

    items = (await _load_items(db, [order.id])).get(order.id, [])
    types = await _lock_ticket_types(db, {i.ticket_type_id for i in items})
    was_reserved = order.status == OrderStatus.PENDING

    # Paiement tardif : honoré seulement s'il reste des places
    if not was_reserved and any(types[i.ticket_type_id].available < i.quantity for i in items):
        order.failure_reason = LATE_PAYMENT_NO_STOCK
        return order

    for item in items:
        tt = types[item.ticket_type_id]
        if was_reserved:
            tt.reserved_count = max(tt.reserved_count - item.quantity, 0)
        tt.sold_count += item.quantity

    fee = max(0, min(fee_amount, order.subtotal - order.commission_amount))
    order.payment_fee_amount = fee
    order.net_amount = order.subtotal - order.commission_amount - fee
    order.status = OrderStatus.PAID
    order.paid_at = utcnow()
    order.failure_reason = None
    await db.flush()

    await ticket_service.issue_tickets(db, order, items)
    return order


async def fail_payment(db: AsyncSession, order_id: uuid.UUID, reason: str) -> Order:
    """Paiement refusé : les places réservées sont libérées. Sans commit."""
    order = await db.scalar(select(Order).where(Order.id == order_id).with_for_update())
    if order is None:
        raise NotFoundError("Commande introuvable")
    if order.status == OrderStatus.PENDING:
        await _release_reservation(db, order)
        order.status = OrderStatus.FAILED
        order.failure_reason = reason[:500]
    return order


# ======================================================================
# Organisateur et administration
# ======================================================================

async def list_event_orders(
    db: AsyncSession,
    user: User,
    event_id: uuid.UUID,
    pagination: PaginationParams,
    *,
    status: OrderStatus | None = None,
) -> Page[OrderBusinessOut]:
    event = await events_service.get_event(db, event_id)
    await ensure_organizer_access(db, user, event.organizer_id, allowed=ORGANIZER_MANAGERS)

    query = select(Order).where(Order.event_id == event_id)
    if status:
        query = query.where(Order.status == status)
    orders, total = await paginate(db, query.order_by(Order.created_at.desc(), Order.id), pagination)
    return Page.build(await _business_outs(db, orders), total, pagination)


async def admin_list_orders(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: OrderStatus | None = None,
    event_id: uuid.UUID | None = None,
    reference: str | None = None,
    refund_required: bool = False,
) -> Page[OrderBusinessOut]:
    query = select(Order)
    if status:
        query = query.where(Order.status == status)
    if event_id:
        query = query.where(Order.event_id == event_id)
    if reference:
        query = query.where(Order.reference == reference.strip().upper())
    if refund_required:
        query = query.where(Order.failure_reason == LATE_PAYMENT_NO_STOCK)
    orders, total = await paginate(db, query.order_by(Order.created_at.desc(), Order.id), pagination)
    return Page.build(await _business_outs(db, orders), total, pagination)


async def admin_get_order(db: AsyncSession, order_id: uuid.UUID) -> OrderBusinessOut:
    order = await db.get(Order, order_id)
    if order is None:
        raise NotFoundError("Commande introuvable")
    return (await _business_outs(db, [order]))[0]

# ======================================================================
# Écran « Choisir les billets »
# ======================================================================

async def list_ticket_types_for_purchase(db: AsyncSession, event_id: uuid.UUID):  # noqa: ANN201
    """Libère d'abord les réservations expirées : la disponibilité affichée est exacte."""
    if await release_expired_orders(db, event_id=event_id):
        await db.commit()
    return await ticket_service.list_public_ticket_types(db, event_id)



# ======================================================================
# Remboursement (appelé par finance/refund_service, sans commit)
# ======================================================================

async def mark_refunded(db: AsyncSession, order: Order, reason: str) -> int:
    """
    Commande payée → remboursée : billets passés en « refunded »,
    places remises en vente. Retourne le nombre de billets remboursés.
    """
    items = (await _load_items(db, [order.id])).get(order.id, [])
    types = await _lock_ticket_types(db, {i.ticket_type_id for i in items})
    for item in items:
        tt = types[item.ticket_type_id]
        tt.sold_count = max(tt.sold_count - item.quantity, 0)

    refunded = await ticket_service.set_order_tickets_status(db, order.id, TicketStatus.REFUNDED, reason)
    order.status = OrderStatus.REFUNDED
    order.refunded_at = utcnow()
    return refunded


async def has_used_tickets(db: AsyncSession, order_id: uuid.UUID) -> bool:
    return bool(
        await db.scalar(
            select(Ticket.id).where(Ticket.order_id == order_id, Ticket.status == TicketStatus.USED).limit(1)
        )
    )