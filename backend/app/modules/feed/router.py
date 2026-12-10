"""
Accueil et flux unifié : /api/v1/home, /api/v1/feed
Consultables sans compte ; cœurs des favoris renseignés si l'utilisateur est connecté.

  GET /home   écran d'accueil en une requête
              ?lat=…&lng=…              « Utiliser ma position »
              ?city_id=… | commune_id=… « Choisir une ville / commune »
  GET /feed   onglet Annonces (annonces + événements mélangés)
              mêmes filtres que l'écran Filtres : chips, localisation, distance,
              gratuit/payant, prix min/max, dates, tri
"""

import uuid
from datetime import date

from fastapi import APIRouter, Depends, Query
from pydantic import ValidationError

from app.core.deps import DbSession, OptionalUser
from app.modules.stats import service as stats_service
from app.core.exceptions import BadRequestError
from app.core.filters import DatePreset, PriceFilter
from app.core.pagination import Page, Pagination
from app.modules.feed import service
from app.modules.feed.schemas import FeedCardOut, FeedKind, FeedSearchParams, FeedSort, HomeOut

router = APIRouter(tags=["Accueil et flux"])


@router.get("/home", response_model=HomeOut)
async def get_home(
    db: DbSession,
    viewer: OptionalUser,
    lat: float | None = Query(None, ge=-90, le=90, description="Ma position"),
    lng: float | None = Query(None, ge=-180, le=180),
    city_id: uuid.UUID | None = Query(None, description="Ville choisie"),
    commune_id: uuid.UUID | None = Query(None, description="Commune choisie"),
) -> HomeOut:
    if (lat is None) != (lng is None):
        raise BadRequestError("lat et lng doivent être fournis ensemble", code="invalid_search")
    return await service.get_home(
        db, lat=lat, lng=lng, city_id=city_id, commune_id=commune_id, viewer=viewer
    )


def _build_feed_params(
    kind: FeedKind = Query(FeedKind.ALL, description="all, events, announcements"),
    q: str | None = Query(None, max_length=100),
    event_category_ids: list[uuid.UUID] = Query(default=[]),
    event_category_slugs: list[str] = Query(default=[], description="Chips : concerts, soirees…"),
    city_id: uuid.UUID | None = None,
    commune_id: uuid.UUID | None = None,
    neighborhood_id: uuid.UUID | None = None,
    lat: float | None = None,
    lng: float | None = None,
    radius_km: float | None = None,
    price: PriceFilter | None = Query(None, description="free = Gratuit, paid = Payant"),
    price_min: int | None = None,
    price_max: int | None = None,
    date_preset: DatePreset | None = Query(None, description="today, tonight, tomorrow, this_week, weekend, next_week, custom"),
    date_from: date | None = None,
    date_to: date | None = None,
    featured_only: bool = False,
    sort: FeedSort = FeedSort.RELEVANCE,
) -> FeedSearchParams:
    try:
        return FeedSearchParams(
            kind=kind,
            q=q,
            event_category_ids=event_category_ids,
            event_category_slugs=event_category_slugs,
            city_id=city_id,
            commune_id=commune_id,
            neighborhood_id=neighborhood_id,
            lat=lat,
            lng=lng,
            radius_km=radius_km,
            price=price,
            price_min=price_min,
            price_max=price_max,
            date_preset=date_preset,
            date_from=date_from,
            date_to=date_to,
            featured_only=featured_only,
            sort=sort,
        )
    except ValidationError as exc:
        raise BadRequestError(
            "Paramètres de recherche invalides",
            code="invalid_search",
            details=[e["msg"] for e in exc.errors()],
        ) from exc


@router.get("/feed", response_model=Page[FeedCardOut])
async def search_feed(
    db: DbSession,
    viewer: OptionalUser,
    pagination: Pagination,
    params: FeedSearchParams = Depends(_build_feed_params),  # noqa: B008
) -> Page[FeedCardOut]:
    """Onglet Annonces : « 22 annonces », tri « Pertinence », écran Filtres."""
    page = await service.search_feed(db, params, pagination, viewer)
    if pagination.offset == 0:
        await stats_service.record_search(db, params.q)
    return page