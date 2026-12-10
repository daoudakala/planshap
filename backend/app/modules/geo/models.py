"""
Organisation géographique (cahier des charges §12) :
Région/District → Ville → Commune → Quartier → (Espace)

Une table par niveau. Pas de relationship() : en async, les chargements
paresseux sont source d'erreurs ; les requêtes sont explicites dans le service.
"""

import uuid

from geoalchemy2 import Geometry
from sqlalchemy import Boolean, ForeignKey, Integer, String, Text, UniqueConstraint, Uuid
from sqlalchemy.orm import Mapped, mapped_column

from app.core.models_base import Base, TimestampMixin, UUIDMixin

# Point WGS84 (longitude, latitude) — compatible GPS et cartes
POINT = Geometry(geometry_type="POINT", srid=4326, spatial_index=True)


class Region(UUIDMixin, TimestampMixin, Base):
    """Région ou district autonome (ex. District d'Abidjan, Région du Sud-Comoé)."""

    __tablename__ = "regions"

    name: Mapped[str] = mapped_column(String(120))
    slug: Mapped[str] = mapped_column(String(140), unique=True, index=True)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class City(UUIDMixin, TimestampMixin, Base):
    """
    Ville / destination (Abidjan, Grand-Bassam, Assinie, Yamoussoukro…).
    Les champs de mise en avant alimentent la section « Découvrez la Côte d'Ivoire ».
    """

    __tablename__ = "cities"

    region_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("regions.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(120))
    slug: Mapped[str] = mapped_column(String(140), unique=True, index=True)
    location = mapped_column(POINT, nullable=True)

    # Contenu destination
    description: Mapped[str | None] = mapped_column(Text)
    cover_image_url: Mapped[str | None] = mapped_column(String(500))
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")

    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Commune(UUIDMixin, TimestampMixin, Base):
    """Commune (Cocody, Plateau, Marcory…). Une ville sans découpage a une commune unique."""

    __tablename__ = "communes"
    __table_args__ = (UniqueConstraint("city_id", "slug", name="uq_communes_city_slug"),)

    city_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("cities.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(120))
    slug: Mapped[str] = mapped_column(String(140), index=True)
    location = mapped_column(POINT, nullable=True)

    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")


class Neighborhood(UUIDMixin, TimestampMixin, Base):
    """Quartier (Riviera, Angré, Zone 4…)."""

    __tablename__ = "neighborhoods"
    __table_args__ = (
        UniqueConstraint("commune_id", "slug", name="uq_neighborhoods_commune_slug"),
    )

    commune_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("communes.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(120))
    slug: Mapped[str] = mapped_column(String(140), index=True)
    location = mapped_column(POINT, nullable=True)

    sort_order: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true")