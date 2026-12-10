"""
Tables du module notifications (cahier des charges §30).

- notifications             : centre de notifications (écran « Notifications », badge de la cloche)
- device_tokens             : jetons Firebase des appareils (plusieurs par utilisateur)
- notification_preferences  : réglages de l'utilisateur, une colonne par catégorie réglable

Les notifications transactionnelles et professionnelles ignorent les préférences.
"""

import uuid
from datetime import datetime

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, String, Uuid, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import DevicePlatform, NotificationType, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Notification(UUIDMixin, Base):
    __tablename__ = "notifications"
    __table_args__ = (
        Index("ix_notifications_user_created", "user_id", "created_at"),
        # Compteur de non-lues (badge) : index partiel, très léger
        Index(
            "ix_notifications_user_unread",
            "user_id",
            postgresql_where="read_at IS NULL",
        ),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE")
    )
    type: Mapped[NotificationType] = mapped_column(pg_enum(NotificationType, "notification_type"))
    title: Mapped[str] = mapped_column(String(150))
    body: Mapped[str] = mapped_column(String(500))
    image_url: Mapped[str | None] = mapped_column(String(500))
    # Navigation dans l'app au toucher : {"screen": "event", "slug": "…"}
    data: Mapped[dict] = mapped_column(JSONB, default=dict, server_default="{}")

    read_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )


class DeviceToken(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "device_tokens"

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    # Un jeton appartient à un seul appareil ; s'il change de compte, il est réattribué
    token: Mapped[str] = mapped_column(String(500), unique=True)
    platform: Mapped[DevicePlatform] = mapped_column(pg_enum(DevicePlatform, "device_platform"))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    last_seen_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class NotificationPreference(TimestampMixin, Base):
    """Une ligne par utilisateur (créée au premier réglage ; absente = tout activé)."""

    __tablename__ = "notification_preferences"

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    push_enabled: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")

    new_events: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    nearby_events: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    event_reminders: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    event_updates: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    promotions: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    new_spaces: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")