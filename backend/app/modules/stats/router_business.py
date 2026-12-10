"""
Statistiques des professionnels : /api/v1/business/...  (cahier des charges §22)

  GET /organizers/{organizer_id}/dashboard   vue principale + statistiques de l'organisateur
  GET /events/{event_id}/stats               statistiques d'un événement
  GET /spaces/{space_id}/stats               statistiques d'un lieu

?days=30 par défaut (1 à 365). Séries journalières complètes (jours vides inclus).
"""

import uuid

from fastapi import APIRouter, Query

from app.core.deps import CurrentUser, DbSession
from app.modules.stats import service
from app.modules.stats.schemas import EventStatsOut, OrganizerDashboardOut, SpaceStatsOut

router = APIRouter(tags=["Business · Statistiques"])

PeriodDays = Query(30, ge=1, le=365, description="Période en jours")


@router.get("/organizers/{organizer_id}/dashboard", response_model=OrganizerDashboardOut)
async def organizer_dashboard(
    organizer_id: uuid.UUID, user: CurrentUser, db: DbSession, days: int = PeriodDays
) -> OrganizerDashboardOut:
    return await service.organizer_dashboard(db, user, organizer_id, days)


@router.get("/events/{event_id}/stats", response_model=EventStatsOut)
async def event_stats(
    event_id: uuid.UUID, user: CurrentUser, db: DbSession, days: int = PeriodDays
) -> EventStatsOut:
    return await service.event_stats(db, user, event_id, days)


@router.get("/spaces/{space_id}/stats", response_model=SpaceStatsOut)
async def space_stats(
    space_id: uuid.UUID, user: CurrentUser, db: DbSession, days: int = PeriodDays
) -> SpaceStatsOut:
    return await service.space_stats(db, user, space_id, days)