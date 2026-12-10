"""Schémas du module media (envoi direct des images vers le stockage)."""

from enum import Enum

from pydantic import BaseModel, Field


class MediaPurpose(str, Enum):
    """Usage de l'image : détermine le dossier et la taille maximale."""
    AVATAR = "avatar"                       # photo de profil
    SPACE_LOGO = "space_logo"
    SPACE_COVER = "space_cover"
    SPACE_GALLERY = "space_gallery"
    EVENT_COVER = "event_cover"             # affiche
    ANNOUNCEMENT_IMAGE = "announcement_image"
    ORGANIZER_LOGO = "organizer_logo"
    DESTINATION_COVER = "destination_cover" # admin : villes « Découvrez la Côte d'Ivoire »


class ImageType(str, Enum):
    JPEG = "image/jpeg"
    PNG = "image/png"
    WEBP = "image/webp"


class UploadRequest(BaseModel):
    purpose: MediaPurpose
    content_type: ImageType
    size_bytes: int = Field(gt=0, description="Taille du fichier (vérifiée à nouveau après l'envoi)")


class UploadTicketOut(BaseModel):
    """
    L'app envoie le fichier avec :
      PUT upload_url
      Content-Type: <content_type>   (obligatoire, identique à la demande)
      <octets de l'image>
    puis appelle /media/uploads/confirm avec « key ».
    """
    key: str
    upload_url: str
    method: str = "PUT"
    headers: dict[str, str]
    public_url: str                 # à enregistrer dans la fiche après confirmation
    expires_in: int                 # secondes de validité de upload_url
    max_size_bytes: int


class UploadConfirm(BaseModel):
    key: str = Field(min_length=10, max_length=300)


class UploadConfirmedOut(BaseModel):
    key: str
    public_url: str
    size_bytes: int
    content_type: str