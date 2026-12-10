"""
Centre de notifications de l'utilisateur connecté : /api/v1/me/notifications/...

  GET   /me/notifications                 liste (?unread_only=true)
  GET   /me/notifications/unread-count    badge de la cloche
  POST  /me/notifications/read-all        « Tout lire »
  POST  /me/notifications/{id}/read       marquer comme lue (au toucher)
  PUT   /me/notifications/devices         enregistrer l'appareil (jeton Firebase)
  POST  /me/notifications/devices/remove  à la déconnexion
  GET   /me/notifications/preferences
  PATCH /me/notifications/preferences
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.core.pagination import Page, Pagination
from app.modules.notifications import service
from app.modules.notifications.schemas import (
    DeviceRegister,
    DeviceUnregister,
    NotificationOut,
    NotificationPreferencesOut,
    NotificationPreferencesUpdate,
    UnreadCountOut,
)

router = APIRouter(prefix="/me/notifications", tags=["Notifications"])


@router.get("", response_model=Page[NotificationOut])
async def list_notifications(
    user: CurrentUser, db: DbSession, pagination: Pagination, unread_only: bool = False
) -> Page[NotificationOut]:
    return await service.list_notifications(db, user, pagination, unread_only=unread_only)


@router.get("/unread-count", response_model=UnreadCountOut)
async def unread_count(user: CurrentUser, db: DbSession) -> UnreadCountOut:
    return await service.unread_count(db, user)


@router.post("/read-all", response_model=UnreadCountOut)
async def mark_all_read(user: CurrentUser, db: DbSession) -> UnreadCountOut:
    return await service.mark_all_read(db, user)


@router.post("/{notification_id}/read", response_model=UnreadCountOut)
async def mark_read(notification_id: uuid.UUID, user: CurrentUser, db: DbSession) -> UnreadCountOut:
    """Renvoie le nouveau nombre de non-lues (mise à jour directe du badge)."""
    return await service.mark_read(db, user, notification_id)


# --- Appareils ---

@router.put("/devices", status_code=status.HTTP_204_NO_CONTENT)
async def register_device(data: DeviceRegister, user: CurrentUser, db: DbSession) -> None:
    await service.register_device(db, user, data)


@router.post("/devices/remove", status_code=status.HTTP_204_NO_CONTENT)
async def unregister_device(data: DeviceUnregister, user: CurrentUser, db: DbSession) -> None:
    await service.unregister_device(db, user, data.token)


# --- Préférences ---

@router.get("/preferences", response_model=NotificationPreferencesOut)
async def get_preferences(user: CurrentUser, db: DbSession) -> NotificationPreferencesOut:
    return await service.get_preferences(db, user)


@router.patch("/preferences", response_model=NotificationPreferencesOut)
async def update_preferences(
    data: NotificationPreferencesUpdate, user: CurrentUser, db: DbSession
) -> NotificationPreferencesOut:
    return await service.update_preferences(db, user, data)