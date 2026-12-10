"""Schémas du module payments."""

import uuid
from datetime import datetime

from pydantic import BaseModel

from app.core.enums import OrderStatus, PaymentStatus


class PaymentInitOut(BaseModel):
    """Réponse de « Payer » : l'app ouvre checkout_url (navigateur intégré)."""
    payment_id: uuid.UUID
    order_id: uuid.UUID
    order_reference: str
    provider: str
    amount: int
    currency: str
    checkout_url: str
    order_expires_at: datetime | None   # compte à rebours affiché pendant le paiement


class PaymentStatusOut(BaseModel):
    """Interrogé par l'app au retour de la page de paiement."""
    order_id: uuid.UUID
    order_reference: str
    order_status: OrderStatus
    payment_status: PaymentStatus | None
    failure_reason: str | None
    refund_required: bool               # paiement tardif sans places restantes


class PaymentAdminOut(BaseModel):
    id: uuid.UUID
    order_id: uuid.UUID
    order_reference: str
    provider: str
    external_reference: str
    amount: int
    fee_amount: int
    currency: str
    method: str | None
    status: PaymentStatus
    failure_reason: str | None
    created_at: datetime
    completed_at: datetime | None