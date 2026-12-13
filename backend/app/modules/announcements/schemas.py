"""Schémas du module announcements."""

import uuid
from datetime import date, datetime
from enum import Enum
from typing import Annotated

from pydantic import AwareDatetime, BaseModel, Field, model_validator

from app.core.enums import AnnouncementStatus, AnnouncementType
from app.core.filters import DatePreset, PriceFilter
from app.modules.geo.schemas import Coordinates
from app.modules.media.schemas import VideoFields

Title = Annotated[str, Field(min_length=3, max_length=150)]


class AnnouncementSort(str, Enum):
    RELEVANCE = "relevance"     # Pertinence : à la une, puis les plus proches dans le temps
    DATE = "date"               # Date : les plus tôt d'abord
    PRICE = "price"             # Prix croissant (gratuites d'abord)
    DISTANCE = "distance"       # Plus proches (nécessite lat/lng)
    POPULAR = "popular"         # Plus vues


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class AnnouncementCategoryOut(BaseModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str
    color: str


class AnnouncementSpaceOut(BaseModel):
    """Lieu affiché sur la carte : « Espace Ficgayo · Yopougon »."""
    id: uuid.UUID
    slug: str
    name: str
    city_name: str
    commune_name: str | None


class AnnouncementCardOut(BaseModel):
    id: uuid.UUID
    slug: str
    title: str
    type: AnnouncementType
    image_url: str | None
    starts_at: datetime
    ends_at: datetime | None
    is_free: bool
    price_from: int | None          # « À partir de X FCFA »
    categories: list[AnnouncementCategoryOut]
    space: AnnouncementSpaceOut
    distance_m: int | None = None
    is_featured: bool = False
    is_past: bool = False           # terminée (consultable via un lien partagé)
    is_favorite: bool = False


class AnnouncementDetailOut(AnnouncementCardOut):
    description: str | None
    address: str | None
    coordinates: Coordinates | None   # « Y aller »
    phone: str | None                 # « Contacter »
    whatsapp: str | None
    share_url: str
    video_url: str | None = None                 # vidéo de présentation (MP4, 90 s max)
    video_duration_seconds: int | None = None


class AnnouncementBusinessOut(AnnouncementDetailOut):
    status: AnnouncementStatus
    removed_reason: str | None
    view_count: int
    published_at: datetime | None
    featured_until: datetime | None
    created_at: datetime
    updated_at: datetime


# ----------------------------------------------------------------------
# Entrées
# ----------------------------------------------------------------------

def _check_period_and_price(
    starts_at: datetime | None,
    ends_at: datetime | None,
    is_free: bool | None,
    price_from: int | None,
) -> None:
    if starts_at and ends_at and ends_at <= starts_at:
        raise ValueError("La fin doit être postérieure au début")
    if is_free and price_from is not None:
        raise ValueError("Une annonce gratuite ne peut pas avoir de prix")


class AnnouncementCreate(VideoFields):
    space_id: uuid.UUID
    title: Title
    type: AnnouncementType
    description: str | None = Field(None, max_length=5000)
    image_url: str | None = Field(None, max_length=500)
    starts_at: AwareDatetime
    ends_at: AwareDatetime
    is_free: bool = False
    price_from: int | None = Field(None, ge=0, le=100_000_000)
    event_category_ids: list[uuid.UUID] = Field(default_factory=list, max_length=10)
    publish: bool = Field(False, description="Publier immédiatement (sinon brouillon)")

    @model_validator(mode="after")
    def check(self) -> "AnnouncementCreate":
        _check_period_and_price(self.starts_at, self.ends_at, self.is_free, self.price_from)
        return self


class AnnouncementUpdate(VideoFields):
    """Le lieu d'une annonce ne change pas : en créer une nouvelle si besoin."""
    title: Title | None = None
    type: AnnouncementType | None = None
    description: str | None = Field(None, max_length=5000)
    image_url: str | None = Field(None, max_length=500)
    starts_at: AwareDatetime | None = None
    ends_at: AwareDatetime | None = None
    is_free: bool | None = None
    price_from: int | None = Field(None, ge=0, le=100_000_000)
    # None = inchangé ; liste (même vide) = remplacement complet
    event_category_ids: list[uuid.UUID] | None = Field(None, max_length=10)

    @model_validator(mode="after")
    def check(self) -> "AnnouncementUpdate":
        _check_period_and_price(self.starts_at, self.ends_at, self.is_free, self.price_from)
        return self


class AnnouncementRemove(BaseModel):
    reason: str = Field(min_length=5, max_length=500)


class AnnouncementFeature(BaseModel):
    featured_until: datetime | None


# ----------------------------------------------------------------------
# Recherche (filtres combinables — écran Filtres de l'onglet Annonces)
# ----------------------------------------------------------------------

class AnnouncementSearchParams(BaseModel):
    q: str | None = Field(None, max_length=100)

    types: list[AnnouncementType] = Field(default_factory=list)
    event_category_ids: list[uuid.UUID] = Field(default_factory=list)
    event_category_slugs: list[str] = Field(default_factory=list)   # chips : concerts, soirees…
    space_id: uuid.UUID | None = None

    city_id: uuid.UUID | None = None
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None
    lat: float | None = Field(None, ge=-90, le=90)
    lng: float | None = Field(None, ge=-180, le=180)
    radius_km: float | None = Field(None, gt=0, le=200)

    price: PriceFilter | None = None
    price_min: int | None = Field(None, ge=0)
    price_max: int | None = Field(None, ge=0)

    date_preset: DatePreset | None = None
    date_from: date | None = None
    date_to: date | None = None

    featured_only: bool = False
    sort: AnnouncementSort = AnnouncementSort.RELEVANCE

    @model_validator(mode="after")
    def check(self) -> "AnnouncementSearchParams":
        if (self.lat is None) != (self.lng is None):
            raise ValueError("lat et lng doivent être fournis ensemble")
        if self.radius_km is not None and self.lat is None:
            raise ValueError("radius_km nécessite lat et lng")
        if self.sort == AnnouncementSort.DISTANCE and self.lat is None:
            raise ValueError("Le tri par distance nécessite lat et lng")
        if self.price_min is not None and self.price_max is not None and self.price_min > self.price_max:
            raise ValueError("Le prix minimum dépasse le prix maximum")
        if self.price == PriceFilter.FREE and (self.price_min or self.price_max):
            raise ValueError("Un filtre « Gratuit » ne peut pas avoir de fourchette de prix")
        if self.date_preset == DatePreset.CUSTOM and not (self.date_from or self.date_to):
            raise ValueError("« Choisir… » nécessite date_from et/ou date_to")
        if self.date_from and self.date_to and self.date_from > self.date_to:
            raise ValueError("La date de début dépasse la date de fin")
        return self

    @property
    def has_position(self) -> bool:
        return self.lat is not None and self.lng is not None