"""
Routes publiques des événements : /api/v1/events/...
Consultables sans compte ; is_favorite renseigné si l'utilisateur est connecté.

Exemples :
  ?event_category_slugs=concerts&commune_id=…&date_preset=weekend&price=paid&sort=date
  ?organizer_id=…   (événements d'un organisateur)
  ?space_id=…       (« Voir les événements » sur la fiche d'un lieu)
"""

import uuid
from datetime import date

from fastapi import APIRouter, Depends, Query
from pydantic import ValidationError

from app.core.deps import Client, DbSession, OptionalUser
from app.core.exceptions import BadRequestError
from app.modules.stats import service as stats_service
from app.core.filters import DatePreset, PriceFilter
from app.core.pagination import Page, Pagination
from app.modules.events import service
from app.modules.events.schemas import (
    EventCardOut,
    EventDetailOut,
    EventSearchParams,
    EventSort,
)

router = APIRouter(prefix="/events", tags=["Événements"])


def _build_search_params(
    q: str | None = Query(None, max_length=100, description="Titre, lieu ou organisateur"),
    event_category_ids: list[uuid.UUID] = Query(default=[]),
    event_category_slugs: list[str] = Query(default=[], description="Chips : concerts, soirees…"),
    organizer_id: uuid.UUID | None = None,
    space_id: uuid.UUID | None = None,
    city_id: uuid.UUID | None = None,
    commune_id: uuid.UUID | None = None,
    neighborhood_id: uuid.UUID | None = None,
    lat: float | None = Query(None, description="Latitude de l'utilisateur"),
    lng: float | None = Query(None, description="Longitude de l'utilisateur"),
    radius_km: float | None = Query(None, description="Rayon autour de la position"),
    price: PriceFilter | None = Query(None, description="free = Gratuit, paid = Payant"),
    price_min: int | None = Query(None, description="Prix minimum (FCFA)"),
    price_max: int | None = Query(None, description="Prix maximum (FCFA)"),
    date_preset: DatePreset | None = Query(None, description="today, tonight, tomorrow, this_week, weekend, next_week, custom"),
    date_from: date | None = Query(None, description="Avec custom : date de début (incluse)"),
    date_to: date | None = Query(None, description="Avec custom : date de fin (incluse)"),
    featured_only: bool = Query(False, description="Événements à la une"),
    sort: EventSort = EventSort.RELEVANCE,
) -> EventSearchParams:
    try:
        return EventSearchParams(
            q=q,
            event_category_ids=event_category_ids,
            event_category_slugs=event_category_slugs,
            organizer_id=organizer_id,
            space_id=space_id,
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


@router.get("", response_model=Page[EventCardOut])
async def search_events(
    db: DbSession,
    viewer: OptionalUser,
    pagination: Pagination,
    params: EventSearchParams = Depends(_build_search_params),  # noqa: B008
) -> Page[EventCardOut]:
    """Événements en cours et à venir, filtres combinables."""
    page = await service.search_events(db, params, pagination, viewer)
    if pagination.offset == 0:
        await stats_service.record_search(db, params.q)
    return page


@router.get("/{slug}", response_model=EventDetailOut)
async def get_event(slug: str, db: DbSession, viewer: OptionalUser, client: Client) -> EventDetailOut:
    event = await service.get_public_event(db, slug, viewer)
    await stats_service.record_view(
        db, "event", event.id, stats_service.viewer_key(viewer, client.ip_address, client.user_agent)
    )
    return event