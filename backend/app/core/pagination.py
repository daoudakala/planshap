"""
Pagination commune à toutes les listes (limit / offset).

Usage dans un router :
    @router.get("/spaces", response_model=Page[SpaceCardOut])
    async def list_spaces(db: DbSession, pagination: Pagination): ...

Usage dans un service :
    rows, total = await paginate(db, query, pagination)
    return Page.build([to_out(r) for r in rows], total, pagination)
"""

from collections.abc import Sequence
from typing import Annotated, Any, Generic, TypeVar

from fastapi import Depends, Query
from pydantic import BaseModel
from sqlalchemy import Select, func, select
from sqlalchemy.ext.asyncio import AsyncSession

T = TypeVar("T")

DEFAULT_LIMIT = 20
MAX_LIMIT = 100


class PaginationParams(BaseModel):
    limit: int = DEFAULT_LIMIT
    offset: int = 0


def get_pagination(
    limit: int = Query(DEFAULT_LIMIT, ge=1, le=MAX_LIMIT, description="Nombre d'éléments"),
    offset: int = Query(0, ge=0, description="Décalage"),
) -> PaginationParams:
    return PaginationParams(limit=limit, offset=offset)


Pagination = Annotated[PaginationParams, Depends(get_pagination)]


class Page(BaseModel, Generic[T]):
    items: list[T]
    total: int
    limit: int
    offset: int
    has_more: bool

    @classmethod
    def build(cls, items: Sequence[T], total: int, params: PaginationParams) -> "Page[T]":
        return cls(
            items=list(items),
            total=total,
            limit=params.limit,
            offset=params.offset,
            has_more=params.offset + len(items) < total,
        )


async def paginate(
    db: AsyncSession,
    query: Select[Any],
    params: PaginationParams,
    *,
    scalars: bool = True,
) -> tuple[list[Any], int]:
    """
    Exécute la requête paginée et le comptage total.
    scalars=True  : renvoie les objets (select(Model))
    scalars=False : renvoie les lignes (select(Model, colonne_calculée…))
    """
    count_query = select(func.count()).select_from(query.order_by(None).subquery())
    total = await db.scalar(count_query) or 0

    paged = query.limit(params.limit).offset(params.offset)
    if scalars:
        rows = list(await db.scalars(paged))
    else:
        rows = list((await db.execute(paged)).all())
    return rows, total