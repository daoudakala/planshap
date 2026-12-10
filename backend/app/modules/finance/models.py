"""
Tables du module finance (cahier des charges §23 à §26).

- commission_rules : règles de commission (jamais codées en dur, §24)
- ledger_entries   : GRAND LIVRE — une écriture par mouvement d'argent,
                     montant signé du point de vue de l'organisateur.
                     Jamais modifiée ni supprimée : on corrige par une nouvelle écriture.
- payout_methods   : moyens de retrait de l'organisateur (vérifiés par l'admin)
- withdrawals      : demandes de retrait (historique auditable, §26)

Le solde d'un organisateur n'est stocké nulle part : il se CALCULE
toujours à partir du grand livre.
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
    String,
    Text,
    Uuid,
    func,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import (
    LedgerEntryType,
    PayoutMethodStatus,
    PayoutMethodType,
    WithdrawalStatus,
    pg_enum,
)
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class CommissionRule(UUIDMixin, TimestampMixin, Base):
    """
    Portée déduite des colonnes renseignées :
      event_id      → règle de l'événement   (prioritaire)
      organizer_id  → règle de l'organisateur
      aucun         → règle globale
    """

    __tablename__ = "commission_rules"
    __table_args__ = (
        CheckConstraint("percent >= 0 AND percent <= 50", name="percent_range"),
        CheckConstraint("fixed_per_ticket >= 0", name="fixed_positive"),
        CheckConstraint("NOT (organizer_id IS NOT NULL AND event_id IS NOT NULL)", name="single_scope"),
        CheckConstraint(
            "valid_until IS NULL OR valid_from IS NULL OR valid_until > valid_from",
            name="validity_period",
        ),
    )

    organizer_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="CASCADE"), index=True
    )
    event_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="CASCADE"), index=True
    )

    percent: Mapped[Decimal] = mapped_column(Numeric(5, 2))            # ex. 5.00 = 5 %
    fixed_per_ticket: Mapped[int] = mapped_column(Integer, default=0, server_default="0")  # FCFA

    valid_from: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    valid_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")

    label: Mapped[str | None] = mapped_column(String(200))
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )


class LedgerEntry(UUIDMixin, Base):
    __tablename__ = "ledger_entries"
    __table_args__ = (
        Index("ix_ledger_entries_organizer_created", "organizer_id", "created_at"),
        Index("ix_ledger_entries_event", "event_id"),
        Index("ix_ledger_entries_order", "order_id"),
        CheckConstraint("amount <> 0", name="amount_not_zero"),
        # Le signe dépend du type : une erreur de signe est refusée par la base
        CheckConstraint(
            "(type IN ('sale', 'commission_refund', 'withdrawal_reversal') AND amount > 0)"
            " OR (type IN ('commission', 'payment_fee', 'refund', 'withdrawal') AND amount < 0)"
            " OR type = 'adjustment'",
            name="amount_sign",
        ),
    )

    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="RESTRICT")
    )
    type: Mapped[LedgerEntryType] = mapped_column(pg_enum(LedgerEntryType, "ledger_entry_type"))
    amount: Mapped[int] = mapped_column(Integer)          # FCFA, signé

    # Rattachements (selon le type)
    event_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="RESTRICT")
    )
    order_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("orders.id", ondelete="RESTRICT")
    )
    withdrawal_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("withdrawals.id", ondelete="RESTRICT"), index=True
    )

    description: Mapped[str] = mapped_column(String(300))
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )


class PayoutMethod(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "payout_methods"
    __table_args__ = (
        CheckConstraint(
            "(type = 'mobile_money' AND phone IS NOT NULL)"
            " OR (type = 'bank_transfer' AND account_number IS NOT NULL)",
            name="details_required",
        ),
    )

    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="CASCADE"), index=True
    )
    type: Mapped[PayoutMethodType] = mapped_column(pg_enum(PayoutMethodType, "payout_method_type"))
    provider_name: Mapped[str] = mapped_column(String(80))      # Orange Money, Wave, nom de la banque…
    account_holder: Mapped[str] = mapped_column(String(150))    # titulaire
    phone: Mapped[str | None] = mapped_column(String(20))       # Mobile Money
    account_number: Mapped[str | None] = mapped_column(String(50))  # RIB / IBAN (virement)

    status: Mapped[PayoutMethodStatus] = mapped_column(
        pg_enum(PayoutMethodStatus, "payout_method_status"),
        default=PayoutMethodStatus.PENDING_VERIFICATION,
        server_default=PayoutMethodStatus.PENDING_VERIFICATION.value,
    )
    is_default: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    verified_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )


class Withdrawal(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "withdrawals"
    __table_args__ = (
        Index("ix_withdrawals_organizer_created", "organizer_id", "created_at"),
        Index("ix_withdrawals_status_created", "status", "created_at"),
        CheckConstraint("amount > 0", name="amount_positive"),
    )

    reference: Mapped[str] = mapped_column(String(30), unique=True, index=True)   # RET-2026-XXXXXX
    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="RESTRICT")
    )
    payout_method_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("payout_methods.id", ondelete="RESTRICT")
    )
    # Copie du moyen de retrait au moment de la demande (audit, même s'il change ensuite)
    payout_snapshot: Mapped[dict] = mapped_column(JSONB)

    amount: Mapped[int] = mapped_column(Integer)
    status: Mapped[WithdrawalStatus] = mapped_column(
        pg_enum(WithdrawalStatus, "withdrawal_status"),
        default=WithdrawalStatus.PENDING,
        server_default=WithdrawalStatus.PENDING.value,
    )

    requested_by: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="RESTRICT")
    )
    processed_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    external_reference: Mapped[str | None] = mapped_column(String(100))   # référence du virement / transfert
    failure_reason: Mapped[str | None] = mapped_column(Text)
    note: Mapped[str | None] = mapped_column(String(500))

    processing_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))   # échoué / annulé