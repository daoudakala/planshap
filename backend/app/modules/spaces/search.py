"""
Construction des requêtes de recherche d'espaces (cahier des charges §10–11).

Toutes les fonctions renvoient une requête SELECT non exécutée ; le service
l'exécute avec core.pagination.paginate().

Requête publique : colonnes (Space, distance_m). distance_m vaut NULL
quand la position de l'utilisateur n'est pas fournie.
"""

import uuid
from datetime import datetime

from geoalchemy2 import Geography
from sqlalchemy import Select, case, cast, exists, func, null, select

from app.core.enums import SpaceStatus
from app.modules.catalog.models import Category
from app.modules.spaces.models import Space, SpaceService
from app.modules.spaces.opening import open_now_condition
from app.modules.spaces.schemas import SpaceSearchParams, SpaceSort

SIMILARITY_THRESHOLD = 0.3


def _escape_like(value: str) -> str:
    return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")


def _normalized(expr):  # noqa: ANN001,ANN202
    """Minuscules + sans accents : « Événement » et « evenement » se valent."""
    return func.unaccent(func.lower(expr))


def build_public_query(
    params: SpaceSearchParams,
    *,
    now: datetime,
    local_moment: datetime,
) -> Select:
    # --- Distance (mètres, calcul géodésique sur geography) ---
    distance = None
    if params.has_position:
        user_point = cast(
            func.ST_SetSRID(func.ST_MakePoint(params.lng, params.lat), 4326),
            Geography(srid=4326),
        )
        space_point = cast(Space.location, Geography(srid=4326))
        distance = func.ST_Distance(space_point, user_point)
        distance_column = func.round(distance).label("distance_m")
    else:
        distance_column = null().label("distance_m")

    query = select(Space, distance_column).where(Space.status == SpaceStatus.PUBLISHED)

    # --- Texte ---
    similarity = None
    if params.q and params.q.strip():
        term = params.q.strip()
        name_normalized = _normalized(Space.name)
        similarity = func.similarity(name_normalized, _normalized(term))
        pattern = f"%{_escape_like(term)}%"
        query = query.where(
            name_normalized.like(_normalized(pattern), escape="\\")
            | (similarity > SIMILARITY_THRESHOLD)
        )

    # --- Catégorie / type ---
    if params.category_id:
        query = query.where(Space.category_id == params.category_id)
    elif params.category_slug:
        query = query.where(
            Space.category_id
            == select(Category.id).where(Category.slug == params.category_slug).scalar_subquery()
        )
    if params.space_type_id:
        query = query.where(Space.space_type_id == params.space_type_id)

    # --- Localisation administrative ---
    if params.neighborhood_id:
        query = query.where(Space.neighborhood_id == params.neighborhood_id)
    elif params.commune_id:
        query = query.where(Space.commune_id == params.commune_id)
    elif params.city_id:
        query = query.where(Space.city_id == params.city_id)

    # --- Rayon autour de ma position ---
    if params.has_position:
        query = query.where(Space.location.is_not(None))
        if params.radius_km:
            query = query.where(
                func.ST_DWithin(
                    cast(Space.location, Geography(srid=4326)),
                    cast(
                        func.ST_SetSRID(func.ST_MakePoint(params.lng, params.lat), 4326),
                        Geography(srid=4326),
                    ),
                    params.radius_km * 1000,
                )
            )

    # --- Budget, note, disponibilité, services, mise en avant ---
    if params.price_levels:
        query = query.where(Space.price_level.in_(params.price_levels))
    if params.min_rating is not None:
        query = query.where(Space.rating_avg >= params.min_rating)
    if params.open_now:
        query = query.where(open_now_condition(local_moment))
    for service_id in set(params.service_ids):
        query = query.where(
            exists(
                select(SpaceService.space_id).where(
                    SpaceService.space_id == Space.id,
                    SpaceService.service_id == service_id,
                )
            )
        )

    is_featured = case((Space.featured_until > now, 1), else_=0)
    if params.featured_only:
        query = query.where(Space.featured_until > now)

    # --- Tri (Space.id en dernier : pagination stable) ---
    if params.sort == SpaceSort.DISTANCE and distance is not None:
        order = [distance.asc()]
    elif params.sort == SpaceSort.RATING:
        order = [Space.rating_avg.desc(), Space.rating_count.desc()]
    elif params.sort == SpaceSort.POPULAR:
        order = [Space.view_count.desc()]
    elif similarity is not None:
        order = [similarity.desc(), is_featured.desc(), Space.rating_avg.desc()]
    else:
        order = [is_featured.desc(), Space.rating_avg.desc(), Space.rating_count.desc(), Space.name]

    return query.order_by(*order, Space.id)


def build_admin_query(
    *,
    status: SpaceStatus | None = None,
    q: str | None = None,
    category_id: uuid.UUID | None = None,
    city_id: uuid.UUID | None = None,
) -> Select:
    """Liste du back-office : tous statuts, les plus récemment modifiés d'abord."""
    query = select(Space)
    if status:
        query = query.where(Space.status == status)
    if q and q.strip():
        pattern = f"%{_escape_like(q.strip())}%"
        query = query.where(_normalized(Space.name).like(_normalized(pattern), escape="\\"))
    if category_id:
        query = query.where(Space.category_id == category_id)
    if city_id:
        query = query.where(Space.city_id == city_id)
    return query.order_by(Space.updated_at.desc(), Space.id)