"""
Référentiels administrables (cahier des charges §13 et §32 « Gestion catégories ») :

- categories        : catégories de lieux (Restaurants, Hôtels, Plages, Art & Culture…)
- space_types       : types par catégorie (Restaurant → Maquis, Gastronomique…)
- services          : équipements/services d'un lieu (Wi-Fi, Parking, Piscine…)
- event_categories  : catégories d'événements (Concerts, Soirées, Brunch, Expositions…)
- interests         : centres d'intérêt du profil (servent au ciblage des notifications)

L'icône est une clé texte (ex. "restaurant") que les apps Flutter/Nuxt traduisent
en icône ; la couleur est la pastille affichée sur l'accueil.
"""

import uuid

from sqlalchemy import Boolean, ForeignKey, Integer, String, Text, UniqueConstraint, Uuid
from sqlalchemy.orm import Mapped, mapped_column

from app.core.models_base import Base, TimestampMixin, UUIDMixin


class Category(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "categories"

    name: Mapped[str] = mapped_column(String(80))
    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    description: Mapped[str | None] = mapped_column(Text)
    icon: Mapped[str] = mapped_column(String(50))
    color: Mapped[str] = mapped_column(String(7))      # hexadécimal, ex. "#E8743B"
    show_on_home: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class SpaceType(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "space_types"
    __table_args__ = (UniqueConstraint("category_id", "slug", name="uq_space_types_category_slug"),)

    category_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("categories.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(80))
    slug: Mapped[str] = mapped_column(String(100))
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Service(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "services"

    name: Mapped[str] = mapped_column(String(80))
    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    icon: Mapped[str] = mapped_column(String(50))
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class EventCategory(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "event_categories"

    name: Mapped[str] = mapped_column(String(80))
    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    icon: Mapped[str] = mapped_column(String(50))
    color: Mapped[str] = mapped_column(String(7))
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Interest(UUIDMixin, TimestampMixin, Base):
    """
    Centre d'intérêt (Restaurants, Sports, Bien-être, Patrimoine…).
    Liens facultatifs vers une catégorie de lieu et/ou d'événement :
    « nouveau restaurant » → notifié aux utilisateurs intéressés par l'intérêt lié à Restaurants.
    """

    __tablename__ = "interests"

    name: Mapped[str] = mapped_column(String(80))
    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    icon: Mapped[str | None] = mapped_column(String(50))
    category_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("categories.id", ondelete="SET NULL"), index=True
    )
    event_category_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("event_categories.id", ondelete="SET NULL"), index=True
    )
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")