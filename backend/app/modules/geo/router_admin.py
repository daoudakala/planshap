"""
Administration de la géographie : /api/v1/admin/geo/...
Pas de suppression : « is_active = false » masque un élément sans casser les fiches rattachées.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import AdminUser, DbSession
from app.modules.geo import service
from app.modules.geo.schemas import (
    CityAdminOut,
    CityCreate,
    CityUpdate,
    CommuneAdminOut,
    CommuneCreate,
    CommuneUpdate,
    NeighborhoodAdminOut,
    NeighborhoodCreate,
    NeighborhoodUpdate,
    RegionAdminOut,
    RegionCreate,
    RegionUpdate,
)

router = APIRouter(prefix="/geo", tags=["Admin · Géographie"])


# --- Régions ---

@router.get("/regions", response_model=list[RegionAdminOut])
async def list_regions(_: AdminUser, db: DbSession) -> list[RegionAdminOut]:
    return await service.admin_list_regions(db)


@router.post("/regions", response_model=RegionAdminOut, status_code=status.HTTP_201_CREATED)
async def create_region(data: RegionCreate, _: AdminUser, db: DbSession) -> RegionAdminOut:
    return await service.admin_create_region(db, data)


@router.patch("/regions/{region_id}", response_model=RegionAdminOut)
async def update_region(region_id: uuid.UUID, data: RegionUpdate, _: AdminUser, db: DbSession) -> RegionAdminOut:
    return await service.admin_update_region(db, region_id, data)


# --- Villes ---

@router.get("/cities", response_model=list[CityAdminOut])
async def list_cities(_: AdminUser, db: DbSession, region_id: uuid.UUID | None = None) -> list[CityAdminOut]:
    return await service.admin_list_cities(db, region_id)


@router.post("/cities", response_model=CityAdminOut, status_code=status.HTTP_201_CREATED)
async def create_city(data: CityCreate, _: AdminUser, db: DbSession) -> CityAdminOut:
    """Crée aussi une commune unique du même nom (ville sans découpage)."""
    return await service.admin_create_city(db, data)


@router.patch("/cities/{city_id}", response_model=CityAdminOut)
async def update_city(city_id: uuid.UUID, data: CityUpdate, _: AdminUser, db: DbSession) -> CityAdminOut:
    """is_featured / cover_url / description : section « Découvrez la Côte d'Ivoire »."""
    return await service.admin_update_city(db, city_id, data)


# --- Communes ---

@router.get("/cities/{city_id}/communes", response_model=list[CommuneAdminOut])
async def list_communes(city_id: uuid.UUID, _: AdminUser, db: DbSession) -> list[CommuneAdminOut]:
    return await service.admin_list_communes(db, city_id)


@router.post("/communes", response_model=CommuneAdminOut, status_code=status.HTTP_201_CREATED)
async def create_commune(data: CommuneCreate, _: AdminUser, db: DbSession) -> CommuneAdminOut:
    return await service.admin_create_commune(db, data)


@router.patch("/communes/{commune_id}", response_model=CommuneAdminOut)
async def update_commune(
    commune_id: uuid.UUID, data: CommuneUpdate, _: AdminUser, db: DbSession
) -> CommuneAdminOut:
    return await service.admin_update_commune(db, commune_id, data)


# --- Quartiers ---

@router.get("/communes/{commune_id}/neighborhoods", response_model=list[NeighborhoodAdminOut])
async def list_neighborhoods(commune_id: uuid.UUID, _: AdminUser, db: DbSession) -> list[NeighborhoodAdminOut]:
    return await service.admin_list_neighborhoods(db, commune_id)


@router.post("/neighborhoods", response_model=NeighborhoodAdminOut, status_code=status.HTTP_201_CREATED)
async def create_neighborhood(data: NeighborhoodCreate, _: AdminUser, db: DbSession) -> NeighborhoodAdminOut:
    return await service.admin_create_neighborhood(db, data)


@router.patch("/neighborhoods/{neighborhood_id}", response_model=NeighborhoodAdminOut)
async def update_neighborhood(
    neighborhood_id: uuid.UUID, data: NeighborhoodUpdate, _: AdminUser, db: DbSession
) -> NeighborhoodAdminOut:
    return await service.admin_update_neighborhood(db, neighborhood_id, data)