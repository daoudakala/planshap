"""
Tables du module organizers (cahier des charges §6.3 et §39).

- organizers         : entité organisatrice (marque, contacts, infos légales, vérification)
- organizer_members  : équipe (propriétaire, gestionnaires, contrôleurs)

Un utilisateur peut appartenir à plusieurs organisateurs (ex. une agence),
et un établissement peut aussi être organisateur (« Organisé par Sky Lounge »).
"""

import uuid
from datetime import datetime

from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    SmallInteger,
    String,
    Text,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import OrganizerMemberRole, OrganizerStatus, VerificationLevel, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Organizer(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "organizers"
    __table_args__ = (
        CheckConstraint("verification_level BETWEEN 1 AND 4", name="verification_range"),
    )

    # --- Vitrine publique ---
    slug: Mapped[str] = mapped_column(String(160), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(150))
    description: Mapped[str | None] = mapped_column(Text)
    logo_url: Mapped[str | None] = mapped_column(String(500))
    city_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("cities.id", ondelete="SET NULL")
    )

    # --- Contacts ---
    phone: Mapped[str | None] = mapped_column(String(20))
    whatsapp: Mapped[str | None] = mapped_column(String(20))
    email: Mapped[str | None] = mapped_column(String(255))
    website: Mapped[str | None] = mapped_column(String(300))

    # --- Informations professionnelles (non publiques) ---
    legal_name: Mapped[str | None] = mapped_column(String(200))          # raison sociale / nom complet
    rccm: Mapped[str | None] = mapped_column(String(50))                 # registre du commerce
    tax_number: Mapped[str | None] = mapped_column(String(50))           # NCC (compte contribuable)

    # --- Vérification (§39) ---
    verification_level: Mapped[int] = mapped_column(
        SmallInteger,
        default=VerificationLevel.ACCOUNT_CREATED,
        server_default=str(int(VerificationLevel.ACCOUNT_CREATED)),
    )
    verification_note: Mapped[str | None] = mapped_column(String(500))
    verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    verified_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )

    # --- Statut ---
    status: Mapped[OrganizerStatus] = mapped_column(
        pg_enum(OrganizerStatus, "organizer_status"),
        default=OrganizerStatus.ACTIVE,
        server_default=OrganizerStatus.ACTIVE.value,
    )
    suspension_reason: Mapped[str | None] = mapped_column(String(500))

    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )

    @property
    def can_sell_tickets(self) -> bool:
        return (
            self.status == OrganizerStatus.ACTIVE
            and self.verification_level >= VerificationLevel.SALES_ENABLED
        )


class OrganizerMember(UUIDMixin, Base):
    __tablename__ = "organizer_members"
    __table_args__ = (
        UniqueConstraint("organizer_id", "user_id", name="uq_organizer_members_org_user"),
    )

    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="CASCADE"), index=True
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    role: Mapped[OrganizerMemberRole] = mapped_column(
        pg_enum(OrganizerMemberRole, "organizer_member_role")
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )