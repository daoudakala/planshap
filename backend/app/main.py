"""
Point d'entrée de l'API PLAN SHAP.

Lancement local : uvicorn app.main:app --reload
"""

import logging
from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from sqlalchemy import text

import app.db.registry  # noqa: F401  — enregistre tous les models (relations, clés étrangères)
from app.api.v1 import api_router
from app.core.config import settings
from app.workers.inline import inline_scheduler
from app.core.database import dispose_engine, engine
from app.core.exceptions import register_exception_handlers
from app.core.redis import close_redis

logging.basicConfig(
    level=logging.DEBUG if settings.DEBUG else logging.INFO,
    format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
)
logger = logging.getLogger("planshap")


@asynccontextmanager
async def lifespan(_: FastAPI) -> AsyncGenerator[None, None]:
    logger.info("Démarrage de %s (%s)", settings.APP_NAME, settings.APP_ENV)
    if settings.TASKS_INLINE:
        await inline_scheduler.start()
    yield
    if settings.TASKS_INLINE:
        await inline_scheduler.stop()
    await close_redis()
    await dispose_engine()
    logger.info("Arrêt de %s", settings.APP_NAME)


app = FastAPI(
    title=settings.APP_NAME,
    version="0.1.0",
    lifespan=lifespan,
    # Documentation interactive désactivée en production
    docs_url=None if settings.is_production else "/docs",
    redoc_url=None,
    openapi_url=None if settings.is_production else f"{settings.API_V1_PREFIX}/openapi.json",
)

# --- Middlewares ---
app.add_middleware(GZipMiddleware, minimum_size=1000)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Erreurs ---
register_exception_handlers(app)

# --- Routes ---
app.include_router(api_router, prefix=settings.API_V1_PREFIX)


@app.get("/health", tags=["Système"])
async def health() -> dict[str, str]:
    """Utilisé par Render pour vérifier que le service répond."""
    database = "ok"
    try:
        async with engine.connect() as conn:
            await conn.execute(text("SELECT 1"))
    except Exception:  # noqa: BLE001
        database = "error"
    return {"status": "ok", "database": database, "env": settings.APP_ENV}