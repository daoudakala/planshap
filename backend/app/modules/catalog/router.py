"""
Routes publiques du module catalog : /api/v1/...
Consultables sans compte.
"""

from fastapi import APIRouter, Query

from app.core.deps import DbSession
from app.core.exceptions import NotFoundError
from app.modules.catalog import service
from app.modules.catalog.schemas import (
    CategoryDetailOut,
    CategoryOut,
    EventCategoryOut,
    InterestOut,
    ServiceOut,
)

router = APIRouter(tags=["Catalogue"])


@router.get("/categories", response_model=list[CategoryOut])
async def list_categories(
    db: DbSession,
    home: bool = Query(False, description="Uniquement les catégories affichées sur l'accueil"),
) -> list[CategoryOut]:
    return await service.list_categories(db, home_only=home)


@router.get("/categories/{slug}", response_model=CategoryDetailOut)
async def get_category(slug: str, db: DbSession) -> CategoryDetailOut:
    category = await service.get_category_by_slug(db, slug)
    if category is None:
        raise NotFoundError("Catégorie introuvable")
    return category


@router.get("/services", response_model=list[ServiceOut])
async def list_services(db: DbSession) -> list[ServiceOut]:
    return await service.list_services(db)


@router.get("/event-categories", response_model=list[EventCategoryOut])
async def list_event_categories(db: DbSession) -> list[EventCategoryOut]:
    return await service.list_event_categories(db)


@router.get("/interests", response_model=list[InterestOut])
async def list_interests(db: DbSession) -> list[InterestOut]:
    return await service.list_interests(db)