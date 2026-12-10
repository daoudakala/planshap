"""Schémas du module notifications."""

import uuid
from datetime import datetime

from pydantic import BaseModel, Field

from app.core.enums import DevicePlatform, NotificationType


class NotificationOut(BaseModel):
    id: uuid.UUID
    type: NotificationType
    title: str                 # « Nouveau message de Restaurant Test »
    body: str
    image_url: str | None
    data: dict                 # navigation : {"screen": "event", "slug": "…"}
    is_read: bool
    created_at: datetime       # « 23 oct. 2026 à 14:01 »


class UnreadCountOut(BaseModel):
    unread: int                # badge de la cloche


class DeviceRegister(BaseModel):
    """Envoyé par l'app au démarrage et à chaque renouvellement du jeton Firebase."""
    token: str = Field(min_length=20, max_length=500)
    platform: DevicePlatform


class DeviceUnregister(BaseModel):
    """Envoyé à la déconnexion : l'appareil ne reçoit plus les notifications du compte."""
    token: str = Field(min_length=20, max_length=500)


class NotificationPreferencesOut(BaseModel):
    push_enabled: bool         # interrupteur général des notifications push
    new_events: bool
    nearby_events: bool
    event_reminders: bool
    event_updates: bool
    promotions: bool
    new_spaces: bool


class NotificationPreferencesUpdate(BaseModel):
    push_enabled: bool | None = None
    new_events: bool | None = None
    nearby_events: bool | None = None
    event_reminders: bool | None = None
    event_updates: bool | None = None
    promotions: bool | None = None
    new_spaces: bool | None = None