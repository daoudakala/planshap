"""
Envoi des notifications push via Firebase Cloud Messaging (Android, iOS, Web).

Appelé UNIQUEMENT après validation de la transaction (voir service.py) :
un push ne part jamais pour une action annulée.

- Sans FIREBASE_CREDENTIALS_FILE : aucun envoi (les notifications restent
  visibles dans l'app) — suffisant pour le développement.
- TASKS_INLINE=true : envoi en tâche de fond dans le processus de l'API.
- Jetons refusés par Firebase (appli désinstallée…) : désactivés automatiquement.
"""

import asyncio
import json
import logging
import uuid
from dataclasses import dataclass, field
from functools import lru_cache

import firebase_admin
from firebase_admin import credentials, messaging
from firebase_admin import exceptions as firebase_exceptions
from sqlalchemy import select, update

from app.core.config import settings
from app.core.database import async_session_factory
from app.modules.notifications.models import DeviceToken

logger = logging.getLogger("planshap.push")

FCM_BATCH_SIZE = 500                     # limite Firebase par envoi groupé
_background_tasks: set[asyncio.Task] = set()


@dataclass(frozen=True)
class PushMessage:
    user_ids: list[uuid.UUID]
    title: str
    body: str
    data: dict = field(default_factory=dict)
    image_url: str | None = None


@lru_cache
def _firebase_app() -> firebase_admin.App | None:
    if not settings.FIREBASE_CREDENTIALS_FILE:
        logger.info("Firebase non configuré : notifications push désactivées")
        return None
    try:
        return firebase_admin.initialize_app(
            credentials.Certificate(settings.FIREBASE_CREDENTIALS_FILE), name="planshap"
        )
    except Exception:  # noqa: BLE001
        logger.exception("Initialisation Firebase impossible : notifications push désactivées")
        return None


def _is_dead_token(exc: Exception | None) -> bool:
    return isinstance(
        exc,
        (
            messaging.UnregisteredError,
            messaging.SenderIdMismatchError,
            firebase_exceptions.InvalidArgumentError,
        ),
    )


def _build(message: PushMessage, tokens: list[str]) -> messaging.MulticastMessage:
    # Firebase n'accepte que des chaînes dans « data »
    data = {k: v if isinstance(v, str) else json.dumps(v) for k, v in message.data.items()}
    return messaging.MulticastMessage(
        tokens=tokens,
        notification=messaging.Notification(
            title=message.title, body=message.body, image=message.image_url
        ),
        data=data,
        android=messaging.AndroidConfig(priority="high"),
        apns=messaging.APNSConfig(payload=messaging.APNSPayload(aps=messaging.Aps(sound="default"))),
    )


async def deliver(messages: list[PushMessage]) -> None:
    app = _firebase_app()
    if app is None or not messages:
        return

    async with async_session_factory() as db:
        dead_tokens: list[str] = []
        for message in messages:
            tokens = list(
                await db.scalars(
                    select(DeviceToken.token).where(
                        DeviceToken.user_id.in_(message.user_ids), DeviceToken.is_active.is_(True)
                    )
                )
            )
            for start in range(0, len(tokens), FCM_BATCH_SIZE):
                chunk = tokens[start:start + FCM_BATCH_SIZE]
                response = await asyncio.to_thread(
                    messaging.send_each_for_multicast, _build(message, chunk), app=app
                )
                dead_tokens.extend(
                    chunk[i] for i, r in enumerate(response.responses)
                    if not r.success and _is_dead_token(r.exception)
                )

        if dead_tokens:
            await db.execute(
                update(DeviceToken).where(DeviceToken.token.in_(dead_tokens)).values(is_active=False)
            )
            await db.commit()
            logger.info("%d jeton(s) d'appareil désactivé(s)", len(dead_tokens))


async def _safe_deliver(messages: list[PushMessage]) -> None:
    try:
        await deliver(messages)
    except Exception:  # noqa: BLE001
        logger.exception("Échec de l'envoi des notifications push")


def dispatch(messages: list[PushMessage]) -> None:
    """Lance l'envoi sans bloquer la requête (tâche de fond)."""
    if not messages or _firebase_app() is None:
        return
    try:
        loop = asyncio.get_running_loop()
    except RuntimeError:
        return  # hors boucle asynchrone (script) : pas de push
    task = loop.create_task(_safe_deliver(messages))
    _background_tasks.add(task)                       # garde une référence jusqu'à la fin
    task.add_done_callback(_background_tasks.discard)