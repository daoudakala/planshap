"""Schémas du module media (envoi direct des images et des vidéos vers le stockage)."""

from enum import Enum

from pydantic import BaseModel, Field, field_validator, model_validator
from pydantic_core import PydanticCustomError

# Vidéo de présentation d'un lieu, d'un événement ou d'une annonce
MAX_VIDEO_SECONDS = 90


class MediaPurpose(str, Enum):
    """Usage du fichier : détermine le dossier, le format et la taille maximale."""
    AVATAR = "avatar"                       # photo de profil
    SPACE_LOGO = "space_logo"
    SPACE_COVER = "space_cover"
    SPACE_GALLERY = "space_gallery"
    EVENT_COVER = "event_cover"             # affiche
    ANNOUNCEMENT_IMAGE = "announcement_image"
    ORGANIZER_LOGO = "organizer_logo"
    DESTINATION_COVER = "destination_cover" # admin : villes « Découvrez la Côte d'Ivoire »
    SPACE_VIDEO = "space_video"             # vidéos de présentation (MP4, 90 s max)
    EVENT_VIDEO = "event_video"
    ANNOUNCEMENT_VIDEO = "announcement_video"


class ImageType(str, Enum):
    JPEG = "image/jpeg"
    PNG = "image/png"
    WEBP = "image/webp"


class VideoType(str, Enum):
    """MP4 (H.264) seulement : lu par Android, iOS et les navigateurs."""
    MP4 = "video/mp4"


class UploadRequest(BaseModel):
    purpose: MediaPurpose
    content_type: ImageType | VideoType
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


class VideoFields(BaseModel):
    """
    Vidéo de présentation d'une fiche (création et modification).
    URL et durée vont ensemble : toutes deux renseignées, ou toutes deux à null (retrait).
    La durée est lue par le navigateur avant l'envoi, puis revérifiée ici.
    """
    video_url: str | None = Field(None, max_length=500)
    video_duration_seconds: int | None = Field(None, ge=1)

    @field_validator("video_duration_seconds")
    @classmethod
    def check_duration(cls, value: int | None) -> int | None:
        if value is not None and value > MAX_VIDEO_SECONDS:
            raise PydanticCustomError("video_too_long", "La vidéo ne doit pas dépasser 1 min 30")
        return value

    @model_validator(mode="after")
    def check_pair(self):  # noqa: ANN201
        if not {"video_url", "video_duration_seconds"} & self.model_fields_set:
            return self
        if (self.video_url is None) != (self.video_duration_seconds is None):
            raise PydanticCustomError("video_incomplete", "Vidéo : l'adresse et la durée vont ensemble")
        return self
