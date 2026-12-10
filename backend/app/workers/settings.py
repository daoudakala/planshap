"""
Worker ARQ : process séparé, lancé seulement quand TASKS_INLINE=false.

    env/bin/arq app.workers.settings.WorkerSettings

Avec TASKS_INLINE=true, c'est l'API qui exécute ces mêmes tâches (voir inline.py).
"""

import logging
from datetime import timezone
from typing import Any

from arq import cron
from arq.connections import RedisSettings

from app.core.config import settings
from app.core.database import dispose_engine
from app.workers.tasks import (
    POLL_EVERY_MINUTES,
    RELEASE_EVERY_MINUTES,
    REMINDER_HOURS,
    REMINDER_MINUTE,
    run_job,
)

logging.basicConfig(
    level=logging.DEBUG if settings.DEBUG else logging.INFO,
    format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
)
logger = logging.getLogger("planshap.workers")


# ----------------------------------------------------------------------
# Fonctions planifiées (ctx["redis"] est fourni par ARQ)
# ----------------------------------------------------------------------

async def release_expired_orders(ctx: dict[str, Any]) -> Any:
    return await run_job(ctx["redis"], "release_expired_orders")


async def poll_pending_payments(ctx: dict[str, Any]) -> Any:
    return await run_job(ctx["redis"], "poll_pending_payments")


async def send_event_reminders(ctx: dict[str, Any]) -> Any:
    return await run_job(ctx["redis"], "send_event_reminders")


async def startup(_: dict[str, Any]) -> None:
    logger.info("Worker %s démarré (%s)", settings.APP_NAME, settings.APP_ENV)
    if settings.TASKS_INLINE:
        logger.warning("TASKS_INLINE=true : l'API exécute aussi ces tâches (le verrou évite les doublons)")


async def shutdown(_: dict[str, Any]) -> None:
    await dispose_engine()
    logger.info("Worker arrêté")


class WorkerSettings:
    redis_settings = RedisSettings.from_dsn(settings.REDIS_URL)
    timezone = timezone.utc  # Abidjan = UTC toute l'année, sans heure d'été
    on_startup = startup
    on_shutdown = shutdown
    max_jobs = 5
    cron_jobs = [
        cron(
            release_expired_orders,
            minute=set(range(0, 60, RELEASE_EVERY_MINUTES)),
            run_at_startup=True,
            timeout=200,
        ),
        cron(
            poll_pending_payments,
            minute=set(range(2, 60, POLL_EVERY_MINUTES)),
            timeout=500,
        ),
        cron(
            send_event_reminders,
            hour=REMINDER_HOURS,
            minute=REMINDER_MINUTE,
            timeout=1500,
        ),
    ]