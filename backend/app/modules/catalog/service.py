"""
Logique du module catalog : lecture des référentiels publics.

Administration : création / modification (jamais de suppression : is_active), slug figé à la création,
nom unique au même niveau (accents et majuscules ignorés, `name_taken`).
"""

import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.catalog.models import Category, EventCategory, Interest, Service, SpaceType
from app.modules.catalog.schemas import (
    CategoryDetailOut,
    CategoryOut,
    EventCategoryOut,
    InterestOut,
    ServiceOut,
    SpaceTypeOut,
)
from app.core.exceptions import BadRequestError, ConflictError, NotFoundError
from app.core.utils import slugify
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


# ----------------------------------------------------------------------
# Catégories de lieux et types
# ----------------------------------------------------------------------

async def list_categories(db: AsyncSession, home_only: bool = False) -> list[CategoryOut]:
    query = select(Category).where(Category.is_active.is_(True))
    if home_only:
        query = query.where(Category.show_on_home.is_(True))
    rows = await db.scalars(query.order_by(Category.sort_order, Category.name))
    return [CategoryOut.model_validate(c) for c in rows]


async def get_category_by_slug(db: AsyncSession, slug: str) -> CategoryDetailOut | None:
    category = await db.scalar(
        select(Category).where(Category.slug == slug, Category.is_active.is_(True))
    )
    if category is None:
        return None
    types = await list_space_types(db, category.id)
    return CategoryDetailOut.model_validate(category).model_copy(update={"types": types})


async def list_space_types(db: AsyncSession, category_id: uuid.UUID) -> list[SpaceTypeOut]:
    rows = await db.scalars(
        select(SpaceType)
        .where(SpaceType.category_id == category_id, SpaceType.is_active.is_(True))
        .order_by(SpaceType.sort_order, SpaceType.name)
    )
    return [SpaceTypeOut.model_validate(t) for t in rows]


async def get_active_category(db: AsyncSession, category_id: uuid.UUID) -> Category | None:
    """Utilisé par spaces pour valider la catégorie d'un lieu."""
    category = await db.get(Category, category_id)
    return category if category and category.is_active else None


async def get_active_space_type(db: AsyncSession, type_id: uuid.UUID) -> SpaceType | None:
    """Utilisé par spaces pour valider le type (et son appartenance à la catégorie)."""
    space_type = await db.get(SpaceType, type_id)
    return space_type if space_type and space_type.is_active else None


# ----------------------------------------------------------------------
# Services (équipements)
# ----------------------------------------------------------------------

async def list_services(db: AsyncSession) -> list[ServiceOut]:
    rows = await db.scalars(
        select(Service)
        .where(Service.is_active.is_(True))
        .order_by(Service.sort_order, Service.name)
    )
    return [ServiceOut.model_validate(s) for s in rows]


async def filter_active_service_ids(db: AsyncSession, ids: list[uuid.UUID]) -> list[uuid.UUID]:
    if not ids:
        return []
    rows = await db.scalars(
        select(Service.id).where(Service.id.in_(set(ids)), Service.is_active.is_(True))
    )
    return list(rows)


# ----------------------------------------------------------------------
# Catégories d'événements
# ----------------------------------------------------------------------

async def list_event_categories(db: AsyncSession) -> list[EventCategoryOut]:
    rows = await db.scalars(
        select(EventCategory)
        .where(EventCategory.is_active.is_(True))
        .order_by(EventCategory.sort_order, EventCategory.name)
    )
    return [EventCategoryOut.model_validate(c) for c in rows]


async def filter_active_event_category_ids(
    db: AsyncSession, ids: list[uuid.UUID]
) -> list[uuid.UUID]:
    if not ids:
        return []
    rows = await db.scalars(
        select(EventCategory.id).where(
            EventCategory.id.in_(set(ids)), EventCategory.is_active.is_(True)
        )
    )
    return list(rows)


# ----------------------------------------------------------------------
# Centres d'intérêt
# ----------------------------------------------------------------------

async def list_interests(db: AsyncSession) -> list[InterestOut]:
    rows = await db.scalars(
        select(Interest)
        .where(Interest.is_active.is_(True))
        .order_by(Interest.sort_order, Interest.name)
    )
    return [InterestOut.model_validate(i) for i in rows]


async def filter_active_interest_ids(db: AsyncSession, ids: list[uuid.UUID]) -> list[uuid.UUID]:
    """Ne garde que les identifiants existants et actifs (les autres sont ignorés)."""
    if not ids:
        return []
    rows = await db.scalars(
        select(Interest.id).where(Interest.id.in_(set(ids)), Interest.is_active.is_(True))
    )
    return list(rows)


async def get_interest_ids_for_category(
    db: AsyncSession,
    *,
    category_id: uuid.UUID | None = None,
    event_category_ids: list[uuid.UUID] | None = None,
) -> list[uuid.UUID]:
    """Utilisé par notifications pour cibler les utilisateurs intéressés."""
    conditions = []
    if category_id:
        conditions.append(Interest.category_id == category_id)
    if event_category_ids:
        conditions.append(Interest.event_category_id.in_(event_category_ids))
    if not conditions:
        return []

    from sqlalchemy import or_

    rows = await db.scalars(
        select(Interest.id).where(Interest.is_active.is_(True), or_(*conditions))
    )
    return list(rows)


# ======================================================================
# Administration (création / modification ; désactivation au lieu de suppression)
# ======================================================================

async def _unique_slug(db: AsyncSession, model, base: str, **scope) -> str:  # noqa: ANN001
    slug, suffix = base, 2
    while await db.scalar(select(model.id).filter_by(slug=slug, **scope)):
        slug = f"{base}-{suffix}"
        suffix += 1
    return slug


async def _get(db: AsyncSession, model, item_id: uuid.UUID, label: str):  # noqa: ANN001,ANN202
    item = await db.get(model, item_id)
    if item is None:
        raise NotFoundError(f"{label} introuvable")
    return item


async def _ensure_unique_name(
    db: AsyncSession, model, name: str, *, exclude_id: uuid.UUID | None = None, **scope  # noqa: ANN001
) -> None:
    """Refuse un nom déjà pris au même niveau (« Maquis » et « maquis » sont le même nom)."""
    query = select(model.id).where(
        func.lower(func.unaccent(model.name)) == func.lower(func.unaccent(name.strip()))
    ).filter_by(**scope)
    if exclude_id:
        query = query.where(model.id != exclude_id)
    if await db.scalar(query.limit(1)):
        raise ConflictError(f"« {name.strip()} » existe déjà", code="name_taken")


async def _check_rename(db: AsyncSession, model, item, changes: dict, **scope) -> None:  # noqa: ANN001
    """Contrôle du nouveau nom, avant toute écriture."""
    if changes.get("name"):
        await _ensure_unique_name(db, model, changes["name"], exclude_id=item.id, **scope)


def _apply(item, changes: dict, nullable: tuple[str, ...] = ()) -> None:  # noqa: ANN001
    """
    Champs modifiés ; le slug ne change jamais.
    Un null n'efface que les champs facultatifs de CE modèle (`nullable`) ; ailleurs il est ignoré
    (sinon : NULL dans une colonne obligatoire, refusé par la base → 500).
    """
    for key, value in changes.items():
        if value is None and key not in nullable:
            continue
        setattr(item, key, value.strip() if key == "name" else value)


# --- Catégories de lieux ---

async def admin_list_categories(db: AsyncSession) -> list[CategoryAdminOut]:
    rows = await db.scalars(select(Category).order_by(Category.sort_order, Category.name))
    return [CategoryAdminOut.model_validate(c) for c in rows]


async def admin_create_category(db: AsyncSession, data: CategoryCreate) -> CategoryAdminOut:
    await _ensure_unique_name(db, Category, data.name)
    category = Category(**data.model_dump(), slug=await _unique_slug(db, Category, slugify(data.name)))
    category.name = category.name.strip()
    db.add(category)
    await db.commit()
    await db.refresh(category)
    return CategoryAdminOut.model_validate(category)


async def admin_update_category(
    db: AsyncSession, category_id: uuid.UUID, data: CategoryUpdate
) -> CategoryAdminOut:
    category = await _get(db, Category, category_id, "Catégorie")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, Category, category, changes)
    _apply(category, changes, nullable=("description",))
    await db.commit()
    return CategoryAdminOut.model_validate(category)


# --- Types de lieux ---

async def admin_list_space_types(db: AsyncSession, category_id: uuid.UUID) -> list[SpaceTypeAdminOut]:
    rows = await db.scalars(
        select(SpaceType).where(SpaceType.category_id == category_id).order_by(SpaceType.sort_order, SpaceType.name)
    )
    return [SpaceTypeAdminOut.model_validate(t) for t in rows]


async def admin_create_space_type(db: AsyncSession, data: SpaceTypeCreate) -> SpaceTypeAdminOut:
    await _get(db, Category, data.category_id, "Catégorie")
    await _ensure_unique_name(db, SpaceType, data.name, category_id=data.category_id)
    space_type = SpaceType(
        category_id=data.category_id,
        name=data.name.strip(),
        slug=await _unique_slug(db, SpaceType, slugify(data.name), category_id=data.category_id),
        sort_order=data.sort_order,
    )
    db.add(space_type)
    await db.commit()
    await db.refresh(space_type)
    return SpaceTypeAdminOut.model_validate(space_type)


async def admin_update_space_type(
    db: AsyncSession, type_id: uuid.UUID, data: SpaceTypeUpdate
) -> SpaceTypeAdminOut:
    """La catégorie d'un type ne change pas (cohérence des fiches existantes)."""
    space_type = await _get(db, SpaceType, type_id, "Type")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, SpaceType, space_type, changes, category_id=space_type.category_id)
    _apply(space_type, changes)
    await db.commit()
    return SpaceTypeAdminOut.model_validate(space_type)


# --- Services (équipements) ---

async def admin_list_services(db: AsyncSession) -> list[ServiceAdminOut]:
    rows = await db.scalars(select(Service).order_by(Service.sort_order, Service.name))
    return [ServiceAdminOut.model_validate(s) for s in rows]


async def admin_create_service(db: AsyncSession, data: ServiceCreate) -> ServiceAdminOut:
    await _ensure_unique_name(db, Service, data.name)
    service_ = Service(**data.model_dump(), slug=await _unique_slug(db, Service, slugify(data.name)))
    service_.name = service_.name.strip()
    db.add(service_)
    await db.commit()
    await db.refresh(service_)
    return ServiceAdminOut.model_validate(service_)


async def admin_update_service(db: AsyncSession, service_id: uuid.UUID, data: ServiceUpdate) -> ServiceAdminOut:
    service_ = await _get(db, Service, service_id, "Service")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, Service, service_, changes)
    _apply(service_, changes)
    await db.commit()
    return ServiceAdminOut.model_validate(service_)


# --- Catégories d'événements (chips Concerts, Soirées…) ---

async def admin_list_event_categories(db: AsyncSession) -> list[EventCategoryAdminOut]:
    rows = await db.scalars(select(EventCategory).order_by(EventCategory.sort_order, EventCategory.name))
    return [EventCategoryAdminOut.model_validate(c) for c in rows]


async def admin_create_event_category(db: AsyncSession, data: EventCategoryCreate) -> EventCategoryAdminOut:
    await _ensure_unique_name(db, EventCategory, data.name)
    category = EventCategory(**data.model_dump(), slug=await _unique_slug(db, EventCategory, slugify(data.name)))
    category.name = category.name.strip()
    db.add(category)
    await db.commit()
    await db.refresh(category)
    return EventCategoryAdminOut.model_validate(category)


async def admin_update_event_category(
    db: AsyncSession, category_id: uuid.UUID, data: EventCategoryUpdate
) -> EventCategoryAdminOut:
    category = await _get(db, EventCategory, category_id, "Catégorie d'événements")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, EventCategory, category, changes)
    _apply(category, changes)
    await db.commit()
    return EventCategoryAdminOut.model_validate(category)


# --- Centres d'intérêt ---

async def _check_interest_links(
    db: AsyncSession, category_id: uuid.UUID | None, event_category_id: uuid.UUID | None
) -> None:
    if category_id and await db.get(Category, category_id) is None:
        raise BadRequestError("Catégorie de lieux inconnue", code="invalid_category")
    if event_category_id and await db.get(EventCategory, event_category_id) is None:
        raise BadRequestError("Catégorie d'événements inconnue", code="invalid_event_category")


async def admin_list_interests(db: AsyncSession) -> list[InterestAdminOut]:
    rows = await db.scalars(select(Interest).order_by(Interest.sort_order, Interest.name))
    return [InterestAdminOut.model_validate(i) for i in rows]


async def admin_create_interest(db: AsyncSession, data: InterestCreate) -> InterestAdminOut:
    await _check_interest_links(db, data.category_id, data.event_category_id)
    await _ensure_unique_name(db, Interest, data.name)
    interest = Interest(**data.model_dump(), slug=await _unique_slug(db, Interest, slugify(data.name)))
    interest.name = interest.name.strip()
    db.add(interest)
    await db.commit()
    await db.refresh(interest)
    return InterestAdminOut.model_validate(interest)


async def admin_update_interest(
    db: AsyncSession, interest_id: uuid.UUID, data: InterestUpdate
) -> InterestAdminOut:
    interest = await _get(db, Interest, interest_id, "Centre d'intérêt")
    changes = data.model_dump(exclude_unset=True)
    await _check_interest_links(db, changes.get("category_id"), changes.get("event_category_id"))
    await _check_rename(db, Interest, interest, changes)
    _apply(interest, changes, nullable=("icon", "category_id", "event_category_id"))
    await db.commit()
    return InterestAdminOut.model_validate(interest)