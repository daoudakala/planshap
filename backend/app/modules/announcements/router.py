"""
Routes publiques des annonces : /api/v1/announcements/...
Consultables sans compte ; is_favorite renseigné si l'utilisateur est connecté.

Exemples (écran Filtres) :
  ?event_category_slugs=concerts&event_category_slugs=soirees
  &commune_id=…&date_preset=tonight&price=paid&price_max=10000&sort=date
"""

import uuid
from datetime import date

from fastapi import APIRouter, Depends, Query
from pydantic import ValidationError

from app.core.deps import Client, DbSession, OptionalUser
from app.modules.stats import service as stats_service
from app.core.enums import AnnouncementType
from app.core.exceptions import BadRequestError
from app.core.filters import DatePreset, PriceFilter
from app.core.pagination import Page, Pagination
from app.modules.announcements import service
from app.modules.announcements.schemas import (
    AnnouncementCardOut,
    AnnouncementDetailOut,
    AnnouncementSearchParams,
    AnnouncementSort,
)

router = APIRouter(prefix="/announcements", tags=["Annonces"])


def _build_search_params(
    q: str | None = Query(None, max_length=100, description="Titre de l'annonce ou nom du lieu"),
    types: list[AnnouncementType] = Query(default=[], description="Types (plusieurs possibles)"),
    event_category_ids: list[uuid.UUID] = Query(default=[]),
    event_category_slugs: list[str] = Query(default=[], description="Chips : concerts, soirees…"),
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
    featured_only: bool = Query(False, description="Annonces à la une"),
    sort: AnnouncementSort = AnnouncementSort.RELEVANCE,
) -> AnnouncementSearchParams:
    try:
        return AnnouncementSearchParams(
            q=q,
            types=types,
            event_category_ids=event_category_ids,
            event_category_slugs=event_category_slugs,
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


@router.get("", response_model=Page[AnnouncementCardOut])
async def search_announcements(
    db: DbSession,
    viewer: OptionalUser,
    pagination: Pagination,
    params: AnnouncementSearchParams = Depends(_build_search_params),  # noqa: B008
) -> Page[AnnouncementCardOut]:
    """Annonces en cours et à venir, filtres combinables."""
    page = await service.search_announcements(db, params, pagination, viewer)
    if pagination.offset == 0:
        await stats_service.record_search(db, params.q)
    return page


@router.get("/{slug}", response_model=AnnouncementDetailOut)
async def get_announcement(
    slug: str, db: DbSession, viewer: OptionalUser, client: Client
) -> AnnouncementDetailOut:
    announcement = await service.get_public_announcement(db, slug, viewer)
    await stats_service.record_view(
        db, "announcement", announcement.id,
        stats_service.viewer_key(viewer, client.ip_address, client.user_agent),
    )
    return announcement