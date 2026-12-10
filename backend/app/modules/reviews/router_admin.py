"""
Routes d'administration des avis : /api/v1/admin/reviews/...
Modération (cahier des charges §16 et §32 « Gestion avis »).
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import ReportStatus, ReviewStatus
from app.core.pagination import Page, Pagination
from app.modules.reviews import service
from app.modules.reviews.schemas import (
    ReportAdminOut,
    ReportResolve,
    ReviewAdminOut,
    ReviewHide,
)

router = APIRouter(prefix="/reviews", tags=["Admin · Avis"])


# --- Signalements (déclarés avant /{review_id} par lisibilité) ---

@router.get("/reports", response_model=Page[ReportAdminOut])
async def list_reports(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    report_status: ReportStatus = ReportStatus.OPEN,
    all_statuses: bool = False,
) -> Page[ReportAdminOut]:
    """File de modération : signalements ouverts, les plus anciens d'abord."""
    return await service.admin_list_reports(
        db, pagination, status=None if all_statuses else report_status
    )


@router.post("/reports/{report_id}/resolve", response_model=ReviewAdminOut)
async def resolve_report(
    report_id: uuid.UUID, data: ReportResolve, admin: AdminUser, db: DbSession
) -> ReviewAdminOut:
    """hide_review : signalement fondé, avis masqué ; dismiss : signalement rejeté."""
    return await service.admin_resolve_report(db, admin, report_id, data)


# --- Avis ---

@router.get("", response_model=Page[ReviewAdminOut])
async def list_reviews(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: ReviewStatus | None = None,
    space_id: uuid.UUID | None = None,
) -> Page[ReviewAdminOut]:
    return await service.admin_list_reviews(db, pagination, status=status_filter, space_id=space_id)


@router.post("/{review_id}/hide", response_model=ReviewAdminOut)
async def hide_review(
    review_id: uuid.UUID, data: ReviewHide, admin: AdminUser, db: DbSession
) -> ReviewAdminOut:
    return await service.admin_hide_review(db, admin, review_id, data.reason)


@router.post("/{review_id}/restore", response_model=ReviewAdminOut)
async def restore_review(review_id: uuid.UUID, admin: AdminUser, db: DbSession) -> ReviewAdminOut:
    return await service.admin_restore_review(db, admin, review_id)