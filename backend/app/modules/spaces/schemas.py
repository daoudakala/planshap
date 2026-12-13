"""Schémas du module spaces."""

import uuid
from datetime import datetime, time
from enum import Enum
from typing import Annotated

from pydantic import BaseModel, Field, HttpUrl, field_validator, model_validator

from app.core.enums import PriceLevel, SpaceManagerRole, SpaceStatus, UserStatus
from app.modules.catalog.schemas import ServiceOut
from app.modules.geo.schemas import Coordinates
from app.modules.media.schemas import VideoFields
from app.modules.users.schemas import PhoneNumber

SpaceName = Annotated[str, Field(min_length=2, max_length=150)]


class SpaceSort(str, Enum):
    RELEVANCE = "relevance"   # Pertinence
    DISTANCE = "distance"     # Plus proches
    RATING = "rating"         # Mieux notés
    POPULAR = "popular"       # Plus vus


# ----------------------------------------------------------------------
# Horaires et médias
# ----------------------------------------------------------------------

class OpeningSlot(BaseModel):
    """closes_at <= opens_at = fermeture le lendemain ; opens_at == closes_at = 24h/24."""
    day_of_week: int = Field(ge=0, le=6, description="0 = lundi … 6 = dimanche")
    opens_at: time
    closes_at: time


class SpaceMediaIn(BaseModel):
    url: str = Field(max_length=500)
    caption: str | None = Field(None, max_length=200)


class SpaceMediaOut(BaseModel):
    id: uuid.UUID
    url: str
    caption: str | None
    sort_order: int


# ----------------------------------------------------------------------
# Sorties publiques
# ----------------------------------------------------------------------

class SpaceCategoryOut(BaseModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str
    color: str


class SpaceCardOut(BaseModel):
    """Carte de liste (Explorer, Près de vous, Favoris)."""
    id: uuid.UUID
    slug: str
    name: str
    category: SpaceCategoryOut
    type_name: str | None
    cover_url: str | None
    city_name: str
    commune_name: str | None
    rating_avg: float          # toujours arrondi à 1 décimale
    rating_count: int
    price_level: PriceLevel | None
    price_indicative: int | None
    is_open_now: bool | None   # None = horaires non renseignés
    distance_m: int | None = None   # renseigné si la position de l'utilisateur est fournie
    is_featured: bool = False
    is_favorite: bool = False       # renseigné pour un utilisateur connecté


class SpaceDetailOut(SpaceCardOut):
    """Fiche complète (écran détail d'un lieu)."""
    description: str | None
    logo_url: str | None
    gallery: list[SpaceMediaOut]
    address: str | None
    neighborhood_name: str | None
    coordinates: Coordinates | None
    phone: str | None
    whatsapp: str | None
    website: str | None
    opening_hours: list[OpeningSlot]
    opening_summary: str | None     # ex. « Du lundi au dimanche, 9h – 00h »
    services: list[ServiceOut]
    share_url: str                  # lien Web partageable (WhatsApp, Facebook…)
    video_url: str | None = None                 # vidéo de présentation (MP4, 90 s max)
    video_duration_seconds: int | None = None


# ----------------------------------------------------------------------
# Sorties Business / Admin
# ----------------------------------------------------------------------

class SpaceBusinessOut(SpaceDetailOut):
        # Identifiants des listes du formulaire de modification (dashboard)
    space_type_id: uuid.UUID | None
    city_id: uuid.UUID
    commune_id: uuid.UUID | None
    neighborhood_id: uuid.UUID | None
    status: SpaceStatus
    rejection_reason: str | None
    view_count: int
    my_role: SpaceManagerRole | None = None
    submitted_at: datetime | None
    published_at: datetime | None
    featured_until: datetime | None
    created_at: datetime
    updated_at: datetime


# ----------------------------------------------------------------------
# Entrées
# ----------------------------------------------------------------------

class _SpaceFields(BaseModel):
    @field_validator("website", mode="before", check_fields=False)
    @classmethod
    def validate_website(cls, value: str | None) -> str | None:
        if value in (None, ""):
            return None
        return str(HttpUrl(value if "://" in value else f"https://{value}"))


class SpaceCreate(_SpaceFields, VideoFields):
    name: SpaceName
    category_id: uuid.UUID
    space_type_id: uuid.UUID | None = None
    description: str | None = Field(None, max_length=5000)
    logo_url: str | None = Field(None, max_length=500)
    cover_url: str | None = Field(None, max_length=500)

    address: str | None = Field(None, max_length=255)
    city_id: uuid.UUID
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None
    coordinates: Coordinates | None = None

    phone: PhoneNumber | None = None
    whatsapp: PhoneNumber | None = None
    website: str | None = Field(None, max_length=300)

    price_level: PriceLevel | None = None
    price_indicative: int | None = Field(None, ge=0, le=100_000_000)

    service_ids: list[uuid.UUID] = Field(default_factory=list, max_length=50)
    opening_hours: list[OpeningSlot] = Field(default_factory=list, max_length=50)


class SpaceUpdate(_SpaceFields, VideoFields):
    name: SpaceName | None = None
    category_id: uuid.UUID | None = None
    space_type_id: uuid.UUID | None = None
    description: str | None = Field(None, max_length=5000)
    logo_url: str | None = Field(None, max_length=500)
    cover_url: str | None = Field(None, max_length=500)

    address: str | None = Field(None, max_length=255)
    city_id: uuid.UUID | None = None
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None
    coordinates: Coordinates | None = None

    phone: PhoneNumber | None = None
    whatsapp: PhoneNumber | None = None
    website: str | None = Field(None, max_length=300)

    price_level: PriceLevel | None = None
    price_indicative: int | None = Field(None, ge=0, le=100_000_000)

    # None = inchangé ; liste (même vide) = remplacement complet
    service_ids: list[uuid.UUID] | None = Field(None, max_length=50)
    opening_hours: list[OpeningSlot] | None = Field(None, max_length=50)


class SpaceMediaReorder(BaseModel):
    media_ids: list[uuid.UUID] = Field(min_length=1)


class SpaceReject(BaseModel):
    reason: str = Field(min_length=5, max_length=1000)


class SpaceFeature(BaseModel):
    """Admin : mise en avant jusqu'à une date (None = retirer la mise en avant)."""
    featured_until: datetime | None


class SpaceManagerAdd(BaseModel):
    user_id: uuid.UUID
    role: SpaceManagerRole = SpaceManagerRole.EDITOR


class SpaceManagerOut(BaseModel):
    """Admin : membre de l'équipe d'un lieu (propriétaires d'abord, puis par ancienneté)."""
    user_id: uuid.UUID
    full_name: str
    phone: str
    email: str | None
    user_status: UserStatus
    role: SpaceManagerRole
    created_at: datetime


# ----------------------------------------------------------------------
# Recherche (filtres combinables, cahier des charges §10–11)
# ----------------------------------------------------------------------

class SpaceSearchParams(BaseModel):
    q: str | None = Field(None, max_length=100)
    category_id: uuid.UUID | None = None
    category_slug: str | None = None
    space_type_id: uuid.UUID | None = None

    city_id: uuid.UUID | None = None
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None

    # Position de l'utilisateur (« Ma position », « Près de moi »)
    lat: float | None = Field(None, ge=-90, le=90)
    lng: float | None = Field(None, ge=-180, le=180)
    radius_km: float | None = Field(None, gt=0, le=200)

    price_levels: list[PriceLevel] = Field(default_factory=list)
    min_rating: float | None = Field(None, ge=0, le=5)
    open_now: bool = False
    service_ids: list[uuid.UUID] = Field(default_factory=list)
    featured_only: bool = False

    sort: SpaceSort = SpaceSort.RELEVANCE

    @model_validator(mode="after")
    def check_position(self) -> "SpaceSearchParams":
        if (self.lat is None) != (self.lng is None):
            raise ValueError("lat et lng doivent être fournis ensemble")
        if self.radius_km is not None and self.lat is None:
            raise ValueError("radius_km nécessite lat et lng")
        if self.sort == SpaceSort.DISTANCE and self.lat is None:
            raise ValueError("Le tri par distance nécessite lat et lng")
        return self

    @property
    def has_position(self) -> bool:
        return self.lat is not None and self.lng is not None