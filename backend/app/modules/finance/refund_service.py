"""
Remboursements (événement annulé, paiement tardif sans place, geste commercial).

Une commande remboursée :
  1. remboursement chez le prestataire (ou confirmation d'un remboursement manuel) ;
  2. billets → « refunded », places remises en vente ;
  3. grand livre : refund (-), commission_refund (+) selon REFUND_RETURNS_COMMISSION ;
  4. paiement → « refunded ».
Tout dans une transaction PAR COMMANDE : l'échec d'une commande n'empêche pas
les autres d'être remboursées (refund_event renvoie la liste des échecs).

Paiement tardif sans place : l'organisateur n'a jamais été crédité → aucune
écriture au grand livre, seulement le remboursement de l'acheteur.
"""

import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, OrderStatus, PaymentStatus
from app.core.exceptions import AppError, BusinessRuleError, NotFoundError
from app.core.utils import utcnow
from app.modules.events import service as events_service
from app.modules.finance import ledger
from app.modules.notifications import service as notifications_service
from app.modules.finance.schemas import EventRefundOut, RefundOut
from app.modules.payments.models import Payment
from app.modules.payments.providers.registry import get_provider
from app.modules.ticketing import order_service
from app.modules.ticketing.models import Order
from app.modules.users.models import User


async def _refund_at_provider(payment: Payment, amount: int, reason: str, manual: bool) -> str | None:
    if manual:
        return "MANUEL"
    result = await get_provider(payment.provider).refund(payment.external_reference, amount, reason)
    if not result.success:
        raise BusinessRuleError(
            f"Remboursement refusé par le prestataire : {result.failure_reason}. "
            "Remboursez l'acheteur manuellement puis confirmez avec « manual »: true.",
            code="provider_refund_failed",
        )
    return result.refund_reference


async def refund_order(
    db: AsyncSession, admin: User, order_id: uuid.UUID, reason: str, manual: bool = False
) -> RefundOut:
    order = await db.scalar(select(Order).where(Order.id == order_id).with_for_update())
    if order is None:
        raise NotFoundError("Commande introuvable")
    if order.status == OrderStatus.REFUNDED:
        raise BusinessRuleError("Commande déjà remboursée", code="already_refunded")

    late_payment = order_service.requires_refund(order)
    if order.status != OrderStatus.PAID and not late_payment:
        raise BusinessRuleError("Seule une commande payée peut être remboursée", code="invalid_status")
    if order.subtotal <= 0:
        raise BusinessRuleError("Commande gratuite : rien à rembourser", code="free_order")
    if not late_payment and await order_service.has_used_tickets(db, order.id):
        raise BusinessRuleError(
            "Un billet de cette commande a déjà été utilisé à l'entrée", code="ticket_used"
        )

    payment = await db.scalar(
        select(Payment)
        .where(Payment.order_id == order.id, Payment.status == PaymentStatus.SUCCEEDED)
        .with_for_update()
    )
    if payment is None:
        raise BusinessRuleError("Aucun paiement encaissé pour cette commande", code="no_payment")

    provider_reference = await _refund_at_provider(payment, order.subtotal, reason, manual)

    tickets_refunded = 0
    if late_payment:
        # Jamais crédité à l'organisateur : pas d'écriture au grand livre
        order.status = OrderStatus.REFUNDED
        order.refunded_at = utcnow()
        order.failure_reason = f"Paiement tardif remboursé ({reason})"[:500]
    else:
        tickets_refunded = await order_service.mark_refunded(db, order, reason)
        await ledger.record_refund(db, order, admin.id)

    payment.status = PaymentStatus.REFUNDED
    payment.failure_reason = f"Remboursé : {reason} (réf. {provider_reference})"[:500]
    await notifications_service.notify_order_refunded(db, order)
    
    await db.commit()
    return RefundOut(
        order_id=order.id,
        order_reference=order.reference,
        refunded_amount=order.subtotal,
        tickets_refunded=tickets_refunded,
        provider_reference=provider_reference,
    )


async def refund_event(db: AsyncSession, admin: User, event_id: uuid.UUID, reason: str) -> EventRefundOut:
    """Rembourse toutes les commandes payées d'un événement ANNULÉ, une par une."""
    event = await events_service.get_event(db, event_id)
    if event.status != EventStatus.CANCELLED:
        raise BusinessRuleError(
            "Annulez d'abord l'événement avant de rembourser ses billets", code="event_not_cancelled"
        )

    order_ids = list(
        await db.scalars(
            select(Order.id).where(
                Order.event_id == event_id,
                Order.status == OrderStatus.PAID,
                Order.subtotal > 0,
            )
        )
    )

    refunded, total, failures = 0, 0, []
    for order_id in order_ids:
        try:
            result = await refund_order(db, admin, order_id, reason)
            refunded += 1
            total += result.refunded_amount
        except AppError as exc:
            await db.rollback()
            reference = await db.scalar(select(Order.reference).where(Order.id == order_id))
            failures.append(f"{reference} : {exc.message}")

    return EventRefundOut(
        event_id=event_id,
        orders_refunded=refunded,
        total_refunded=total,
        failures=failures,
    )