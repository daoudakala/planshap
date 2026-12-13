"""
Tables du module spaces (cahier des charges §15 « Fiche espace ») :

- spaces               : la fiche (identité, localisation, contacts, prix, note, statut)
- space_media          : galerie photos
- space_opening_hours  : créneaux d'ouverture (plusieurs possibles par jour)
- space_services       : services / équipements (référence catalog.services)
- space_managers       : utilisateurs qui gèrent la fiche

Pas de relationship() : requêtes explicites dans le service (async).
"""

import uuid
from datetime import datetime, time
from decimal import Decimal

from geoalchemy2 import Geometry
from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    SmallInteger,
    String,
    Text,
    Time,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import PriceLevel, SpaceManagerRole, SpaceStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Space(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "spaces"
    __table_args__ = (
        # Recherche approximative par nom (extension pg_trgm)
        Index(
            "ix_spaces_name_trgm",
            "name",
            postgresql_using="gin",
            postgresql_ops={"name": "gin_trgm_ops"},
        ),
        Index("ix_spaces_status_category", "status", "category_id"),
        CheckConstraint("rating_avg >= 0 AND rating_avg <= 5", name="rating_range"),
        CheckConstraint("price_indicative IS NULL OR price_indicative >= 0", name="price_positive"),
    )

    # --- Identité ---
    slug: Mapped[str] = mapped_column(String(160), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(150))
    category_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("categories.id", ondelete="RESTRICT"), index=True
    )
    space_type_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("space_types.id", ondelete="SET NULL"), index=True
    )
    description: Mapped[str | None] = mapped_column(Text)
    logo_url: Mapped[str | None] = mapped_column(String(500))
    cover_url: Mapped[str | None] = mapped_column(String(500))
    # Vidéo de présentation (MP4, 90 s max ; facultative, hors complétude)
    video_url: Mapped[str | None] = mapped_column(String(500))
    video_duration_seconds: Mapped[int | None] = mapped_column(SmallInteger)

    # --- Localisation ---
    address: Mapped[str | None] = mapped_column(String(255))
    city_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("cities.id", ondelete="RESTRICT"), index=True
    )
    commune_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("communes.id", ondelete="SET NULL"), index=True
    )
    neighborhood_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("neighborhoods.id", ondelete="SET NULL"), index=True
    )
    # Obligatoire pour publier (itinéraire « Y aller », « Près de vous »)
    location = mapped_column(
        Geometry(geometry_type="POINT", srid=4326, spatial_index=True), nullable=True
    )

    # --- Contacts ---
    phone: Mapped[str | None] = mapped_column(String(20))
    whatsapp: Mapped[str | None] = mapped_column(String(20))
    website: Mapped[str | None] = mapped_column(String(300))

    # --- Prix ---
    price_level: Mapped[PriceLevel | None] = mapped_column(pg_enum(PriceLevel, "price_level"))
    price_indicative: Mapped[int | None] = mapped_column(Integer)  # FCFA, ex. prix moyen d'un repas

    # --- Indicateurs (mis à jour par reviews et stats, jamais par l'établissement) ---
    rating_avg: Mapped[Decimal] = mapped_column(Numeric(2, 1), default=0, server_default="0")
    rating_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    view_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")

    # --- Cycle de vie ---
    status: Mapped[SpaceStatus] = mapped_column(
        pg_enum(SpaceStatus, "space_status"),
        default=SpaceStatus.DRAFT,
        server_default=SpaceStatus.DRAFT.value,
        index=True,
    )
    rejection_reason: Mapped[str | None] = mapped_column(Text)
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    # Mise en avant payante (modèle économique §28) : active tant que featured_until > maintenant
    featured_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), index=True)

    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )


class SpaceMedia(UUIDMixin, Base):
    __tablename__ = "space_media"

    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE"), index=True
    )
    url: Mapped[str] = mapped_column(String(500))
    caption: Mapped[str | None] = mapped_column(String(200))
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )


class SpaceOpeningHours(UUIDMixin, Base):
    """
    Un créneau = un jour + ouverture + fermeture.
    - Plusieurs créneaux possibles par jour (midi et soir).
    - closes_at <= opens_at : le créneau se termine le lendemain (« 9h–00h », « 22h–04h »).
    - opens_at == closes_at : ouvert 24h/24 ce jour-là.
    - Jour sans créneau : fermé.
    """

    __tablename__ = "space_opening_hours"
    __table_args__ = (
        CheckConstraint("day_of_week BETWEEN 0 AND 6", name="day_range"),
    )

    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE"), index=True
    )
    day_of_week: Mapped[int] = mapped_column(SmallInteger)  # 0 = lundi … 6 = dimanche
    opens_at: Mapped[time] = mapped_column(Time)
    closes_at: Mapped[time] = mapped_column(Time)


class SpaceService(Base):
    __tablename__ = "space_services"

    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE"), primary_key=True
    )
    service_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("services.id", ondelete="CASCADE"), primary_key=True
    )


class SpaceManager(UUIDMixin, Base):
    __tablename__ = "space_managers"
    __table_args__ = (
        UniqueConstraint("space_id", "user_id", name="uq_space_managers_space_user"),
    )

    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE"), index=True
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    role: Mapped[SpaceManagerRole] = mapped_column(
        pg_enum(SpaceManagerRole, "space_manager_role"),
        default=SpaceManagerRole.OWNER,
        server_default=SpaceManagerRole.OWNER.value,
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )