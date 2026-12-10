"""
Routes publiques du module geo : /api/v1/geo/...
Consultables sans compte (« Continuer sans compte »).
"""

import uuid

from fastapi import APIRouter, Query

from app.core.deps import DbSession
from app.core.exceptions import NotFoundError
from app.modules.geo import service
from app.modules.geo.schemas import (
    CityOut,
    CommuneOut,
    LocationOption,
    NeighborhoodOut,
    RegionOut,
)

router = APIRouter(prefix="/geo", tags=["Géographie"])


@router.get("/regions", response_model=list[RegionOut])
async def list_regions(db: DbSession) -> list[RegionOut]:
    return await service.list_regions(db)


@router.get("/cities", response_model=list[CityOut])
async def list_cities(
    db: DbSession,
    region_id: uuid.UUID | None = None,
    featured: bool = Query(False, description="Uniquement les destinations mises en avant"),
) -> list[CityOut]:
    return await service.list_cities(db, region_id=region_id, featured_only=featured)


@router.get("/cities/{slug}", response_model=CityOut)
async def get_city(slug: str, db: DbSession) -> CityOut:
    city = await service.get_city_by_slug(db, slug)
    if city is None:
        raise NotFoundError("Ville introuvable")
    return city


@router.get("/cities/{city_id}/communes", response_model=list[CommuneOut])
async def list_communes(city_id: uuid.UUID, db: DbSession) -> list[CommuneOut]:
    return await service.list_communes(db, city_id)


@router.get("/communes/{commune_id}/neighborhoods", response_model=list[NeighborhoodOut])
async def list_neighborhoods(commune_id: uuid.UUID, db: DbSession) -> list[NeighborhoodOut]:
    return await service.list_neighborhoods(db, commune_id)


@router.get("/locations", response_model=list[LocationOption])
async def list_location_options(db: DbSession) -> list[LocationOption]:
    """Sélecteur unifié « Choisir une ville / commune »."""
    return await service.list_location_options(db)