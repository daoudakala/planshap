"""
Base déclarative et mixins communs à tous les models.

- Convention de nommage des contraintes : migrations Alembic stables et lisibles.
- UUIDMixin : clé primaire UUID générée côté Python.
- TimestampMixin : created_at / updated_at en UTC (timestamptz).

Les dates sont calculées CÔTÉ PYTHON (default / onupdate) : SQLAlchemy connaît
la valeur sans relire la base. Une valeur calculée par PostgreSQL (func.now())
lors d'un UPDATE obligerait SQLAlchemy à relire la colonne ensuite, ce qui est
interdit en asynchrone (erreur MissingGreenlet).
Le server_default reste en place pour les insertions faites hors de l'application.
"""

import uuid
from datetime import UTC, datetime

from sqlalchemy import DateTime, MetaData, Uuid, func
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

NAMING_CONVENTION = {
    "ix": "ix_%(column_0_label)s",
    "uq": "uq_%(table_name)s_%(column_0_name)s",
    "ck": "ck_%(table_name)s_%(constraint_name)s",
    "fk": "fk_%(table_name)s_%(column_0_name)s_%(referred_table_name)s",
    "pk": "pk_%(table_name)s",
}


def _utcnow() -> datetime:
    return datetime.now(UTC)


class Base(DeclarativeBase):
    metadata = MetaData(naming_convention=NAMING_CONVENTION)


class UUIDMixin:
    id: Mapped[uuid.UUID] = mapped_column(
        Uuid(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
    )


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=_utcnow,
        server_default=func.now(),
        nullable=False,
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=_utcnow,
        onupdate=_utcnow,
        server_default=func.now(),
        nullable=False,
    )