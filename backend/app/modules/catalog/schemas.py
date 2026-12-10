"""Schémas du module catalog."""

import uuid
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field

HexColor = Annotated[str, Field(pattern=r"^#[0-9A-Fa-f]{6}$")]
Name = Annotated[str, Field(min_length=2, max_length=80)]
IconKey = Annotated[str, Field(min_length=1, max_length=50)]


class ORMModel(BaseModel):
    model_config = ConfigDict(from_attributes=True)


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class SpaceTypeOut(ORMModel):
    id: uuid.UUID
    category_id: uuid.UUID
    name: str
    slug: str


class CategoryOut(ORMModel):
    id: uuid.UUID
    name: str
    slug: str
    description: str | None
    icon: str
    color: str
    show_on_home: bool


class CategoryDetailOut(CategoryOut):
    """Catégorie avec ses types (pour le filtre « Type », variable selon la catégorie)."""
    types: list[SpaceTypeOut] = []


class ServiceOut(ORMModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str


class EventCategoryOut(ORMModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str
    color: str


class InterestOut(ORMModel):
    id: uuid.UUID
    name: str
    slug: str
    icon: str | None
    category_id: uuid.UUID | None
    event_category_id: uuid.UUID | None


# ----------------------------------------------------------------------
# Entrées (administration)
# ----------------------------------------------------------------------

class CategoryCreate(BaseModel):
    name: Name
    description: str | None = Field(None, max_length=1000)
    icon: IconKey
    color: HexColor
    show_on_home: bool = True
    sort_order: int = 0


class CategoryUpdate(BaseModel):
    name: Name | None = None
    description: str | None = Field(None, max_length=1000)
    icon: IconKey | None = None
    color: HexColor | None = None
    show_on_home: bool | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class SpaceTypeCreate(BaseModel):
    category_id: uuid.UUID
    name: Name
    sort_order: int = 0


class SpaceTypeUpdate(BaseModel):
    name: Name | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class ServiceCreate(BaseModel):
    name: Name
    icon: IconKey
    sort_order: int = 0


class ServiceUpdate(BaseModel):
    name: Name | None = None
    icon: IconKey | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class EventCategoryCreate(BaseModel):
    name: Name
    icon: IconKey
    color: HexColor
    sort_order: int = 0


class EventCategoryUpdate(BaseModel):
    name: Name | None = None
    icon: IconKey | None = None
    color: HexColor | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class InterestCreate(BaseModel):
    name: Name
    icon: IconKey | None = None
    category_id: uuid.UUID | None = None
    event_category_id: uuid.UUID | None = None
    sort_order: int = 0


class InterestUpdate(BaseModel):
    name: Name | None = None
    icon: IconKey | None = None
    category_id: uuid.UUID | None = None
    event_category_id: uuid.UUID | None = None
    sort_order: int | None = None
    is_active: bool | None = None


# ----------------------------------------------------------------------
# Sorties administration (avec ordre d'affichage et état)
# ----------------------------------------------------------------------

class _AdminFlags(BaseModel):
    sort_order: int
    is_active: bool


class CategoryAdminOut(CategoryOut, _AdminFlags):
    pass


class SpaceTypeAdminOut(SpaceTypeOut, _AdminFlags):
    pass


class ServiceAdminOut(ServiceOut, _AdminFlags):
    pass


class EventCategoryAdminOut(EventCategoryOut, _AdminFlags):
    pass


class InterestAdminOut(InterestOut, _AdminFlags):
    pass