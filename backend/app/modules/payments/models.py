"""
Tables du module payments (cahier des charges §25).

PLAN SHAP ne détient pas les fonds : un prestataire agréé (BCEAO) encaisse.
On conserve la trace de chaque tentative et de chaque notification reçue.

- payments                : une tentative de paiement pour une commande
- payment_webhook_events  : notifications du prestataire, dédoublonnées
                            (un même webhook reçu deux fois n'est traité qu'une fois)
"""

import uuid
from datetime import datetime

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    String,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import PaymentStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Payment(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "payments"
    __table_args__ = (
        UniqueConstraint("provider", "external_reference", name="uq_payments_provider_reference"),
        Index("ix_payments_order_status", "order_id", "status"),
        CheckConstraint("amount > 0", name="amount_positive"),
        CheckConstraint("fee_amount >= 0", name="fee_positive"),
    )

    order_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("orders.id", ondelete="RESTRICT")
    )
    provider: Mapped[str] = mapped_column(String(30))                  # mock, (prestataire retenu)
    external_reference: Mapped[str] = mapped_column(String(100))       # identifiant chez le prestataire
    amount: Mapped[int] = mapped_column(Integer)                       # FCFA
    currency: Mapped[str] = mapped_column(String(3), default="XOF", server_default="XOF")
    fee_amount: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    method: Mapped[str | None] = mapped_column(String(30))             # orange_money, mtn, wave, card…

    status: Mapped[PaymentStatus] = mapped_column(
        pg_enum(PaymentStatus, "payment_status"),
        default=PaymentStatus.INITIATED,
        server_default=PaymentStatus.INITIATED.value,
    )
    checkout_url: Mapped[str | None] = mapped_column(String(1000))     # page de paiement du prestataire
    failure_reason: Mapped[str | None] = mapped_column(String(500))
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    # Réponse brute du prestataire à l'initialisation (audit / support)
    provider_response: Mapped[dict | None] = mapped_column(JSONB)


class PaymentWebhookEvent(UUIDMixin, Base):
    __tablename__ = "payment_webhook_events"
    __table_args__ = (
        UniqueConstraint("provider", "event_key", name="uq_payment_webhooks_provider_key"),
    )

    provider: Mapped[str] = mapped_column(String(30))
    event_key: Mapped[str] = mapped_column(String(150))       # identifiant unique de la notification
    external_reference: Mapped[str | None] = mapped_column(String(100), index=True)
    payload: Mapped[dict] = mapped_column(JSONB)
    signature_valid: Mapped[bool] = mapped_column(Boolean)
    processed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    processing_error: Mapped[str | None] = mapped_column(String(500))
    received_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )