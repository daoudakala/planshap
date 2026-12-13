"""
Tables du module events (cahier des charges §18).

- events                : l'événement (organisateur, lieu, période, affiche, statut)
- event_category_links  : catégories d'événements (Concerts, Soirées…)

Localisation DÉNORMALISÉE : ville/commune/quartier/coordonnées/adresse sont
toujours renseignées sur l'événement (copiées depuis le lieu PLAN SHAP, ou
saisies pour un lieu libre). Les filtres n'ont ainsi aucune jointure à faire.

price_from est tenu à jour par le module ticketing (catégories de billets).
"""

import uuid
from datetime import datetime

from geoalchemy2 import Geometry
from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
    Text,
    Uuid,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import EventStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Event(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "events"
    __table_args__ = (
        Index("ix_events_status_starts", "status", "starts_at"),
        Index(
            "ix_events_title_trgm",
            "title",
            postgresql_using="gin",
            postgresql_ops={"title": "gin_trgm_ops"},
        ),
        CheckConstraint("ends_at > starts_at", name="period_valid"),
        CheckConstraint("capacity IS NULL OR capacity > 0", name="capacity_positive"),
        CheckConstraint("price_from IS NULL OR price_from >= 0", name="price_positive"),
        CheckConstraint("min_age IS NULL OR min_age BETWEEN 1 AND 21", name="min_age_range"),
    )

    # --- Identité ---
    slug: Mapped[str] = mapped_column(String(180), unique=True, index=True)
    organizer_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("organizers.id", ondelete="RESTRICT"), index=True
    )
    title: Mapped[str] = mapped_column(String(150))
    description: Mapped[str | None] = mapped_column(Text)
    cover_url: Mapped[str | None] = mapped_column(String(500))   # affiche
    # Vidéo de présentation (MP4, 90 s max ; facultative, hors complétude)
    video_url: Mapped[str | None] = mapped_column(String(500))
    video_duration_seconds: Mapped[int | None] = mapped_column(SmallInteger)

    # --- Période (UTC) ---
    starts_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    ends_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))

    # --- Lieu : PLAN SHAP (space_id) ou libre ; localisation toujours copiée ici ---
    space_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="SET NULL"), index=True
    )
    venue_name: Mapped[str] = mapped_column(String(150))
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
    location = mapped_column(
        Geometry(geometry_type="POINT", srid=4326, spatial_index=True), nullable=True
    )

    # --- Accès ---
    capacity: Mapped[int | None] = mapped_column(Integer)          # jauge totale
    is_free: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    price_from: Mapped[int | None] = mapped_column(Integer)        # tenu à jour par ticketing
    min_age: Mapped[int | None] = mapped_column(SmallInteger)      # ex. 18 (soirée réservée aux majeurs)

    # --- Cycle de vie ---
    status: Mapped[EventStatus] = mapped_column(
        pg_enum(EventStatus, "event_status"),
        default=EventStatus.DRAFT,
        server_default=EventStatus.DRAFT.value,
    )
    rejection_reason: Mapped[str | None] = mapped_column(Text)
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    cancellation_reason: Mapped[str | None] = mapped_column(Text)
    cancelled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    featured_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), index=True)
    view_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")

    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )


class EventCategoryLink(Base):
    __tablename__ = "event_category_links"

    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="CASCADE"), primary_key=True
    )
    event_category_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("event_categories.id", ondelete="CASCADE"), primary_key=True, index=True
    )