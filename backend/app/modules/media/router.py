"""
Envoi des images et des vidéos : /api/v1/media/...

  POST /media/uploads           autorisation d'envoi (URL signée PUT)
  POST /media/uploads/confirm   vérification après envoi

Parcours côté app :
  1. POST /media/uploads {purpose, content_type, size_bytes}
  2. PUT upload_url (en-tête Content-Type identique) avec l'image
  3. POST /media/uploads/confirm {key}
  4. enregistrer public_url dans la fiche (ex. PATCH /business/spaces/{id} {"cover_url": …})
"""

from fastapi import APIRouter, Depends

from app.core.deps import CurrentUser
from app.core.rate_limit import rate_limit
from app.modules.media import service
from app.modules.media.schemas import (
    UploadConfirm,
    UploadConfirmedOut,
    UploadRequest,
    UploadTicketOut,
)

router = APIRouter(prefix="/media", tags=["Médias"])

# Au plus 30 demandes d'envoi par minute et par IP (galeries de plusieurs photos)
_upload_limit = Depends(rate_limit("media", 30))


@router.post("/uploads", response_model=UploadTicketOut, dependencies=[_upload_limit])
async def create_upload(data: UploadRequest, user: CurrentUser) -> UploadTicketOut:
    return await service.create_upload(user, data)


@router.post("/uploads/confirm", response_model=UploadConfirmedOut)
async def confirm_upload(data: UploadConfirm, user: CurrentUser) -> UploadConfirmedOut:
    return await service.confirm_upload(user, data)