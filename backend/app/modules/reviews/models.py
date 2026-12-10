"""
Tables du module reviews (cahier des charges §16 « Système d'avis ») :

- reviews        : un avis (note 1–5 + commentaire) par utilisateur et par lieu
- review_reports : signalements, un par utilisateur et par avis

Un avis supprimé par son auteur est effacé (droit de l'utilisateur sur son contenu).
Un avis modéré n'est jamais effacé : il passe en statut « hidden ».
"""

import uuid
from datetime import datetime

from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
    Text,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import ReportReason, ReportStatus, ReviewStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Review(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "reviews"
    __table_args__ = (
        UniqueConstraint("user_id", "space_id", name="uq_reviews_user_space"),
        CheckConstraint("rating BETWEEN 1 AND 5", name="rating_range"),
        Index("ix_reviews_space_status_created", "space_id", "status", "created_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE")
    )
    rating: Mapped[int] = mapped_column(SmallInteger)
    comment: Mapped[str | None] = mapped_column(Text)

    status: Mapped[ReviewStatus] = mapped_column(
        pg_enum(ReviewStatus, "review_status"),
        default=ReviewStatus.PUBLISHED,
        server_default=ReviewStatus.PUBLISHED.value,
    )
    # Nombre de signalements encore ouverts (masquage automatique au seuil)
    open_report_count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    hidden_reason: Mapped[str | None] = mapped_column(String(500))
    hidden_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class ReviewReport(UUIDMixin, Base):
    __tablename__ = "review_reports"
    __table_args__ = (
        UniqueConstraint("review_id", "reporter_id", name="uq_review_reports_review_reporter"),
        Index("ix_review_reports_status_created", "status", "created_at"),
    )

    review_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("reviews.id", ondelete="CASCADE"), index=True
    )
    reporter_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE")
    )
    reason: Mapped[ReportReason] = mapped_column(pg_enum(ReportReason, "report_reason"))
    comment: Mapped[str | None] = mapped_column(String(500))

    status: Mapped[ReportStatus] = mapped_column(
        pg_enum(ReportStatus, "report_status"),
        default=ReportStatus.OPEN,
        server_default=ReportStatus.OPEN.value,
    )
    resolved_by: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    resolved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )