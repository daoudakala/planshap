"""
Connexion à PostgreSQL en asynchrone (SQLAlchemy 2 + asyncpg).

Convention : les services gèrent explicitement leurs transactions
(await db.commit()). get_db() se contente d'annuler en cas d'erreur
et de fermer la session.
"""

from collections.abc import AsyncGenerator

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.core.config import settings

engine: AsyncEngine = create_async_engine(
    settings.DATABASE_URL,
    echo=settings.DATABASE_ECHO,
    pool_pre_ping=True,      # évite les connexions mortes (veille Render)
    pool_size=5,
    max_overflow=10,
    pool_recycle=1800,
)

async_session_factory = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,  # indispensable en async : objets lisibles après commit
    autoflush=False,
)


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """Dépendance FastAPI : une session par requête."""
    async with async_session_factory() as session:
        try:
            yield session
        except Exception:
            await session.rollback()
            raise


async def dispose_engine() -> None:
    """Fermeture propre du pool (appelée à l'arrêt de l'application)."""
    await engine.dispose()