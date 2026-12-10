"""
Contrôle des billets : /api/v1/scan/...  (cahier des charges §21)

  GET  /scan/events                         événements que je peux contrôler
  POST /scan/verify                         scan en ligne (réponse plein écran)
  GET  /scan/events/{event_id}/manifest     téléchargement pour le mode hors-ligne
  POST /scan/events/{event_id}/sync         envoi des scans faits hors-ligne
  GET  /scan/events/{event_id}/stats        entrées en temps réel

Tous les membres de l'équipe organisatrice, contrôleurs compris.
"""

import uuid

from fastapi import APIRouter, Depends

from app.core.config import settings
from app.core.deps import CurrentUser, DbSession
from app.core.rate_limit import rate_limit
from app.modules.scanning import service
from app.modules.scanning.schemas import (
    ManifestOut,
    ScannableEventOut,
    ScanOut,
    ScanStatsOut,
    ScanVerifyIn,
    SyncIn,
    SyncOut,
)

router = APIRouter(tags=["Contrôle des billets"])


@router.get("/events", response_model=list[ScannableEventOut])
async def list_events(user: CurrentUser, db: DbSession) -> list[ScannableEventOut]:
    return await service.list_scannable_events(db, user)


@router.post(
    "/verify",
    response_model=ScanOut,
    dependencies=[Depends(rate_limit("scan", settings.RATE_LIMIT_SCAN))],
)
async def verify(data: ScanVerifyIn, user: CurrentUser, db: DbSession) -> ScanOut:
    """Toujours 200 : le résultat (accordé ou refusé) est dans le corps."""
    return await service.verify_online(db, user, data)


@router.get("/events/{event_id}/manifest", response_model=ManifestOut)
async def get_manifest(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> ManifestOut:
    return await service.get_manifest(db, user, event_id)


@router.post("/events/{event_id}/sync", response_model=SyncOut)
async def sync(event_id: uuid.UUID, data: SyncIn, user: CurrentUser, db: DbSession) -> SyncOut:
    return await service.sync_offline(db, user, event_id, data)


@router.get("/events/{event_id}/stats", response_model=ScanStatsOut)
async def get_stats(event_id: uuid.UUID, user: CurrentUser, db: DbSession) -> ScanStatsOut:
    return await service.get_stats(db, user, event_id)