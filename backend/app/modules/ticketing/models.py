"""
Tables du module ticketing (cahier des charges §19 à §21).

- ticket_types : catégories de billets d'un événement (Standard, VIP…)
- orders       : commandes (montants FIGÉS au moment de l'achat)
- order_items  : lignes de commande (catégorie, quantité, prix unitaire figé)
- tickets      : billets émis (code unique, statut, utilisation)

Stock : sold_count + reserved_count <= quantity, garanti par contrainte ET
par verrou de ligne (SELECT … FOR UPDATE) lors de la réservation.

Montants (FCFA, entiers) :
  subtotal = ce que l'acheteur paie
  subtotal = commission_amount + payment_fee_amount + net_amount (net organisateur)
"""

import uuid
from datetime import datetime
from decimal import Decimal

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    SmallInteger,
    String,
    Text,
    UniqueConstraint,
    Uuid,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import OrderStatus, TicketStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class TicketType(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "ticket_types"
    __table_args__ = (
        CheckConstraint("price >= 0", name="price_positive"),
        CheckConstraint("quantity > 0", name="quantity_positive"),
        CheckConstraint("sold_count >= 0 AND reserved_count >= 0", name="counters_positive"),
        CheckConstraint("sold_count + reserved_count <= quantity", name="stock_not_exceeded"),
        CheckConstraint("max_per_order BETWEEN 1 AND 50", name="max_per_order_range"),
        CheckConstraint(
            "sales_end_at IS NULL OR sales_start_at IS NULL OR sales_end_at > sales_start_at",
            name="sales_period_valid",
        ),
    )

    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="CASCADE"), index=True
    )
    name: Mapped[str] = mapped_column(String(80))                 # Standard, VIP, Early bird…
    description: Mapped[str | None] = mapped_column(String(500))
    price: Mapped[int] = mapped_column(Integer)                   # FCFA ; 0 = gratuit sur inscription

    quantity: Mapped[int] = mapped_column(Integer)
    sold_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    reserved_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")

    sales_start_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    sales_end_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    max_per_order: Mapped[int] = mapped_column(SmallInteger, default=10, server_default="10")
    requires_attendee_name: Mapped[bool] = mapped_column(
        Boolean, default=False, server_default="false"
    )

    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")

    @property
    def available(self) -> int:
        return max(self.quantity - self.sold_count - self.reserved_count, 0)


class Order(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "orders"
    __table_args__ = (
        UniqueConstraint("user_id", "idempotency_key", name="uq_orders_user_idempotency"),
        Index("ix_orders_status_expires", "status", "expires_at"),
        Index("ix_orders_event_status", "event_id", "status"),
        CheckConstraint(
            "subtotal = commission_amount + payment_fee_amount + net_amount",
            name="amounts_balanced",
        ),
        CheckConstraint("subtotal >= 0 AND net_amount >= 0", name="amounts_positive"),
    )

    reference: Mapped[str] = mapped_column(String(30), unique=True, index=True)  # CMD-2026-XXXXXX
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="RESTRICT"), index=True
    )
    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="RESTRICT")
    )
    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="RESTRICT"), index=True
    )

    status: Mapped[OrderStatus] = mapped_column(
        pg_enum(OrderStatus, "order_status"),
        default=OrderStatus.PENDING,
        server_default=OrderStatus.PENDING.value,
    )

    # --- Montants figés (FCFA) ---
    subtotal: Mapped[int] = mapped_column(Integer)
    commission_amount: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    payment_fee_amount: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    net_amount: Mapped[int] = mapped_column(Integer)
    currency: Mapped[str] = mapped_column(String(3), default="XOF", server_default="XOF")

    # --- Règle de commission appliquée (copie pour l'audit) ---
    commission_percent: Mapped[Decimal] = mapped_column(Numeric(5, 2), default=0, server_default="0")
    commission_fixed: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    commission_rule_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)

    # --- Acheteur (copie au moment de l'achat) ---
    buyer_name: Mapped[str] = mapped_column(String(150))
    buyer_phone: Mapped[str] = mapped_column(String(20))
    buyer_email: Mapped[str | None] = mapped_column(String(255))

    # --- Cycle de vie ---
    idempotency_key: Mapped[str] = mapped_column(String(64))
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    paid_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    cancelled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    refunded_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    failure_reason: Mapped[str | None] = mapped_column(String(500))


class OrderItem(UUIDMixin, Base):
    __tablename__ = "order_items"
    __table_args__ = (
        CheckConstraint("quantity > 0", name="quantity_positive"),
        CheckConstraint("unit_price >= 0", name="unit_price_positive"),
    )

    order_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("orders.id", ondelete="CASCADE"), index=True
    )
    ticket_type_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("ticket_types.id", ondelete="RESTRICT")
    )
    ticket_type_name: Mapped[str] = mapped_column(String(80))     # copie (la catégorie peut être renommée)
    quantity: Mapped[int] = mapped_column(Integer)
    unit_price: Mapped[int] = mapped_column(Integer)              # prix figé
    # Noms des participants, un par billet (si la catégorie l'exige)
    attendee_names: Mapped[list[str] | None] = mapped_column(JSONB)


class Ticket(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "tickets"
    __table_args__ = (
        Index("ix_tickets_event_status", "event_id", "status"),
        Index("ix_tickets_owner_created", "owner_id", "created_at"),
    )

    code: Mapped[str] = mapped_column(String(20), unique=True, index=True)   # PSH-2026-X7A93K
    order_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("orders.id", ondelete="RESTRICT"), index=True
    )
    order_item_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("order_items.id", ondelete="RESTRICT")
    )
    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="RESTRICT")
    )
    ticket_type_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("ticket_types.id", ondelete="RESTRICT")
    )
    owner_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="RESTRICT")
    )

    attendee_name: Mapped[str | None] = mapped_column(String(150))
    price: Mapped[int] = mapped_column(Integer)                    # prix payé pour ce billet

    status: Mapped[TicketStatus] = mapped_column(
        pg_enum(TicketStatus, "ticket_status"),
        default=TicketStatus.VALID,
        server_default=TicketStatus.VALID.value,
    )
    # Incrémenté pour invalider un QR déjà diffusé (réémission du billet)
    qr_version: Mapped[int] = mapped_column(SmallInteger, default=1, server_default="1")

    used_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    used_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    cancelled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status_reason: Mapped[str | None] = mapped_column(Text)