"""
Tâches périodiques PLAN SHAP.

Aucune logique métier ici : chaque tâche ouvre sa propre session et appelle un service.
Exécutées soit par le worker ARQ (TASKS_INLINE=false, voir settings.py),
soit par l'API elle-même (TASKS_INLINE=true, voir inline.py).
Un verrou Redis garantit qu'une même tâche ne tourne jamais deux fois en parallèle,
quel que soit le nombre de process.
"""

import logging
import time
import uuid
from collections.abc import Awaitable, Callable
from typing import Any

from redis.asyncio import Redis

import app.db.registry  # noqa: F401  — enregistre tous les models
from app.core.config import settings
from app.core.database import async_session_factory
from app.modules.notifications import service as notifications_service
from app.modules.payments import service as payments_service
from app.modules.ticketing import order_service

logger = logging.getLogger("planshap.workers")

# Planification (heures UTC = heure d'Abidjan toute l'année)
RELEASE_EVERY_MINUTES = 5
POLL_EVERY_MINUTES = 10
REMINDER_HOURS = {18, 20}   # 18 h 05 puis rattrapage à 20 h 05 (un seul rappel par personne)
REMINDER_MINUTE = 5

RELEASE_BATCH = 200
RELEASE_MAX_BATCHES = 10

# Libération du verrou seulement par son propriétaire
_UNLOCK_SCRIPT = """
if redis.call('get', KEYS[1]) == ARGV[1] then
    return redis.call('del', KEYS[1])
end
return 0
"""


# ----------------------------------------------------------------------
# Les tâches
# ----------------------------------------------------------------------

async def _release_expired_orders() -> int:
    """Commandes en attente expirées → EXPIRED, places rendues au stock."""
    total = 0
    async with async_session_factory() as db:
        for _ in range(RELEASE_MAX_BATCHES):
            released = await order_service.release_expired_orders(db, limit=RELEASE_BATCH)
            await db.commit()
            total += released
            if released < RELEASE_BATCH:
                break
    return total


async def _poll_pending_payments() -> dict[str, int]:
    """Filet de sécurité si un webhook se perd."""
    async with async_session_factory() as db:
        return await payments_service.reconcile_pending_payments(db)


async def _send_event_reminders() -> int:
    """Rappels des événements de demain."""
    async with async_session_factory() as db:
        sent = await notifications_service.send_event_reminders(db)
        await db.commit()
        return sent


# nom → (fonction, durée de vie du verrou en secondes)
JOBS: dict[str, tuple[Callable[[], Awaitable[Any]], int]] = {
    "release_expired_orders": (_release_expired_orders, 240),
    "poll_pending_payments": (_poll_pending_payments, 540),
    "send_event_reminders": (_send_event_reminders, 1800),
}


# ----------------------------------------------------------------------
# Exécution sous verrou
# ----------------------------------------------------------------------

async def run_job(redis: Redis, name: str) -> Any:
    """Exécute une tâche sous verrou Redis. Ne lève jamais : les erreurs sont journalisées."""
    job, lock_ttl = JOBS[name]
    key = f"planshap:lock:job:{name}"
    token = uuid.uuid4().hex

    try:
        acquired = await redis.set(key, token, nx=True, ex=lock_ttl)
    except Exception:
        logger.exception("[%s] Redis indisponible, tâche non lancée", name)
        return None
    if not acquired:
        logger.info("[%s] déjà en cours ailleurs, passage ignoré", name)
        return None

    started = time.perf_counter()
    try:
        result = await job()
        logger.info("[%s] terminé en %.1fs : %s", name, time.perf_counter() - started, result)
        return result
    except Exception:
        logger.exception("[%s] échec après %.1fs", name, time.perf_counter() - started)
        return None
    finally:
        try:
            await redis.eval(_UNLOCK_SCRIPT, 1, key, token)
        except Exception:
            logger.warning("[%s] verrou non libéré (il expirera seul)", name)


async def run_once(name: str) -> Any:
    """Lancement manuel, pour les tests."""
    from app.core.database import dispose_engine

    redis = Redis.from_url(settings.REDIS_URL)
    try:
        return await run_job(redis, name)
    finally:
        await redis.aclose()
        await dispose_engine()