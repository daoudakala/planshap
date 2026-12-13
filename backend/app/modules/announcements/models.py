"""
Tables du module announcements (cahier des charges §17).

Une annonce est une publication légère d'un établissement (promo, happy hour,
soirée…), sans billetterie. Les événements avec billets sont dans le module events.

- announcements                  : l'annonce
- announcement_category_links    : catégories d'événements liées (chips Concerts, Soirées…)

Localisation : celle du lieu (spaces) ; les filtres ville/commune/quartier/distance
passent par une jointure sur spaces.
Expiration : calculée à la lecture (date de fin passée), sans tâche planifiée.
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
    SmallInteger,
    String,
    Text,
    Uuid,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import AnnouncementStatus, AnnouncementType, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Announcement(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "announcements"
    __table_args__ = (
        Index("ix_announcements_status_starts", "status", "starts_at"),
        Index(
            "ix_announcements_title_trgm",
            "title",
            postgresql_using="gin",
            postgresql_ops={"title": "gin_trgm_ops"},
        ),
        CheckConstraint("ends_at IS NULL OR ends_at > starts_at", name="period_valid"),
        CheckConstraint("price_from IS NULL OR price_from >= 0", name="price_positive"),
        CheckConstraint("NOT (is_free AND price_from IS NOT NULL)", name="free_has_no_price"),
    )

    slug: Mapped[str] = mapped_column(String(180), unique=True, index=True)
    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="RESTRICT"), index=True
    )

    title: Mapped[str] = mapped_column(String(150))
    type: Mapped[AnnouncementType] = mapped_column(
        pg_enum(AnnouncementType, "announcement_type"), index=True
    )
    description: Mapped[str | None] = mapped_column(Text)
    image_url: Mapped[str | None] = mapped_column(String(500))
    # Vidéo de présentation (MP4, 90 s max ; facultative, hors complétude)
    video_url: Mapped[str | None] = mapped_column(String(500))
    video_duration_seconds: Mapped[int | None] = mapped_column(SmallInteger)

    # Période (UTC). La date de fin est obligatoire à la création (schemas).
    starts_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    ends_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    # Prix : « Gratuit » ou « À partir de X FCFA » (ou non renseigné)
    is_free: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    price_from: Mapped[int | None] = mapped_column(Integer)

    status: Mapped[AnnouncementStatus] = mapped_column(
        pg_enum(AnnouncementStatus, "announcement_status"),
        default=AnnouncementStatus.DRAFT,
        server_default=AnnouncementStatus.DRAFT.value,
    )
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    removed_reason: Mapped[str | None] = mapped_column(String(500))

    # « Annonces à la une » (mise en avant payante)
    featured_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), index=True)
    view_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")

    created_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )


class AnnouncementCategoryLink(Base):
    __tablename__ = "announcement_category_links"

    announcement_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("announcements.id", ondelete="CASCADE"), primary_key=True
    )
    event_category_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("event_categories.id", ondelete="CASCADE"), primary_key=True, index=True
    )