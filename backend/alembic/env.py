"""
Environnement Alembic asynchrone pour PLAN SHAP.

- URL de connexion lue depuis app.core.config (même .env que l'API).
- Tous les models chargés via app.db.registry.
- Extensions PostgreSQL créées avant chaque migration (idempotent).
- Seules les tables déclarées dans nos models sont gérées : toute table
  présente en base mais inconnue des models (PostGIS, TIGER, topology…)
  est ignorée. Une suppression de table se fait donc toujours à la main.
"""

import asyncio
from logging.config import fileConfig

from alembic import context
from geoalchemy2 import alembic_helpers
from sqlalchemy import pool, text
from sqlalchemy.engine import Connection
from sqlalchemy.ext.asyncio import create_async_engine

from app.core.config import settings
from app.db.registry import Base

config = context.config
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

target_metadata = Base.metadata

# Extensions nécessaires :
# - postgis  : géolocalisation (« Près de vous », distance)
# - pg_trgm  : recherche approximative par nom
# - unaccent : recherche insensible aux accents (« evenement » = « événement »)
REQUIRED_EXTENSIONS = ("postgis", "pg_trgm", "unaccent")


def include_object(obj, name, type_, reflected, compare_to):  # noqa: ANN001
    # Table présente en base mais absente de nos models → on n'y touche pas
    if type_ == "table" and reflected and compare_to is None:
        return False
    # Gestion des index spatiaux créés automatiquement par GeoAlchemy2
    return alembic_helpers.include_object(obj, name, type_, reflected, compare_to)


def _configure(connection: Connection | None = None, **kwargs) -> None:  # noqa: ANN003
    context.configure(
        connection=connection,
        target_metadata=target_metadata,
        include_object=include_object,
        process_revision_directives=alembic_helpers.writer,
        render_item=alembic_helpers.render_item,
        compare_type=True,
        compare_server_default=True,
        **kwargs,
    )


# ----------------------------------------------------------------------
# Mode hors-ligne : génère le SQL sans se connecter (alembic upgrade head --sql)
# ----------------------------------------------------------------------

def run_migrations_offline() -> None:
    _configure(
        url=settings.DATABASE_URL,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )
    with context.begin_transaction():
        context.run_migrations()


# ----------------------------------------------------------------------
# Mode connecté (asynchrone)
# ----------------------------------------------------------------------

def _run_sync_migrations(connection: Connection) -> None:
    for extension in REQUIRED_EXTENSIONS:
        connection.execute(text(f'CREATE EXTENSION IF NOT EXISTS "{extension}"'))
    connection.commit()

    _configure(connection)
    with context.begin_transaction():
        context.run_migrations()


async def run_migrations_online() -> None:
    engine = create_async_engine(settings.DATABASE_URL, poolclass=pool.NullPool)
    async with engine.connect() as connection:
        await connection.run_sync(_run_sync_migrations)
    await engine.dispose()


if context.is_offline_mode():
    run_migrations_offline()
else:
    asyncio.run(run_migrations_online())