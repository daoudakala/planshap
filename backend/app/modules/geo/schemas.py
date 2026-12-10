"""Schémas du module geo."""

import uuid
from typing import Literal

from pydantic import BaseModel, Field


class Coordinates(BaseModel):
    """Coordonnées GPS exposées à l'API (jamais le format PostGIS brut)."""
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class RegionOut(BaseModel):
    id: uuid.UUID
    name: str
    slug: str


class CityOut(BaseModel):
    id: uuid.UUID
    region_id: uuid.UUID
    name: str
    slug: str
    coordinates: Coordinates | None = None
    description: str | None = None
    cover_image_url: str | None = None
    is_featured: bool = False


class CommuneOut(BaseModel):
    id: uuid.UUID
    city_id: uuid.UUID
    name: str
    slug: str
    coordinates: Coordinates | None = None


class NeighborhoodOut(BaseModel):
    id: uuid.UUID
    commune_id: uuid.UUID
    name: str
    slug: str
    coordinates: Coordinates | None = None


class LocationOption(BaseModel):
    """
    Élément du sélecteur unifié « Choisir une ville / commune » de l'accueil,
    qui mélange villes (Abidjan, Assinie) et communes (Cocody, Plateau).
    """
    id: uuid.UUID
    level: Literal["city", "commune"]
    name: str
    label: str                    # ex. « Cocody, Abidjan »
    city_id: uuid.UUID
    coordinates: Coordinates | None = None



# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

GeoName = Field(min_length=2, max_length=120)


class _AdminFlags(BaseModel):
    sort_order: int
    is_active: bool


class RegionAdminOut(RegionOut, _AdminFlags):
    pass


class CityAdminOut(CityOut, _AdminFlags):
    pass


class CommuneAdminOut(CommuneOut, _AdminFlags):
    pass


class NeighborhoodAdminOut(NeighborhoodOut, _AdminFlags):
    pass


class RegionCreate(BaseModel):
    name: str = GeoName
    sort_order: int = 0


class RegionUpdate(BaseModel):
    name: str | None = Field(None, min_length=2, max_length=120)
    sort_order: int | None = None
    is_active: bool | None = None


class CityCreate(BaseModel):
    region_id: uuid.UUID
    name: str = GeoName
    coordinates: Coordinates | None = None
    description: str | None = Field(None, max_length=2000)
    cover_url: str | None = Field(None, max_length=500)
    is_featured: bool = False
    sort_order: int = 0


class CityUpdate(BaseModel):
    region_id: uuid.UUID | None = None
    name: str | None = Field(None, min_length=2, max_length=120)
    coordinates: Coordinates | None = None
    description: str | None = Field(None, max_length=2000)
    cover_url: str | None = Field(None, max_length=500)
    is_featured: bool | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class CommuneCreate(BaseModel):
    city_id: uuid.UUID
    name: str = GeoName
    coordinates: Coordinates | None = None
    sort_order: int = 0


class CommuneUpdate(BaseModel):
    name: str | None = Field(None, min_length=2, max_length=120)
    coordinates: Coordinates | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class NeighborhoodCreate(BaseModel):
    commune_id: uuid.UUID
    name: str = GeoName
    coordinates: Coordinates | None = None
    sort_order: int = 0


class NeighborhoodUpdate(BaseModel):
    name: str | None = Field(None, min_length=2, max_length=120)
    coordinates: Coordinates | None = None
    sort_order: int | None = None
    is_active: bool | None = None