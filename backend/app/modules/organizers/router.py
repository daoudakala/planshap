"""
Vitrine publique des organisateurs : /api/v1/organizers/{slug}
(lien « Organisé par … » de la fiche événement). Consultable sans compte.

La liste des événements d'un organisateur sera servie par le module events
(filtre organizer_id sur la recherche d'événements).
"""

from fastapi import APIRouter

from app.core.deps import DbSession
from app.modules.organizers import service
from app.modules.organizers.schemas import OrganizerPublicOut

router = APIRouter(prefix="/organizers", tags=["Organisateurs"])


@router.get("/{slug}", response_model=OrganizerPublicOut)
async def get_organizer(slug: str, db: DbSession) -> OrganizerPublicOut:
    return await service.get_public_organizer(db, slug)