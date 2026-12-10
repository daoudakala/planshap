"""
Routes publiques des avis :
- /api/v1/spaces/{space_id}/reviews     : consulter (sans compte), mon avis
- /api/v1/reviews/{review_id}/report    : signaler
"""

import uuid

from fastapi import APIRouter, Depends, status

from app.core.deps import CurrentUser, DbSession, OptionalUser
from app.core.pagination import Pagination
from app.core.rate_limit import rate_limit
from app.modules.reviews import service
from app.modules.reviews.schemas import (
    ReviewOut,
    ReviewReportCreate,
    ReviewUpsert,
    SpaceReviewsOut,
)

router = APIRouter(tags=["Avis"])

# Au plus 10 écritures d'avis / signalements par minute et par IP
_review_limit = Depends(rate_limit("reviews", 10))


@router.get("/spaces/{space_id}/reviews", response_model=SpaceReviewsOut)
async def get_space_reviews(
    space_id: uuid.UUID, db: DbSession, viewer: OptionalUser, pagination: Pagination
) -> SpaceReviewsOut:
    """Résumé (moyenne, nombre, répartition 5 → 1), mon avis, et la liste des autres avis."""
    return await service.get_space_reviews(db, space_id, pagination, viewer)


@router.put(
    "/spaces/{space_id}/reviews/me",
    response_model=ReviewOut,
    dependencies=[_review_limit],
)
async def upsert_my_review(
    space_id: uuid.UUID, data: ReviewUpsert, user: CurrentUser, db: DbSession
) -> ReviewOut:
    """Crée ou modifie mon avis sur ce lieu."""
    return await service.upsert_my_review(db, user, space_id, data)


@router.delete("/spaces/{space_id}/reviews/me", status_code=status.HTTP_204_NO_CONTENT)
async def delete_my_review(space_id: uuid.UUID, user: CurrentUser, db: DbSession) -> None:
    await service.delete_my_review(db, user, space_id)


@router.post(
    "/reviews/{review_id}/report",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[_review_limit],
)
async def report_review(
    review_id: uuid.UUID, data: ReviewReportCreate, user: CurrentUser, db: DbSession
) -> None:
    await service.report_review(db, user, review_id, data)