"""
Tableau de bord global : /api/v1/admin/stats/overview  (cahier des charges §33)
"""

from fastapi import APIRouter, Query

from app.core.deps import AdminUser, DbSession
from app.modules.stats import service
from app.modules.stats.schemas import AdminOverviewOut

router = APIRouter(prefix="/stats", tags=["Admin · Statistiques"])


@router.get("/overview", response_model=AdminOverviewOut)
async def overview(
    _: AdminUser,
    db: DbSession,
    days: int = Query(30, ge=1, le=365, description="Période en jours"),
) -> AdminOverviewOut:
    return await service.admin_overview(db, days)