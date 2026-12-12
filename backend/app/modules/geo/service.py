"""
Logique du module geo : listes en cascade, sélecteur unifié,
contrôle de cohérence des localisations, conversions PostGIS ↔ coordonnées.

Administration : création / modification (jamais de suppression : is_active), slug figé à la création,
nom unique au même niveau (accents et majuscules ignorés, `name_taken`).
"""

import uuid

from geoalchemy2.elements import WKBElement, WKTElement
from geoalchemy2.shape import to_shape
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ConflictError, NotFoundError
from app.core.utils import slugify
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

from app.core.exceptions import BadRequestError
from app.modules.geo.models import City, Commune, Neighborhood, Region
from app.modules.geo.schemas import (
    CityOut,
    CommuneOut,
    Coordinates,
    LocationOption,
    NeighborhoodOut,
    RegionOut,
)

SRID = 4326


# ----------------------------------------------------------------------
# Conversions PostGIS ↔ coordonnées (réutilisées par spaces, events…)
# ----------------------------------------------------------------------

def geom_to_coordinates(geom: WKBElement | None) -> Coordinates | None:
    if geom is None:
        return None
    point = to_shape(geom)
    return Coordinates(latitude=point.y, longitude=point.x)


def coordinates_to_geom(coords: Coordinates | None) -> WKTElement | None:
    if coords is None:
        return None
    # Attention à l'ordre : WKT = longitude puis latitude
    return WKTElement(f"POINT({coords.longitude} {coords.latitude})", srid=SRID)


# ----------------------------------------------------------------------
# Mise en forme
# ----------------------------------------------------------------------

def _region_out(r: Region) -> RegionOut:
    return RegionOut(id=r.id, name=r.name, slug=r.slug)


def _city_out(c: City) -> CityOut:
    return CityOut(
        id=c.id,
        region_id=c.region_id,
        name=c.name,
        slug=c.slug,
        coordinates=geom_to_coordinates(c.location),
        description=c.description,
        cover_image_url=c.cover_image_url,
        is_featured=c.is_featured,
    )


def _commune_out(c: Commune) -> CommuneOut:
    return CommuneOut(
        id=c.id,
        city_id=c.city_id,
        name=c.name,
        slug=c.slug,
        coordinates=geom_to_coordinates(c.location),
    )


def _neighborhood_out(n: Neighborhood) -> NeighborhoodOut:
    return NeighborhoodOut(
        id=n.id,
        commune_id=n.commune_id,
        name=n.name,
        slug=n.slug,
        coordinates=geom_to_coordinates(n.location),
    )


# ----------------------------------------------------------------------
# Lectures publiques
# ----------------------------------------------------------------------

async def list_regions(db: AsyncSession) -> list[RegionOut]:
    rows = await db.scalars(
        select(Region).where(Region.is_active.is_(True)).order_by(Region.sort_order, Region.name)
    )
    return [_region_out(r) for r in rows]


async def list_cities(
    db: AsyncSession,
    region_id: uuid.UUID | None = None,
    featured_only: bool = False,
) -> list[CityOut]:
    query = select(City).where(City.is_active.is_(True))
    if region_id:
        query = query.where(City.region_id == region_id)
    if featured_only:
        query = query.where(City.is_featured.is_(True))
    rows = await db.scalars(query.order_by(City.sort_order, City.name))
    return [_city_out(c) for c in rows]


async def get_city_by_slug(db: AsyncSession, slug: str) -> CityOut | None:
    city = await db.scalar(select(City).where(City.slug == slug, City.is_active.is_(True)))
    return _city_out(city) if city else None


async def list_communes(db: AsyncSession, city_id: uuid.UUID) -> list[CommuneOut]:
    rows = await db.scalars(
        select(Commune)
        .where(Commune.city_id == city_id, Commune.is_active.is_(True))
        .order_by(Commune.sort_order, Commune.name)
    )
    return [_commune_out(c) for c in rows]


async def list_neighborhoods(db: AsyncSession, commune_id: uuid.UUID) -> list[NeighborhoodOut]:
    rows = await db.scalars(
        select(Neighborhood)
        .where(Neighborhood.commune_id == commune_id, Neighborhood.is_active.is_(True))
        .order_by(Neighborhood.sort_order, Neighborhood.name)
    )
    return [_neighborhood_out(n) for n in rows]


async def list_location_options(db: AsyncSession) -> list[LocationOption]:
    """Villes + communes mélangées, triées par nom (sélecteur de l'accueil)."""
    cities = list(await db.scalars(select(City).where(City.is_active.is_(True))))
    city_names = {c.id: c.name for c in cities}

    communes = await db.scalars(
        select(Commune).where(
            Commune.is_active.is_(True),
            Commune.city_id.in_(city_names.keys()),
        )
    )

    options = [
        LocationOption(
            id=c.id,
            level="city",
            name=c.name,
            label=c.name,
            city_id=c.id,
            coordinates=geom_to_coordinates(c.location),
        )
        for c in cities
    ]
    for c in communes:
        # Une commune homonyme de sa ville (ville sans découpage) ferait doublon
        if c.name == city_names[c.city_id]:
            continue
        options.append(
            LocationOption(
                id=c.id,
                level="commune",
                name=c.name,
                label=f"{c.name}, {city_names[c.city_id]}",
                city_id=c.city_id,
                coordinates=geom_to_coordinates(c.location),
            )
        )

    return sorted(options, key=lambda o: o.name.lower())


async def get_city_name(db: AsyncSession, city_id: uuid.UUID) -> str | None:
    return await db.scalar(select(City.name).where(City.id == city_id))


# ----------------------------------------------------------------------
# Contrôle de cohérence (utilisé par users, spaces, events)
# ----------------------------------------------------------------------

def _invalid(message: str) -> BadRequestError:
    return BadRequestError(message, code="invalid_location")


async def validate_location(
    db: AsyncSession,
    *,
    city_id: uuid.UUID | None,
    commune_id: uuid.UUID | None,
    neighborhood_id: uuid.UUID | None,
) -> None:
    """
    Règles :
    - un quartier exige sa commune, une commune exige sa ville ;
    - chaque niveau doit appartenir au niveau supérieur ;
    - tous les niveaux renseignés doivent exister et être actifs.
    """
    if neighborhood_id and not commune_id:
        raise _invalid("La commune est requise lorsqu'un quartier est indiqué")
    if commune_id and not city_id:
        raise _invalid("La ville est requise lorsqu'une commune est indiquée")

    if city_id:
        city = await db.get(City, city_id)
        if city is None or not city.is_active:
            raise _invalid("Ville inconnue")

    if commune_id:
        commune = await db.get(Commune, commune_id)
        if commune is None or not commune.is_active:
            raise _invalid("Commune inconnue")
        if commune.city_id != city_id:
            raise _invalid("La commune n'appartient pas à la ville indiquée")

    if neighborhood_id:
        neighborhood = await db.get(Neighborhood, neighborhood_id)
        if neighborhood is None or not neighborhood.is_active:
            raise _invalid("Quartier inconnu")
        if neighborhood.commune_id != commune_id:
            raise _invalid("Le quartier n'appartient pas à la commune indiquée")
        


# ----------------------------------------------------------------------
# Administration (création / modification ; désactivation au lieu de suppression)
# ----------------------------------------------------------------------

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
    """Refuse un nom déjà pris au même niveau (« Cocody » et « cocody » sont le même nom)."""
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


def _apply(item, changes: dict) -> None:  # noqa: ANN001
    """Applique les champs modifiés ; un nom vide est ignoré ; le slug ne change jamais."""
    if "cover_url" in changes:
        # Le formulaire dit cover_url, la colonne s'appelle cover_image_url
        changes["cover_image_url"] = changes.pop("cover_url")
    if "coordinates" in changes:
        # model_dump() a transformé Coordinates en dict : on le reconvertit
        coords = changes.pop("coordinates")
        item.location = coordinates_to_geom(Coordinates(**coords) if isinstance(coords, dict) else coords)
    for key, value in changes.items():
        if key == "name":
            if not value:
                continue
            value = value.strip()
        if value is None and key in ("sort_order", "is_active", "is_featured", "region_id"):
            continue
        setattr(item, key, value)


# --- Régions ---

def _region_admin(r: Region) -> RegionAdminOut:
    return RegionAdminOut(**_region_out(r).model_dump(), sort_order=r.sort_order, is_active=r.is_active)


async def admin_list_regions(db: AsyncSession) -> list[RegionAdminOut]:
    rows = await db.scalars(select(Region).order_by(Region.sort_order, Region.name))
    return [_region_admin(r) for r in rows]


async def admin_create_region(db: AsyncSession, data: RegionCreate) -> RegionAdminOut:
    await _ensure_unique_name(db, Region, data.name)
    region = Region(
        name=data.name.strip(),
        slug=await _unique_slug(db, Region, slugify(data.name)),
        sort_order=data.sort_order,
    )
    db.add(region)
    await db.commit()
    await db.refresh(region)
    return _region_admin(region)


async def admin_update_region(db: AsyncSession, region_id: uuid.UUID, data: RegionUpdate) -> RegionAdminOut:
    region = await _get(db, Region, region_id, "Région")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, Region, region, changes)
    _apply(region, changes)
    await db.commit()
    return _region_admin(region)


# --- Villes ---

def _city_admin(c: City) -> CityAdminOut:
    return CityAdminOut(**_city_out(c).model_dump(), sort_order=c.sort_order, is_active=c.is_active)


async def admin_list_cities(db: AsyncSession, region_id: uuid.UUID | None = None) -> list[CityAdminOut]:
    query = select(City)
    if region_id:
        query = query.where(City.region_id == region_id)
    return [_city_admin(c) for c in await db.scalars(query.order_by(City.sort_order, City.name))]


async def admin_create_city(db: AsyncSession, data: CityCreate) -> CityAdminOut:
    await _get(db, Region, data.region_id, "Région")
    await _ensure_unique_name(db, City, data.name)
    city = City(
        region_id=data.region_id,
        name=data.name.strip(),
        slug=await _unique_slug(db, City, slugify(data.name)),
        location=coordinates_to_geom(data.coordinates),
        description=data.description,
        cover_image_url=data.cover_url,
        is_featured=data.is_featured,
        sort_order=data.sort_order,
    )
    db.add(city)
    await db.flush()
    # Ville sans découpage : une commune unique du même nom, pour que lieux et événements s'y rattachent
    db.add(Commune(city_id=city.id, name=city.name, slug=slugify(city.name), location=city.location))
    await db.commit()
    await db.refresh(city)
    return _city_admin(city)


async def admin_update_city(db: AsyncSession, city_id: uuid.UUID, data: CityUpdate) -> CityAdminOut:
    city = await _get(db, City, city_id, "Ville")
    changes = data.model_dump(exclude_unset=True)
    if changes.get("region_id"):
        await _get(db, Region, changes["region_id"], "Région")
    await _check_rename(db, City, city, changes)
    _apply(city, changes)
    await db.commit()
    return _city_admin(city)


# --- Communes ---

def _commune_admin(c: Commune) -> CommuneAdminOut:
    return CommuneAdminOut(**_commune_out(c).model_dump(), sort_order=c.sort_order, is_active=c.is_active)


async def admin_list_communes(db: AsyncSession, city_id: uuid.UUID) -> list[CommuneAdminOut]:
    rows = await db.scalars(
        select(Commune).where(Commune.city_id == city_id).order_by(Commune.sort_order, Commune.name)
    )
    return [_commune_admin(c) for c in rows]


async def admin_create_commune(db: AsyncSession, data: CommuneCreate) -> CommuneAdminOut:
    await _get(db, City, data.city_id, "Ville")
    await _ensure_unique_name(db, Commune, data.name, city_id=data.city_id)
    commune = Commune(
        city_id=data.city_id,
        name=data.name.strip(),
        slug=await _unique_slug(db, Commune, slugify(data.name), city_id=data.city_id),
        location=coordinates_to_geom(data.coordinates),
        sort_order=data.sort_order,
    )
    db.add(commune)
    await db.commit()
    await db.refresh(commune)
    return _commune_admin(commune)


async def admin_update_commune(db: AsyncSession, commune_id: uuid.UUID, data: CommuneUpdate) -> CommuneAdminOut:
    commune = await _get(db, Commune, commune_id, "Commune")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, Commune, commune, changes, city_id=commune.city_id)
    _apply(commune, changes)
    await db.commit()
    return _commune_admin(commune)


# --- Quartiers ---

def _neighborhood_admin(n: Neighborhood) -> NeighborhoodAdminOut:
    return NeighborhoodAdminOut(
        **_neighborhood_out(n).model_dump(), sort_order=n.sort_order, is_active=n.is_active
    )


async def admin_list_neighborhoods(db: AsyncSession, commune_id: uuid.UUID) -> list[NeighborhoodAdminOut]:
    rows = await db.scalars(
        select(Neighborhood)
        .where(Neighborhood.commune_id == commune_id)
        .order_by(Neighborhood.sort_order, Neighborhood.name)
    )
    return [_neighborhood_admin(n) for n in rows]


async def admin_create_neighborhood(db: AsyncSession, data: NeighborhoodCreate) -> NeighborhoodAdminOut:
    await _get(db, Commune, data.commune_id, "Commune")
    await _ensure_unique_name(db, Neighborhood, data.name, commune_id=data.commune_id)
    neighborhood = Neighborhood(
        commune_id=data.commune_id,
        name=data.name.strip(),
        slug=await _unique_slug(db, Neighborhood, slugify(data.name), commune_id=data.commune_id),
        location=coordinates_to_geom(data.coordinates),
        sort_order=data.sort_order,
    )
    db.add(neighborhood)
    await db.commit()
    await db.refresh(neighborhood)
    return _neighborhood_admin(neighborhood)


async def admin_update_neighborhood(
    db: AsyncSession, neighborhood_id: uuid.UUID, data: NeighborhoodUpdate
) -> NeighborhoodAdminOut:
    neighborhood = await _get(db, Neighborhood, neighborhood_id, "Quartier")
    changes = data.model_dump(exclude_unset=True)
    await _check_rename(db, Neighborhood, neighborhood, changes, commune_id=neighborhood.commune_id)
    _apply(neighborhood, changes)
    await db.commit()
    return _neighborhood_admin(neighborhood)