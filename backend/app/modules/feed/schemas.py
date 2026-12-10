"""
Schémas du module feed : accueil et flux unifié de l'onglet Annonces.

FeedCardOut = format commun aux annonces et aux événements :
l'app affiche une seule sorte de carte et ouvre la bonne fiche selon « kind ».
"""

import uuid
from datetime import date, datetime
from enum import Enum

from pydantic import BaseModel, Field, model_validator

from app.core.filters import DatePreset, PriceFilter
from app.modules.catalog.schemas import CategoryOut, EventCategoryOut
from app.modules.geo.schemas import CityOut
from app.modules.spaces.schemas import SpaceCardOut


class FeedKind(str, Enum):
    ALL = "all"
    EVENTS = "events"
    ANNOUNCEMENTS = "announcements"


class FeedSort(str, Enum):
    RELEVANCE = "relevance"     # à la une, puis les plus proches dans le temps
    DATE = "date"
    PRICE = "price"
    DISTANCE = "distance"
    POPULAR = "popular"


# ----------------------------------------------------------------------
# Carte commune
# ----------------------------------------------------------------------

class FeedCategoryOut(BaseModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str
    color: str


class FeedCardOut(BaseModel):
    kind: str                         # "event" | "announcement" → fiche à ouvrir
    id: uuid.UUID
    slug: str
    title: str
    image_url: str | None
    starts_at: datetime               # badge « 07 Nov », « 21h00 – 02h00 »
    ends_at: datetime | None
    is_free: bool
    price_from: int | None            # « À partir de 3 000 FCFA »
    categories: list[FeedCategoryOut] # « Concerts · … »
    place_name: str                   # « Espace Ficgayo »
    place_slug: str | None            # fiche du lieu PLAN SHAP (si lieu référencé)
    commune_name: str | None
    city_name: str
    organizer_name: str | None        # événements : « Organisé par … »
    has_ticketing: bool               # bouton « Acheter un billet »
    distance_m: int | None = None
    is_featured: bool = False
    is_past: bool = False
    is_favorite: bool = False


# ----------------------------------------------------------------------
# Filtres du flux (identiques à l'écran Filtres du prototype)
# ----------------------------------------------------------------------

class FeedSearchParams(BaseModel):
    kind: FeedKind = FeedKind.ALL
    q: str | None = Field(None, max_length=100)

    event_category_ids: list[uuid.UUID] = Field(default_factory=list)
    event_category_slugs: list[str] = Field(default_factory=list)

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
    sort: FeedSort = FeedSort.RELEVANCE

    @model_validator(mode="after")
    def check(self) -> "FeedSearchParams":
        if (self.lat is None) != (self.lng is None):
            raise ValueError("lat et lng doivent être fournis ensemble")
        if self.radius_km is not None and self.lat is None:
            raise ValueError("radius_km nécessite lat et lng")
        if self.sort == FeedSort.DISTANCE and self.lat is None:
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


# ----------------------------------------------------------------------
# Accueil
# ----------------------------------------------------------------------

class HomeOut(BaseModel):
    """Écran d'accueil du prototype, en une seule requête."""
    categories: list[CategoryOut]              # Restaurants, Hôtels, Plages… (pastilles)
    event_categories: list[EventCategoryOut]   # chips Concerts, Soirées, Vie nocturne, Brunch…
    nearby_spaces: list[SpaceCardOut]          # « Près de vous »
    featured: list[FeedCardOut]                # « Annonces à la une »
    destinations: list[CityOut]                # « Découvrez la Côte d'Ivoire »