"""
Grand livre (cahier des charges §23 et §26).

Écritures (montants signés, point de vue de l'organisateur), jamais modifiées :
  vente confirmée   → sale (+), commission (−), payment_fee (−)
  remboursement     → refund (−), commission_refund (+) si REFUND_RETURNS_COMMISSION
  retrait demandé   → withdrawal (−)          (montant bloqué immédiatement)
  retrait échoué    → withdrawal_reversal (+)
  correction admin  → adjustment (±)

Soldes calculés à la volée :
  « libéré » = écritures sans événement (retraits, ajustements) OU d'un événement
               terminé depuis plus de FUNDS_HOLD_HOURS
  disponible = somme des écritures libérées
  en attente = somme des écritures non libérées

Les fonctions record_* ne commitent pas : elles s'inscrivent dans la transaction
de l'opération qui les déclenche (paiement, remboursement, retrait).
"""

import uuid
from datetime import timedelta

from sqlalchemy import case, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import LedgerEntryType, TicketStatus, WithdrawalStatus
from app.core.pagination import Page, PaginationParams, paginate
from app.core.utils import utcnow
from app.modules.events.models import Event
from app.modules.finance.models import LedgerEntry, Withdrawal
from app.modules.finance.schemas import BalanceOut, EventFinanceOut, LedgerEntryOut
from app.modules.ticketing.models import Order, Ticket

T = LedgerEntryType
EARNING_TYPES = (T.SALE, T.COMMISSION, T.PAYMENT_FEE, T.REFUND, T.COMMISSION_REFUND, T.ADJUSTMENT)


def _hold() -> timedelta:
    return timedelta(hours=settings.FUNDS_HOLD_HOURS)


# ======================================================================
# Écritures (sans commit)
# ======================================================================

def _entry(
    *,
    organizer_id: uuid.UUID,
    type_: LedgerEntryType,
    amount: int,
    description: str,
    event_id: uuid.UUID | None = None,
    order_id: uuid.UUID | None = None,
    withdrawal_id: uuid.UUID | None = None,
    created_by: uuid.UUID | None = None,
) -> LedgerEntry:
    return LedgerEntry(
        organizer_id=organizer_id,
        type=type_,
        amount=amount,
        description=description[:300],
        event_id=event_id,
        order_id=order_id,
        withdrawal_id=withdrawal_id,
        created_by=created_by,
    )


async def record_sale(db: AsyncSession, order: Order) -> None:
    """Paiement confirmé. Idempotent : une commande n'est enregistrée qu'une fois."""
    if order.subtotal <= 0:
        return
    already = await db.scalar(
        select(LedgerEntry.id).where(LedgerEntry.order_id == order.id, LedgerEntry.type == T.SALE)
    )
    if already:
        return

    common = {"organizer_id": order.organizer_id, "event_id": order.event_id, "order_id": order.id}
    db.add(_entry(**common, type_=T.SALE, amount=order.subtotal,
                  description=f"Vente — commande {order.reference}"))
    if order.commission_amount > 0:
        db.add(_entry(**common, type_=T.COMMISSION, amount=-order.commission_amount,
                      description=f"Commission PLAN SHAP — {order.reference}"))
    if order.payment_fee_amount > 0:
        db.add(_entry(**common, type_=T.PAYMENT_FEE, amount=-order.payment_fee_amount,
                      description=f"Frais de paiement — {order.reference}"))


async def record_refund(db: AsyncSession, order: Order, created_by: uuid.UUID | None) -> None:
    """Remboursement intégral à l'acheteur. Idempotent."""
    if order.subtotal <= 0:
        return
    already = await db.scalar(
        select(LedgerEntry.id).where(LedgerEntry.order_id == order.id, LedgerEntry.type == T.REFUND)
    )
    if already:
        return

    common = {
        "organizer_id": order.organizer_id,
        "event_id": order.event_id,
        "order_id": order.id,
        "created_by": created_by,
    }
    db.add(_entry(**common, type_=T.REFUND, amount=-order.subtotal,
                  description=f"Remboursement — commande {order.reference}"))
    if settings.REFUND_RETURNS_COMMISSION and order.commission_amount > 0:
        db.add(_entry(**common, type_=T.COMMISSION_REFUND, amount=order.commission_amount,
                      description=f"Commission rendue — {order.reference}"))


def record_withdrawal(db: AsyncSession, withdrawal: Withdrawal) -> None:
    db.add(_entry(
        organizer_id=withdrawal.organizer_id,
        type_=T.WITHDRAWAL,
        amount=-withdrawal.amount,
        withdrawal_id=withdrawal.id,
        created_by=withdrawal.requested_by,
        description=f"Retrait {withdrawal.reference}",
    ))


def record_withdrawal_reversal(
    db: AsyncSession, withdrawal: Withdrawal, created_by: uuid.UUID | None, reason: str
) -> None:
    db.add(_entry(
        organizer_id=withdrawal.organizer_id,
        type_=T.WITHDRAWAL_REVERSAL,
        amount=withdrawal.amount,
        withdrawal_id=withdrawal.id,
        created_by=created_by,
        description=f"Retrait {withdrawal.reference} non effectué : {reason}",
    ))


def record_adjustment(
    db: AsyncSession,
    *,
    organizer_id: uuid.UUID,
    amount: int,
    description: str,
    event_id: uuid.UUID | None,
    created_by: uuid.UUID,
) -> None:
    db.add(_entry(
        organizer_id=organizer_id,
        type_=T.ADJUSTMENT,
        amount=amount,
        event_id=event_id,
        created_by=created_by,
        description=f"Ajustement : {description}",
    ))


# ======================================================================
# Soldes
# ======================================================================

def _released_condition():  # noqa: ANN202
    """Écriture libérée : sans événement, ou événement terminé depuis plus que le délai."""
    return or_(
        LedgerEntry.event_id.is_(None),
        Event.ends_at <= utcnow() - _hold(),
    )


async def available_amount(db: AsyncSession, organizer_id: uuid.UUID) -> int:
    """Montant disponible au retrait (appelé sous verrou par withdrawal_service)."""
    return await db.scalar(
        select(func.coalesce(func.sum(LedgerEntry.amount), 0))
        .select_from(LedgerEntry)
        .outerjoin(Event, Event.id == LedgerEntry.event_id)
        .where(LedgerEntry.organizer_id == organizer_id, _released_condition())
    ) or 0


async def compute_balance(db: AsyncSession, organizer_id: uuid.UUID) -> BalanceOut:
    released = _released_condition()
    rows = await db.execute(
        select(
            LedgerEntry.type,
            func.coalesce(func.sum(LedgerEntry.amount), 0),
            func.coalesce(func.sum(case((released, LedgerEntry.amount), else_=0)), 0),
        )
        .select_from(LedgerEntry)
        .outerjoin(Event, Event.id == LedgerEntry.event_id)
        .where(LedgerEntry.organizer_id == organizer_id)
        .group_by(LedgerEntry.type)
    )
    total: dict[LedgerEntryType, int] = {}
    released_total = grand_total = 0
    for type_, amount, released_amount in rows:
        total[type_] = int(amount)
        grand_total += int(amount)
        released_total += int(released_amount)

    withdrawals = dict(
        (
            await db.execute(
                select(Withdrawal.status, func.coalesce(func.sum(Withdrawal.amount), 0))
                .where(Withdrawal.organizer_id == organizer_id)
                .group_by(Withdrawal.status)
            )
        ).all()
    )

    return BalanceOut(
        gross_sales=total.get(T.SALE, 0),
        commission=-(total.get(T.COMMISSION, 0) + total.get(T.COMMISSION_REFUND, 0)),
        payment_fees=-total.get(T.PAYMENT_FEE, 0),
        refunds=-total.get(T.REFUND, 0),
        adjustments=total.get(T.ADJUSTMENT, 0),
        net_earned=sum(total.get(t, 0) for t in EARNING_TYPES),
        pending=grand_total - released_total,
        available=released_total,
        withdrawn=int(withdrawals.get(WithdrawalStatus.COMPLETED, 0)),
        withdrawals_in_progress=int(
            withdrawals.get(WithdrawalStatus.PENDING, 0) + withdrawals.get(WithdrawalStatus.PROCESSING, 0)
        ),
        funds_hold_hours=settings.FUNDS_HOLD_HOURS,
    )


# ======================================================================
# Détail par événement et historique
# ======================================================================

async def event_finances(
    db: AsyncSession, organizer_id: uuid.UUID, pagination: PaginationParams
) -> Page[EventFinanceOut]:
    amounts = {
        T.SALE: func.sum(case((LedgerEntry.type == T.SALE, LedgerEntry.amount), else_=0)),
        T.COMMISSION: func.sum(case((LedgerEntry.type.in_((T.COMMISSION, T.COMMISSION_REFUND)),
                                     LedgerEntry.amount), else_=0)),
        T.PAYMENT_FEE: func.sum(case((LedgerEntry.type == T.PAYMENT_FEE, LedgerEntry.amount), else_=0)),
        T.REFUND: func.sum(case((LedgerEntry.type == T.REFUND, LedgerEntry.amount), else_=0)),
    }
    query = (
        select(
            Event,
            amounts[T.SALE],
            amounts[T.COMMISSION],
            amounts[T.PAYMENT_FEE],
            amounts[T.REFUND],
            func.sum(LedgerEntry.amount),
        )
        .join(LedgerEntry, LedgerEntry.event_id == Event.id)
        .where(LedgerEntry.organizer_id == organizer_id)
        .group_by(Event.id)
        .order_by(Event.starts_at.desc(), Event.id)
    )
    rows, total = await paginate(db, query, pagination, scalars=False)

    event_ids = [row[0].id for row in rows]
    sold = dict(
        (
            await db.execute(
                select(Ticket.event_id, func.count(Ticket.id))
                .where(
                    Ticket.event_id.in_(event_ids),
                    Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)),
                    Ticket.price > 0,
                )
                .group_by(Ticket.event_id)
            )
        ).all()
    ) if event_ids else {}

    now = utcnow()
    items = []
    for event, sales, commission, fees, refunds, net in rows:
        available_at = event.ends_at + _hold()
        items.append(
            EventFinanceOut(
                event_id=event.id,
                title=event.title,
                starts_at=event.starts_at,
                ends_at=event.ends_at,
                tickets_sold=sold.get(event.id, 0),
                gross_sales=int(sales),
                commission=-int(commission),
                payment_fees=-int(fees),
                refunds=-int(refunds),
                net=int(net),
                funds_available_at=available_at,
                is_available=available_at <= now,
            )
        )
    return Page.build(items, total, pagination)


async def list_entries(
    db: AsyncSession,
    organizer_id: uuid.UUID,
    pagination: PaginationParams,
    *,
    type_: LedgerEntryType | None = None,
    event_id: uuid.UUID | None = None,
) -> Page[LedgerEntryOut]:
    query = select(LedgerEntry).where(LedgerEntry.organizer_id == organizer_id)
    if type_:
        query = query.where(LedgerEntry.type == type_)
    if event_id:
        query = query.where(LedgerEntry.event_id == event_id)
    entries, total = await paginate(
        db, query.order_by(LedgerEntry.created_at.desc(), LedgerEntry.id), pagination
    )
    return Page.build(
        [
            LedgerEntryOut(
                id=e.id,
                type=e.type,
                amount=e.amount,
                description=e.description,
                event_id=e.event_id,
                order_id=e.order_id,
                withdrawal_id=e.withdrawal_id,
                created_at=e.created_at,
            )
            for e in entries
        ],
        total,
        pagination,
    )


# ======================================================================
# Administration : ajustement manuel
# ======================================================================

async def admin_create_adjustment(db: AsyncSession, admin_id: uuid.UUID, data) -> LedgerEntryOut:  # noqa: ANN001
    """Correction motivée (crédit ou débit). Seule façon de corriger le grand livre."""
    from app.core.exceptions import BadRequestError
    from app.modules.organizers import service as organizers_service

    await organizers_service.get_organizer(db, data.organizer_id)
    if data.event_id:
        event_organizer = await db.scalar(select(Event.organizer_id).where(Event.id == data.event_id))
        if event_organizer != data.organizer_id:
            raise BadRequestError("Cet événement n'appartient pas à l'organisateur", code="invalid_event")

    entry = _entry(
        organizer_id=data.organizer_id,
        type_=T.ADJUSTMENT,
        amount=data.amount,
        event_id=data.event_id,
        created_by=admin_id,
        description=f"Ajustement : {data.description}",
    )
    db.add(entry)
    await db.commit()
    await db.refresh(entry)
    return LedgerEntryOut(
        id=entry.id,
        type=entry.type,
        amount=entry.amount,
        description=entry.description,
        event_id=entry.event_id,
        order_id=entry.order_id,
        withdrawal_id=entry.withdrawal_id,
        created_at=entry.created_at,
    )