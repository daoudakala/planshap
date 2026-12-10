"""
Routes publiques des espaces : /api/v1/spaces/...
Consultables sans compte (« Continuer sans compte ») ; si l'utilisateur
est connecté, le cœur des favoris est renseigné (is_favorite).
"""

import uuid

from fastapi import APIRouter, Depends, Query
from pydantic import ValidationError

from app.core.deps import Client, DbSession, OptionalUser
from app.modules.stats import service as stats_service
from app.core.enums import PriceLevel
from app.core.exceptions import BadRequestError
from app.core.pagination import Page, Pagination
from app.modules.spaces import service
from app.modules.spaces.schemas import (
    SpaceCardOut,
    SpaceDetailOut,
    SpaceSearchParams,
    SpaceSort,
)

router = APIRouter(prefix="/spaces", tags=["Lieux"])


def _build_search_params(
    q: str | None = Query(None, max_length=100, description="Nom du lieu"),
    category_id: uuid.UUID | None = None,
    category_slug: str | None = Query(None, description="ex. restaurants"),
    space_type_id: uuid.UUID | None = None,
    city_id: uuid.UUID | None = None,
    commune_id: uuid.UUID | None = None,
    neighborhood_id: uuid.UUID | None = None,
    lat: float | None = Query(None, description="Latitude de l'utilisateur"),
    lng: float | None = Query(None, description="Longitude de l'utilisateur"),
    radius_km: float | None = Query(None, description="Rayon autour de la position"),
    price_levels: list[PriceLevel] = Query(default=[], description="Budget (plusieurs possibles)"),
    min_rating: float | None = Query(None, description="Note minimale (ex. 4)"),
    open_now: bool = Query(False, description="Ouvert maintenant"),
    service_ids: list[uuid.UUID] = Query(default=[], description="Services requis (tous)"),
    featured_only: bool = Query(False, description="Uniquement les lieux mis en avant"),
    sort: SpaceSort = SpaceSort.RELEVANCE,
) -> SpaceSearchParams:
    try:
        return SpaceSearchParams(
            q=q,
            category_id=category_id,
            category_slug=category_slug,
            space_type_id=space_type_id,
            city_id=city_id,
            commune_id=commune_id,
            neighborhood_id=neighborhood_id,
            lat=lat,
            lng=lng,
            radius_km=radius_km,
            price_levels=price_levels,
            min_rating=min_rating,
            open_now=open_now,
            service_ids=service_ids,
            featured_only=featured_only,
            sort=sort,
        )
    except ValidationError as exc:
        raise BadRequestError(
            "Paramètres de recherche invalides",
            code="invalid_search",
            details=[e["msg"] for e in exc.errors()],
        ) from exc


@router.get("", response_model=Page[SpaceCardOut])
async def search_spaces(
    db: DbSession,
    viewer: OptionalUser,
    pagination: Pagination,
    params: SpaceSearchParams = Depends(_build_search_params),  # noqa: B008
) -> Page[SpaceCardOut]:
    """Recherche + filtres combinés (Explorer, Près de vous, catégories)."""
    page = await service.search_spaces(db, params, pagination, viewer)
    if pagination.offset == 0:
        await stats_service.record_search(db, params.q)
    return page


@router.get("/{slug}", response_model=SpaceDetailOut)
async def get_space(slug: str, db: DbSession, viewer: OptionalUser, client: Client) -> SpaceDetailOut:
    """Fiche complète d'un lieu publié."""
    space = await service.get_public_space(db, slug, viewer)
    await stats_service.record_view(
        db, "space", space.id, stats_service.viewer_key(viewer, client.ip_address, client.user_agent)
    )
    return space