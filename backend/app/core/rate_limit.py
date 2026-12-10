"""
Limitation de débit par adresse IP (fenêtre fixe d'une minute, stockée dans Redis).

Usage dans un router :
    dependencies=[Depends(rate_limit("auth", settings.RATE_LIMIT_LOGIN))]

- limit <= 0 : limitation désactivée (utile en tests).
- Si Redis est indisponible, la requête passe (fail-open) et l'incident est journalisé :
  on préfère ne pas bloquer toute l'API à cause du cache.
"""

import logging
import time
from collections.abc import Awaitable, Callable

from fastapi import Request
from redis.exceptions import RedisError

from app.core.deps import get_client_ip
from app.core.exceptions import RateLimitError
from app.core.redis import get_redis

logger = logging.getLogger("planshap.rate_limit")

WINDOW_SECONDS = 60


def rate_limit(scope: str, limit: int) -> Callable[[Request], Awaitable[None]]:
    async def dependency(request: Request) -> None:
        if limit <= 0:
            return

        ip = get_client_ip(request) or "unknown"
        now = int(time.time())
        window = now // WINDOW_SECONDS
        key = f"rl:{scope}:{ip}:{window}"

        try:
            redis = get_redis()
            async with redis.pipeline(transaction=True) as pipe:
                pipe.incr(key)
                pipe.expire(key, WINDOW_SECONDS + 5)
                count, _ = await pipe.execute()
        except RedisError:
            logger.warning("Redis indisponible : limitation '%s' ignorée", scope)
            return

        if count > limit:
            retry_after = WINDOW_SECONDS - (now % WINDOW_SECONDS)
            raise RateLimitError(details={"retry_after": retry_after})

    return dependency