"""
Logique du module payments.

- initiate_payment : crée (ou réutilise) la transaction chez le prestataire
- handle_webhook   : notification du prestataire → vérification de la signature,
                     dédoublonnage, puis confirmation ou échec de la commande,
                     le tout dans UNE transaction
- get_payment_status : suivi côté app après la page de paiement

Robustesse :
- Signature invalide : notification enregistrée (audit) puis rejetée (401).
- Notification déjà reçue : ignorée (contrainte unique prestataire + clé).
- Erreur pendant le traitement : tout est annulé, y compris l'enregistrement
  de la notification ; le prestataire renverra la notification et elle sera retraitée.
"""

import json
import uuid
from collections.abc import Mapping

from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
import logging
from datetime import timedelta
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import OrderStatus, PaymentStatus
from app.core.exceptions import BadRequestError, NotFoundError, UnauthorizedError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.utils import utcnow
from app.modules.events.models import Event
from app.modules.finance import ledger
from app.modules.notifications import service as notifications_service
from app.modules.payments.models import Payment, PaymentWebhookEvent
from app.modules.payments.providers.base import (
    InitiationRequest,
    InvalidWebhookError,
    PaymentOutcome,
    WebhookNotification,
)
from app.modules.payments.providers.registry import get_active_provider, get_provider
from app.modules.payments.schemas import PaymentAdminOut, PaymentInitOut, PaymentStatusOut
from app.modules.ticketing import order_service
from app.modules.ticketing.models import Order, OrderItem
from app.modules.users.models import User


logger = logging.getLogger("planshap.payments")
# ======================================================================
# Initialisation
# ======================================================================

async def _description(db: AsyncSession, order: Order) -> str:
    quantity = await db.scalar(
        select(func.coalesce(func.sum(OrderItem.quantity), 0)).where(OrderItem.order_id == order.id)
    )
    title = await db.scalar(select(Event.title).where(Event.id == order.event_id))
    return f"{quantity} billet(s) — {title}"[:200]


def _init_out(payment: Payment, order: Order) -> PaymentInitOut:
    return PaymentInitOut(
        payment_id=payment.id,
        order_id=order.id,
        order_reference=order.reference,
        provider=payment.provider,
        amount=payment.amount,
        currency=payment.currency,
        checkout_url=payment.checkout_url or "",
        order_expires_at=order.expires_at,
    )


async def initiate_payment(
    db: AsyncSession, user: User, order_id: uuid.UUID, api_base_url: str
) -> PaymentInitOut:
    order = await order_service.get_payable_order(db, user, order_id)
    provider = get_active_provider()

    # Une seule transaction active par commande : un second appui sur « Payer »
    # renvoie la même page de paiement au lieu d'ouvrir une seconde transaction.
    existing = await db.scalar(
        select(Payment).where(
            Payment.order_id == order.id,
            Payment.provider == provider.name,
            Payment.status == PaymentStatus.INITIATED,
        )
    )
    if existing and existing.checkout_url:
        return _init_out(existing, order)

    result = await provider.initiate(
        InitiationRequest(
            order_reference=order.reference,
            amount=order.subtotal,
            currency=order.currency,
            description=await _description(db, order),
            customer_name=order.buyer_name,
            customer_phone=order.buyer_phone,
            customer_email=order.buyer_email,
            return_url=f"{settings.PAYMENT_RETURN_URL}?order={order.id}",
            notify_url=(
                f"{api_base_url.rstrip('/')}{settings.API_V1_PREFIX}/webhooks/payments/{provider.name}"
            ),
            api_base_url=api_base_url,
        )
    )

    payment = Payment(
        order_id=order.id,
        provider=provider.name,
        external_reference=result.external_reference,
        amount=order.subtotal,
        currency=order.currency,
        status=PaymentStatus.INITIATED,
        checkout_url=result.checkout_url,
        provider_response=result.raw,
    )
    db.add(payment)
    await db.commit()
    await db.refresh(payment)
    return _init_out(payment, order)


# ======================================================================
# Application d'une notification (sans commit)
# ======================================================================

async def _apply_notification(db: AsyncSession, payment: Payment, notification: WebhookNotification) -> str:
    if notification.outcome == PaymentOutcome.PENDING:
        return "pending"

    if notification.outcome == PaymentOutcome.SUCCEEDED:
        if payment.status == PaymentStatus.SUCCEEDED:
            return "already_succeeded"
        payment.status = PaymentStatus.SUCCEEDED
        payment.fee_amount = max(notification.fee_amount, 0)
        payment.method = notification.method
        payment.completed_at = utcnow()
        payment.failure_reason = None

        order = await order_service.confirm_payment(db, payment.order_id, payment.fee_amount)
        if order_service.requires_refund(order):
            payment.failure_reason = order.failure_reason
            return "refund_required"

        # Grand livre : vente, commission, frais — dans la même transaction que la confirmation
        await ledger.record_sale(db, order)
        await notifications_service.notify_tickets_issued(db, order)
        return "succeeded"

    # Échec
    if payment.status != PaymentStatus.INITIATED:
        return "ignored"
    payment.status = PaymentStatus.FAILED
    payment.method = notification.method
    payment.failure_reason = (notification.failure_reason or "Paiement refusé")[:500]
    payment.completed_at = utcnow()

    # La commande n'échoue que si aucune autre transaction n'est en cours ou réussie
    other_alive = await db.scalar(
        select(Payment.id).where(
            Payment.order_id == payment.order_id,
            Payment.id != payment.id,
            Payment.status.in_((PaymentStatus.INITIATED, PaymentStatus.SUCCEEDED)),
        )
    )
    if not other_alive:
        order = await order_service.fail_payment(db, payment.order_id, payment.failure_reason)
        await notifications_service.notify_payment_failed(db, order)
    return "failed"

# ======================================================================
# Webhooks
# ======================================================================

async def handle_webhook(
    db: AsyncSession, provider_name: str, headers: Mapping[str, str], body: bytes
) -> str:
    provider = get_provider(provider_name)
    signature_valid = provider.verify_signature(headers, body)

    try:
        payload = json.loads(body or b"{}")
        if not isinstance(payload, dict):
            raise ValueError
    except ValueError as exc:
        raise BadRequestError("Notification illisible", code="invalid_webhook") from exc

    # Signature fausse : trace d'audit, puis rejet
    if not signature_valid:
        db.add(
            PaymentWebhookEvent(
                provider=provider.name,
                event_key=f"invalid-{uuid.uuid4().hex}",
                payload=payload,
                signature_valid=False,
                processing_error="Signature invalide",
            )
        )
        await db.commit()
        raise UnauthorizedError("Signature de notification invalide", code="invalid_signature")

    try:
        notification = provider.parse_notification(payload)
    except InvalidWebhookError as exc:
        raise BadRequestError(str(exc), code="invalid_webhook") from exc

    # Dédoublonnage : une notification déjà enregistrée n'est pas retraitée
    event_id = await db.scalar(
        insert(PaymentWebhookEvent)
        .values(
            id=uuid.uuid4(),
            provider=provider.name,
            event_key=notification.event_key,
            external_reference=notification.external_reference,
            payload=payload,
            signature_valid=True,
        )
        .on_conflict_do_nothing(index_elements=["provider", "event_key"])
        .returning(PaymentWebhookEvent.id)
    )
    if event_id is None:
        await db.rollback()
        return "duplicate"

    webhook_event = await db.get(PaymentWebhookEvent, event_id)
    payment = await db.scalar(
        select(Payment)
        .where(
            Payment.provider == provider.name,
            Payment.external_reference == notification.external_reference,
        )
        .with_for_update()
    )
    if payment is None:
        webhook_event.processing_error = "Référence de paiement inconnue"
        webhook_event.processed_at = utcnow()
        await db.commit()
        return "unknown_reference"

    try:
        result = await _apply_notification(db, payment, notification)
        webhook_event.processed_at = utcnow()
        await db.commit()
        return result
    except Exception:
        # Tout est annulé (notification comprise) : le prestataire la renverra
        await db.rollback()
        raise


# ======================================================================
# Suivi côté app
# ======================================================================

async def get_payment_status(db: AsyncSession, user: User, order_id: uuid.UUID) -> PaymentStatusOut:
    order = await db.scalar(select(Order).where(Order.id == order_id, Order.user_id == user.id))
    if order is None:
        raise NotFoundError("Commande introuvable")

    payment = await db.scalar(
        select(Payment).where(Payment.order_id == order.id).order_by(Payment.created_at.desc()).limit(1)
    )

    # Filet de sécurité : si le webhook tarde, on interroge le prestataire (si possible)
    if payment and payment.status == PaymentStatus.INITIATED:
        provider = get_provider(payment.provider)
        notification = await provider.fetch_status(payment.external_reference)
        if notification and notification.outcome != PaymentOutcome.PENDING:
            locked = await db.scalar(select(Payment).where(Payment.id == payment.id).with_for_update())
            await _apply_notification(db, locked, notification)
            await db.commit()
            await db.refresh(order)
            await db.refresh(payment)

    return PaymentStatusOut(
        order_id=order.id,
        order_reference=order.reference,
        order_status=order.status,
        payment_status=payment.status if payment else None,
        failure_reason=order.failure_reason or (payment.failure_reason if payment else None),
        refund_required=order_service.requires_refund(order),
    )


async def get_payment_by_reference(
    db: AsyncSession, provider_name: str, external_reference: str
) -> tuple[Payment, Order]:
    """Utilisé par la page de paiement simulée."""
    row = (
        await db.execute(
            select(Payment, Order)
            .join(Order, Order.id == Payment.order_id)
            .where(Payment.provider == provider_name, Payment.external_reference == external_reference)
        )
    ).first()
    if row is None:
        raise NotFoundError("Paiement introuvable")
    return row[0], row[1]


# ======================================================================
# Administration
# ======================================================================

async def admin_list_payments(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: PaymentStatus | None = None,
    provider: str | None = None,
    order_reference: str | None = None,
) -> Page[PaymentAdminOut]:
    query = select(Payment, Order.reference).join(Order, Order.id == Payment.order_id)
    if status:
        query = query.where(Payment.status == status)
    if provider:
        query = query.where(Payment.provider == provider)
    if order_reference:
        query = query.where(Order.reference == order_reference.strip().upper())

    rows, total = await paginate(
        db, query.order_by(Payment.created_at.desc(), Payment.id), pagination, scalars=False
    )
    items = [
        PaymentAdminOut(
            id=p.id,
            order_id=p.order_id,
            order_reference=reference,
            provider=p.provider,
            external_reference=p.external_reference,
            amount=p.amount,
            fee_amount=p.fee_amount,
            currency=p.currency,
            method=p.method,
            status=p.status,
            failure_reason=p.failure_reason,
            created_at=p.created_at,
            completed_at=p.completed_at,
        )
        for p, reference in rows
    ]
    return Page.build(items, total, pagination)



# ======================================================================
# Filet de sécurité : rapprochement des paiements restés en attente (worker)
# ======================================================================

async def reconcile_pending_payments(
    db: AsyncSession,
    *,
    older_than_minutes: int = 15,
    max_age_hours: int = 24,
    limit: int = 100,
) -> dict[str, int]:
    """
    Interroge le prestataire pour les transactions INITIATED restées sans nouvelles
    (webhook perdu). Le résultat suit le même chemin que le webhook : notification
    enregistrée (dédoublonnage par event_key), paiement verrouillé, _apply_notification.
    Un paiement en erreur n'interrompt pas le lot. Commit par paiement.
    """
    now = utcnow()
    rows = (
        await db.execute(
            select(Payment.id, Payment.provider, Payment.external_reference)
            .where(
                Payment.status == PaymentStatus.INITIATED,
                Payment.created_at < now - timedelta(minutes=older_than_minutes),
                Payment.created_at > now - timedelta(hours=max_age_hours),
            )
            .order_by(Payment.created_at)
            .limit(limit)
        )
    ).all()
    # Aucune transaction ouverte pendant les appels réseau au prestataire
    await db.rollback()

    counts: dict[str, int] = {}
    for payment_id, provider_name, external_reference in rows:
        try:
            result = await _reconcile_one(db, payment_id, provider_name, external_reference)
        except Exception:
            await db.rollback()
            logger.exception("Rapprochement du paiement %s impossible", payment_id)
            result = "error"
        counts[result] = counts.get(result, 0) + 1
    return counts


async def _reconcile_one(
    db: AsyncSession, payment_id: uuid.UUID, provider_name: str, external_reference: str
) -> str:
    provider = get_provider(provider_name)
    notification = await provider.fetch_status(external_reference)
    if notification is None or notification.outcome == PaymentOutcome.PENDING:
        return "pending"
    if notification.external_reference != external_reference:
        logger.warning("Rapprochement %s : référence renvoyée différente, ignoré", payment_id)
        return "mismatch"

    # Même dédoublonnage que le webhook : si la notification est déjà connue, rien à faire
    event_id = await db.scalar(
        insert(PaymentWebhookEvent)
        .values(
            id=uuid.uuid4(),
            provider=provider.name,
            event_key=notification.event_key,
            external_reference=external_reference,
            payload={
                "source": "polling",
                "outcome": notification.outcome.value,
                "method": notification.method,
                "fee_amount": notification.fee_amount,
            },
            signature_valid=True,  # réponse obtenue par notre propre appel authentifié
        )
        .on_conflict_do_nothing(index_elements=["provider", "event_key"])
        .returning(PaymentWebhookEvent.id)
    )
    if event_id is None:
        await db.rollback()
        return "duplicate"

    payment = await db.scalar(select(Payment).where(Payment.id == payment_id).with_for_update())
    webhook_event = await db.get(PaymentWebhookEvent, event_id)

    # Si le webhook est passé entre-temps, _apply_notification répond already_succeeded / ignored
    result = await _apply_notification(db, payment, notification)
    webhook_event.processed_at = utcnow()
    await db.commit()
    return result