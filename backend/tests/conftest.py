"""
Socle des tests PLAN SHAP.

- Base dédiée `planshap_test` (même conteneur PostGIS que le développement, port 5433),
  créée si besoin puis migrée par `alembic upgrade head` au début de la session.
  Recréation complète : PLANSHAP_TEST_RESET=1 pytest
- Chaque test tourne dans une transaction annulée à la fin ; les commit() des services
  deviennent des SAVEPOINT (join_transaction_mode="create_savepoint").
- Redis : base 15, vidée avant chaque test.
- Journal d'audit (core/audit.py) : écrit d'ordinaire dans sa propre session ; en test, il écrit
  dans la transaction du test (SAVEPOINT) → rien ne reste en base et les lignes sont vérifiables.
- Les variables d'environnement ci-dessous sont posées AVANT tout import de `app`
  (config.settings est créé à l'import et l'environnement prime sur le .env).
"""

import asyncio
import os
from collections.abc import AsyncGenerator
from pathlib import Path

import pytest
from sqlalchemy.engine import make_url
import base64

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

BACKEND_DIR = Path(__file__).resolve().parents[1]

TEST_DATABASE_URL = os.environ.get(
    "TEST_DATABASE_URL",
    "postgresql+asyncpg://planshap:planshap@localhost:5433/planshap_test",
)
TEST_REDIS_URL = os.environ.get("TEST_REDIS_URL", "redis://localhost:6379/15")

_db_name = make_url(TEST_DATABASE_URL).database or ""
if not _db_name.endswith("_test"):
    raise RuntimeError(f"Base de test refusée : « {_db_name} » doit se terminer par _test")

# Paire Ed25519 propre à la session de tests (format de scripts/generate_qr_keys.py)
_qr_key = Ed25519PrivateKey.generate()
_QR_PRIVATE = base64.b64encode(
    _qr_key.private_bytes(
        serialization.Encoding.Raw, serialization.PrivateFormat.Raw, serialization.NoEncryption()
    )
).decode()
_QR_PUBLIC = base64.b64encode(
    _qr_key.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
).decode()

os.environ.update(
    {
        "APP_ENV": "test",
        "DEBUG": "false",
        "DATABASE_URL": TEST_DATABASE_URL,
        "DATABASE_ECHO": "false",
        "REDIS_URL": TEST_REDIS_URL,
        "TASKS_INLINE": "false",
        "JWT_SECRET_KEY": "test-jwt-secret-" + "x" * 48,
        "PAYMENT_PROVIDER": "mock",
        "PAYMENT_WEBHOOK_SECRET": "test-webhook-secret",
        "FIREBASE_CREDENTIALS_FILE": "",
        # Limites de débit hautes : les tests enchaînent les connexions depuis la même « IP »
        "RATE_LIMIT_LOGIN": "10000",
        "RATE_LIMIT_PAYMENT": "10000",
        "RATE_LIMIT_SCAN": "10000",
        "QR_SIGNING_PRIVATE_KEY": _QR_PRIVATE,
        "QR_SIGNING_PUBLIC_KEY": _QR_PUBLIC,
    }
)

# --- Imports qui lisent la configuration : APRÈS os.environ.update ---
from httpx import ASGITransport, AsyncClient  # noqa: E402
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine  # noqa: E402
from sqlalchemy.pool import NullPool  # noqa: E402


# ----------------------------------------------------------------------
# Préparation de la base (une fois par session, hors boucle asyncio)
# ----------------------------------------------------------------------

async def _prepare_database() -> None:
    import asyncpg

    url = make_url(TEST_DATABASE_URL)
    params = {"user": url.username, "password": url.password, "host": url.host, "port": url.port}

    admin = await asyncpg.connect(database="postgres", **params)
    try:
        if os.environ.get("PLANSHAP_TEST_RESET") == "1":
            await admin.execute(f'DROP DATABASE IF EXISTS "{url.database}" WITH (FORCE)')
        exists = await admin.fetchval("SELECT 1 FROM pg_database WHERE datname = $1", url.database)
        if not exists:
            await admin.execute(f'CREATE DATABASE "{url.database}"')
    finally:
        await admin.close()

    conn = await asyncpg.connect(database=url.database, **params)
    try:
        for extension in ("postgis", "pg_trgm", "unaccent"):
            await conn.execute(f"CREATE EXTENSION IF NOT EXISTS {extension}")
    finally:
        await conn.close()


def _run_migrations() -> None:
    from alembic import command
    from alembic.config import Config

    config = Config(str(BACKEND_DIR / "alembic.ini"))
    config.set_main_option("script_location", str(BACKEND_DIR / "alembic"))
    command.upgrade(config, "head")


def pytest_sessionstart(session: pytest.Session) -> None:
    asyncio.run(_prepare_database())
    _run_migrations()


# ----------------------------------------------------------------------
# Moteur, session transactionnelle, client HTTP
# ----------------------------------------------------------------------

@pytest.fixture(scope="session")
async def test_engine() -> AsyncGenerator:
    engine = create_async_engine(TEST_DATABASE_URL, poolclass=NullPool)
    yield engine
    await engine.dispose()

    # Ressources globales de l'app (le lifespan ne tourne pas sous ASGITransport)
    from app.core.database import dispose_engine
    from app.core.redis import close_redis

    await close_redis()
    await dispose_engine()


@pytest.fixture
async def db(test_engine) -> AsyncGenerator[AsyncSession, None]:
    """Session liée à une transaction annulée en fin de test."""
    async with test_engine.connect() as connection:
        transaction = await connection.begin()
        session = AsyncSession(
            bind=connection,
            expire_on_commit=False,
            autoflush=False,
            join_transaction_mode="create_savepoint",
        )
        try:
            yield session
        finally:
            await session.close()
            await transaction.rollback()


@pytest.fixture
async def client(db: AsyncSession, monkeypatch: pytest.MonkeyPatch) -> AsyncGenerator[AsyncClient, None]:
    """Client HTTP sur l'app, préfixe /api/v1 inclus (`/health` : URL absolue http://test/health)."""
    from app.core import audit
    from app.core.database import get_db
    from app.main import app

    async def _get_test_db() -> AsyncGenerator[AsyncSession, None]:
        yield db

    # Audit : session dédiée, mais sur la connexion du test (annulée en fin de test).
    # Fermer cette session ne ferme pas la connexion ; son commit libère un SAVEPOINT.
    monkeypatch.setattr(
        audit,
        "async_session_factory",
        lambda: AsyncSession(bind=db.bind, expire_on_commit=False, join_transaction_mode="create_savepoint"),
    )

    app.dependency_overrides[get_db] = _get_test_db
    try:
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test/api/v1") as http:
            yield http
    finally:
        app.dependency_overrides.clear()


@pytest.fixture(autouse=True)
async def _clean_redis() -> None:
    """Redis base 15 vidée avant chaque test (rate limit, visiteurs uniques…)."""
    from app.core.redis import get_redis

    try:
        await get_redis().flushdb()
    except Exception:  # noqa: BLE001 — Redis arrêté : le rate limit est fail-open
        pass