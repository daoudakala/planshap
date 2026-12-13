"""
Logique du module media.

Règles par usage (dossier, format — image ou vidéo MP4 —, taille maximale, rôles).
Clé de fichier : <usage>/<année>/<mois>/<utilisateur>/<uuid>.<ext>
Le segment utilisateur permet de vérifier, à la confirmation, que seul
l'auteur de l'envoi confirme son fichier.
"""

import uuid
from dataclasses import dataclass

from app.core import storage
from app.core.config import settings
from app.core.enums import UserRole
from app.core.exceptions import BadRequestError, ForbiddenError, NotFoundError
from app.core.permissions import is_admin
from app.core.utils import utcnow
from app.modules.media.schemas import (
    ImageType,
    VideoType,
    MediaPurpose,
    UploadConfirm,
    UploadConfirmedOut,
    UploadRequest,
    UploadTicketOut,
)
from app.modules.users.models import User

MB = 1024 * 1024

_EXTENSIONS = {ImageType.JPEG: "jpg", ImageType.PNG: "png", ImageType.WEBP: "webp", VideoType.MP4: "mp4"}

_IMAGE_TYPES = frozenset(t.value for t in ImageType)
_VIDEO_TYPES = frozenset(t.value for t in VideoType)


@dataclass(frozen=True)
class _Rule:
    max_bytes: int
    roles: tuple[UserRole, ...] = ()   # vide = tout utilisateur connecté
    admin_only: bool = False
    video: bool = False                # True : MP4 seulement ; False : images seulement

    @property
    def allowed_types(self) -> frozenset[str]:
        return _VIDEO_TYPES if self.video else _IMAGE_TYPES


_RULES: dict[MediaPurpose, _Rule] = {
    MediaPurpose.AVATAR: _Rule(2 * MB),
    MediaPurpose.SPACE_LOGO: _Rule(2 * MB, roles=(UserRole.SPACE_MANAGER,)),
    MediaPurpose.SPACE_COVER: _Rule(5 * MB, roles=(UserRole.SPACE_MANAGER,)),
    MediaPurpose.SPACE_GALLERY: _Rule(5 * MB, roles=(UserRole.SPACE_MANAGER,)),
    MediaPurpose.ANNOUNCEMENT_IMAGE: _Rule(5 * MB, roles=(UserRole.SPACE_MANAGER,)),
    MediaPurpose.EVENT_COVER: _Rule(5 * MB, roles=(UserRole.ORGANIZER,)),
    MediaPurpose.ORGANIZER_LOGO: _Rule(2 * MB, roles=(UserRole.ORGANIZER,)),
    MediaPurpose.DESTINATION_COVER: _Rule(5 * MB, admin_only=True),
    # Vidéos de présentation : 1 min 30 en 1080p bien compressé tient sous 60 Mo
    MediaPurpose.SPACE_VIDEO: _Rule(60 * MB, roles=(UserRole.SPACE_MANAGER,), video=True),
    MediaPurpose.ANNOUNCEMENT_VIDEO: _Rule(60 * MB, roles=(UserRole.SPACE_MANAGER,), video=True),
    MediaPurpose.EVENT_VIDEO: _Rule(60 * MB, roles=(UserRole.ORGANIZER,), video=True),
}


def _check_allowed(user: User, rule: _Rule) -> None:
    if is_admin(user):
        return
    if rule.admin_only:
        raise ForbiddenError("Envoi réservé à l'équipe PLAN SHAP", code="insufficient_role")
    if rule.roles and not user.has_role(*rule.roles):
        raise ForbiddenError("Votre compte ne permet pas cet envoi", code="insufficient_role")


async def create_upload(user: User, data: UploadRequest) -> UploadTicketOut:
    rule = _RULES[data.purpose]
    _check_allowed(user, rule)
    if data.content_type.value not in rule.allowed_types:
        raise BadRequestError(
            "Vidéo au format MP4 uniquement" if rule.video else "Image JPEG, PNG ou WebP uniquement",
            code="unsupported_type",
        )
    if data.size_bytes > rule.max_bytes:
        raise BadRequestError(
            f"{'Vidéo' if rule.video else 'Image'} trop lourde : {rule.max_bytes // MB} Mo maximum",
            code="file_too_large",
            details={"max_size_bytes": rule.max_bytes},
        )

    now = utcnow()
    key = (
        f"{data.purpose.value}/{now.year}/{now.month:02d}/{user.id.hex}/"
        f"{uuid.uuid4().hex}.{_EXTENSIONS[data.content_type]}"
    )
    return UploadTicketOut(
        key=key,
        upload_url=await storage.presigned_put_url(key, data.content_type.value),
        headers={"Content-Type": data.content_type.value},
        public_url=storage.public_url(key),
        expires_in=settings.STORAGE_UPLOAD_URL_EXPIRE_SECONDS,
        max_size_bytes=rule.max_bytes,
    )


def _purpose_from_key(key: str) -> MediaPurpose:
    try:
        return MediaPurpose(key.split("/", 1)[0])
    except ValueError as exc:
        raise BadRequestError("Clé de fichier invalide", code="invalid_key") from exc


async def confirm_upload(user: User, data: UploadConfirm) -> UploadConfirmedOut:
    """Vérifie le fichier réellement envoyé ; le supprime s'il ne respecte pas les règles."""
    parts = data.key.split("/")
    if len(parts) != 5 or ".." in data.key:
        raise BadRequestError("Clé de fichier invalide", code="invalid_key")
    if parts[3] != user.id.hex and not is_admin(user):
        raise ForbiddenError("Ce fichier ne vous appartient pas", code="not_owner")

    rule = _RULES[_purpose_from_key(data.key)]
    stored = await storage.head(data.key)
    if stored is None:
        raise NotFoundError("Fichier introuvable : l'envoi n'a pas abouti", code="upload_missing")

    if stored.size > rule.max_bytes or stored.content_type not in rule.allowed_types:
        await storage.delete(data.key)
        raise BadRequestError(
            "Fichier refusé (taille ou format non conforme) et supprimé",
            code="file_rejected",
            details={"max_size_bytes": rule.max_bytes, "received_size": stored.size},
        )

    return UploadConfirmedOut(
        key=data.key,
        public_url=storage.public_url(data.key),
        size_bytes=stored.size,
        content_type=stored.content_type,
    )