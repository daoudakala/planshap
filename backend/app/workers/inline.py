"""
Mode TASKS_INLINE=true : l'API exécute elle-même les tâches périodiques.

Utile sur Render en test (pas de background worker sur le plan gratuit) et en local.
Mêmes tâches et mêmes horaires que le worker ARQ. Plusieurs process uvicorn peuvent
tourner en même temps : le verrou Redis de run_job empêche les exécutions en double.
"""

import asyncio
import logging
from datetime import datetime, timedelta, timezone

from redis.asyncio import Redis

from app.core.config import settings
from app.workers.tasks import (
    POLL_EVERY_MINUTES,
    RELEASE_EVERY_MINUTES,
    REMINDER_HOURS,
    REMINDER_MINUTE,
    run_job,
)

logger = logging.getLogger("planshap.workers")


def _seconds_until(hours: set[int], minute: int) -> float:
    """Secondes jusqu'au prochain créneau (heures UTC = heure d'Abidjan)."""
    now = datetime.now(timezone.utc)
    candidates = [
        now.replace(hour=h, minute=minute, second=0, microsecond=0) + timedelta(days=d)
        for d in (0, 1)
        for h in hours
    ]
    return (min(c for c in candidates if c > now) - now).total_seconds()


class InlineScheduler:
    def __init__(self) -> None:
        self._redis: Redis | None = None
        self._tasks: list[asyncio.Task] = []

    async def start(self) -> None:
        if self._tasks:
            return
        self._redis = Redis.from_url(settings.REDIS_URL)
        self._tasks = [
            asyncio.create_task(
                self._every("release_expired_orders", RELEASE_EVERY_MINUTES * 60, first_delay=20)
            ),
            asyncio.create_task(
                self._every("poll_pending_payments", POLL_EVERY_MINUTES * 60, first_delay=120)
            ),
            asyncio.create_task(self._daily("send_event_reminders", REMINDER_HOURS, REMINDER_MINUTE)),
        ]
        logger.info("Tâches périodiques lancées dans l'API (TASKS_INLINE=true)")

    async def _every(self, name: str, interval: int, first_delay: int) -> None:
        await asyncio.sleep(first_delay)
        while True:
            await run_job(self._redis, name)
            await asyncio.sleep(interval)

    async def _daily(self, name: str, hours: set[int], minute: int) -> None:
        while True:
            await asyncio.sleep(_seconds_until(hours, minute))
            await run_job(self._redis, name)

    async def stop(self) -> None:
        for task in self._tasks:
            task.cancel()
        await asyncio.gather(*self._tasks, return_exceptions=True)
        self._tasks = []
        if self._redis is not None:
            await self._redis.aclose()
            self._redis = None


inline_scheduler = InlineScheduler()