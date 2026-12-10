"""
Administration du catalogue : /api/v1/admin/catalog/...  (§13 : catégories administrables, §32)

Catégories de lieux, types, services, catégories d'événements, centres d'intérêt.
Pas de suppression : « is_active = false » retire l'élément des listes de l'app.
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import AdminUser, DbSession
from app.modules.catalog import service
from app.modules.catalog.schemas import (
    CategoryAdminOut,
    CategoryCreate,
    CategoryUpdate,
    EventCategoryAdminOut,
    EventCategoryCreate,
    EventCategoryUpdate,
    InterestAdminOut,
    InterestCreate,
    InterestUpdate,
    ServiceAdminOut,
    ServiceCreate,
    ServiceUpdate,
    SpaceTypeAdminOut,
    SpaceTypeCreate,
    SpaceTypeUpdate,
)

router = APIRouter(prefix="/catalog", tags=["Admin · Catalogue"])


# --- Catégories de lieux ---

@router.get("/categories", response_model=list[CategoryAdminOut])
async def list_categories(_: AdminUser, db: DbSession) -> list[CategoryAdminOut]:
    return await service.admin_list_categories(db)


@router.post("/categories", response_model=CategoryAdminOut, status_code=status.HTTP_201_CREATED)
async def create_category(data: CategoryCreate, _: AdminUser, db: DbSession) -> CategoryAdminOut:
    return await service.admin_create_category(db, data)


@router.patch("/categories/{category_id}", response_model=CategoryAdminOut)
async def update_category(
    category_id: uuid.UUID, data: CategoryUpdate, _: AdminUser, db: DbSession
) -> CategoryAdminOut:
    return await service.admin_update_category(db, category_id, data)


# --- Types de lieux ---

@router.get("/categories/{category_id}/types", response_model=list[SpaceTypeAdminOut])
async def list_space_types(category_id: uuid.UUID, _: AdminUser, db: DbSession) -> list[SpaceTypeAdminOut]:
    return await service.admin_list_space_types(db, category_id)


@router.post("/space-types", response_model=SpaceTypeAdminOut, status_code=status.HTTP_201_CREATED)
async def create_space_type(data: SpaceTypeCreate, _: AdminUser, db: DbSession) -> SpaceTypeAdminOut:
    return await service.admin_create_space_type(db, data)


@router.patch("/space-types/{type_id}", response_model=SpaceTypeAdminOut)
async def update_space_type(
    type_id: uuid.UUID, data: SpaceTypeUpdate, _: AdminUser, db: DbSession
) -> SpaceTypeAdminOut:
    return await service.admin_update_space_type(db, type_id, data)


# --- Services (équipements) ---

@router.get("/services", response_model=list[ServiceAdminOut])
async def list_services(_: AdminUser, db: DbSession) -> list[ServiceAdminOut]:
    return await service.admin_list_services(db)


@router.post("/services", response_model=ServiceAdminOut, status_code=status.HTTP_201_CREATED)
async def create_service(data: ServiceCreate, _: AdminUser, db: DbSession) -> ServiceAdminOut:
    return await service.admin_create_service(db, data)


@router.patch("/services/{service_id}", response_model=ServiceAdminOut)
async def update_service(
    service_id: uuid.UUID, data: ServiceUpdate, _: AdminUser, db: DbSession
) -> ServiceAdminOut:
    return await service.admin_update_service(db, service_id, data)


# --- Catégories d'événements ---

@router.get("/event-categories", response_model=list[EventCategoryAdminOut])
async def list_event_categories(_: AdminUser, db: DbSession) -> list[EventCategoryAdminOut]:
    return await service.admin_list_event_categories(db)


@router.post("/event-categories", response_model=EventCategoryAdminOut, status_code=status.HTTP_201_CREATED)
async def create_event_category(
    data: EventCategoryCreate, _: AdminUser, db: DbSession
) -> EventCategoryAdminOut:
    return await service.admin_create_event_category(db, data)


@router.patch("/event-categories/{category_id}", response_model=EventCategoryAdminOut)
async def update_event_category(
    category_id: uuid.UUID, data: EventCategoryUpdate, _: AdminUser, db: DbSession
) -> EventCategoryAdminOut:
    return await service.admin_update_event_category(db, category_id, data)


# --- Centres d'intérêt ---

@router.get("/interests", response_model=list[InterestAdminOut])
async def list_interests(_: AdminUser, db: DbSession) -> list[InterestAdminOut]:
    return await service.admin_list_interests(db)


@router.post("/interests", response_model=InterestAdminOut, status_code=status.HTTP_201_CREATED)
async def create_interest(data: InterestCreate, _: AdminUser, db: DbSession) -> InterestAdminOut:
    """category_id / event_category_id : ciblage des notifications « nouveau lieu / événement »."""
    return await service.admin_create_interest(db, data)


@router.patch("/interests/{interest_id}", response_model=InterestAdminOut)
async def update_interest(
    interest_id: uuid.UUID, data: InterestUpdate, _: AdminUser, db: DbSession
) -> InterestAdminOut:
    return await service.admin_update_interest(db, interest_id, data)