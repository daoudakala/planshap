"""Schémas du module events."""

import uuid
from datetime import date, datetime
from enum import Enum
from typing import Annotated

from pydantic import AwareDatetime, BaseModel, Field, model_validator

from app.core.enums import EventStatus
from app.core.filters import DatePreset, PriceFilter
from app.modules.geo.schemas import Coordinates
from app.modules.media.schemas import VideoFields

Title = Annotated[str, Field(min_length=3, max_length=150)]


class EventSort(str, Enum):
    RELEVANCE = "relevance"   # à la une, puis les plus proches dans le temps
    DATE = "date"             # les plus tôt d'abord
    PRICE = "price"           # gratuits d'abord, puis prix croissant
    DISTANCE = "distance"     # plus proches (nécessite lat/lng)
    POPULAR = "popular"       # plus vus


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class EventCategoryOut(BaseModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str
    color: str


class EventVenueOut(BaseModel):
    """« Palais de la Culture · Plateau »."""
    name: str
    space_id: uuid.UUID | None
    space_slug: str | None       # lien vers la fiche du lieu PLAN SHAP
    city_name: str
    commune_name: str | None


class EventOrganizerOut(BaseModel):
    """« Organisé par … »."""
    id: uuid.UUID
    slug: str
    name: str
    logo_url: str | None
    is_verified: bool


class EventCardOut(BaseModel):
    id: uuid.UUID
    slug: str
    title: str
    cover_url: str | None
    starts_at: datetime
    ends_at: datetime
    is_free: bool
    price_from: int | None               # « À partir de X FCFA »
    categories: list[EventCategoryOut]
    venue: EventVenueOut
    organizer: EventOrganizerOut
    distance_m: int | None = None
    is_featured: bool = False
    is_past: bool = False
    is_favorite: bool = False


class EventDetailOut(EventCardOut):
    description: str | None
    address: str | None
    neighborhood_name: str | None
    coordinates: Coordinates | None      # « Y aller »
    min_age: int | None
    contact_phone: str | None            # « Contacter » (téléphone de l'organisateur)
    contact_whatsapp: str | None
    share_url: str
    video_url: str | None = None                 # vidéo de présentation (MP4, 90 s max)
    video_duration_seconds: int | None = None


class EventBusinessOut(EventDetailOut):
    # Identifiants de la localisation (formulaire du dashboard : listes ville / commune / quartier)
    city_id: uuid.UUID
    commune_id: uuid.UUID | None
    neighborhood_id: uuid.UUID | None
    status: EventStatus
    capacity: int | None
    rejection_reason: str | None
    cancellation_reason: str | None
    cancelled_at: datetime | None
    view_count: int
    submitted_at: datetime | None
    published_at: datetime | None
    featured_until: datetime | None
    created_at: datetime
    updated_at: datetime


# ----------------------------------------------------------------------
# Entrées
# ----------------------------------------------------------------------

class _VenueFields(BaseModel):
    """Lieu : soit un lieu PLAN SHAP (space_id), soit un lieu libre (nom + ville au minimum)."""
    space_id: uuid.UUID | None = None
    venue_name: str | None = Field(None, min_length=2, max_length=150)
    address: str | None = Field(None, max_length=255)
    city_id: uuid.UUID | None = None
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None
    coordinates: Coordinates | None = None


class EventCreate(_VenueFields, VideoFields):
    organizer_id: uuid.UUID
    title: Title
    description: str | None = Field(None, max_length=10000)
    cover_url: str | None = Field(None, max_length=500)
    starts_at: AwareDatetime
    ends_at: AwareDatetime
    capacity: int | None = Field(None, gt=0, le=1_000_000)
    is_free: bool = False
    min_age: int | None = Field(None, ge=1, le=21)
    event_category_ids: list[uuid.UUID] = Field(default_factory=list, max_length=10)

    @model_validator(mode="after")
    def check(self) -> "EventCreate":
        if self.ends_at <= self.starts_at:
            raise ValueError("La fin doit être postérieure au début")
        if self.space_id is None and not (self.venue_name and self.city_id):
            raise ValueError("Indiquez un lieu PLAN SHAP (space_id) ou un lieu libre (venue_name + city_id)")
        return self


class EventUpdate(_VenueFields, VideoFields):
    """
    Lieu : envoyer space_id pour (re)lier un lieu PLAN SHAP, ou les champs du lieu libre.
    L'organisateur d'un événement ne change pas.
    """
    title: Title | None = None
    description: str | None = Field(None, max_length=10000)
    cover_url: str | None = Field(None, max_length=500)
    starts_at: AwareDatetime | None = None
    ends_at: AwareDatetime | None = None
    capacity: int | None = Field(None, gt=0, le=1_000_000)
    is_free: bool | None = None
    min_age: int | None = Field(None, ge=1, le=21)
    event_category_ids: list[uuid.UUID] | None = Field(None, max_length=10)

    @model_validator(mode="after")
    def check(self) -> "EventUpdate":
        if self.starts_at and self.ends_at and self.ends_at <= self.starts_at:
            raise ValueError("La fin doit être postérieure au début")
        return self


class EventReject(BaseModel):
    reason: str = Field(min_length=5, max_length=1000)


class EventCancel(BaseModel):
    reason: str = Field(min_length=5, max_length=1000)


class EventFeature(BaseModel):
    featured_until: datetime | None


# ----------------------------------------------------------------------
# Recherche (mêmes filtres que les annonces, via core/filters.py)
# ----------------------------------------------------------------------

class EventSearchParams(BaseModel):
    q: str | None = Field(None, max_length=100)

    event_category_ids: list[uuid.UUID] = Field(default_factory=list)
    event_category_slugs: list[str] = Field(default_factory=list)
    organizer_id: uuid.UUID | None = None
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
    sort: EventSort = EventSort.RELEVANCE

    @model_validator(mode="after")
    def check(self) -> "EventSearchParams":
        if (self.lat is None) != (self.lng is None):
            raise ValueError("lat et lng doivent être fournis ensemble")
        if self.radius_km is not None and self.lat is None:
            raise ValueError("radius_km nécessite lat et lng")
        if self.sort == EventSort.DISTANCE and self.lat is None:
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