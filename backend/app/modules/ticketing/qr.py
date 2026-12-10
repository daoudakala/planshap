"""
Jetons QR signés (Ed25519) — cahier des charges §20–21.

Format : PS1.<données base64url>.<signature base64url>
  données (33 octets) = id du billet (16) + id de l'événement (16) + version du QR (1)
  signature (64 octets) = Ed25519(données) avec la clé privée du serveur

- Signature : serveur uniquement (QR_SIGNING_PRIVATE_KEY).
- Vérification : serveur, ou app de contrôle hors-ligne avec la clé PUBLIQUE.
  Un jeton valide prouve que le billet a été émis par PLAN SHAP ; l'état
  (déjà utilisé, annulé…) se vérifie ensuite en base ou dans le manifeste hors-ligne.
"""

import base64
import uuid
from dataclasses import dataclass
from functools import lru_cache

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey

from app.core.config import settings
from app.core.exceptions import BusinessRuleError

PREFIX = "PS1"
PAYLOAD_SIZE = 33
SIGNATURE_SIZE = 64


class InvalidQRError(Exception):
    """QR illisible, falsifié ou d'un autre format."""


@dataclass(frozen=True)
class QRPayload:
    ticket_id: uuid.UUID
    event_id: uuid.UUID
    version: int


def _b64encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def _b64decode(text: str) -> bytes:
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))


@lru_cache
def _private_key() -> Ed25519PrivateKey:
    if not settings.QR_SIGNING_PRIVATE_KEY:
        raise BusinessRuleError(
            "Signature des billets non configurée (QR_SIGNING_PRIVATE_KEY)",
            code="qr_not_configured",
        )
    return Ed25519PrivateKey.from_private_bytes(base64.b64decode(settings.QR_SIGNING_PRIVATE_KEY))


@lru_cache
def _public_key() -> Ed25519PublicKey:
    if not settings.QR_SIGNING_PUBLIC_KEY:
        raise BusinessRuleError(
            "Vérification des billets non configurée (QR_SIGNING_PUBLIC_KEY)",
            code="qr_not_configured",
        )
    return Ed25519PublicKey.from_public_bytes(base64.b64decode(settings.QR_SIGNING_PUBLIC_KEY))


def public_key_base64() -> str:
    """Clé publique distribuée aux apps de contrôle (mode hors-ligne)."""
    return settings.QR_SIGNING_PUBLIC_KEY


def sign(ticket_id: uuid.UUID, event_id: uuid.UUID, version: int) -> str:
    if not 1 <= version <= 255:
        raise ValueError("Version de QR hors limites")
    payload = ticket_id.bytes + event_id.bytes + bytes([version])
    signature = _private_key().sign(payload)
    return f"{PREFIX}.{_b64encode(payload)}.{_b64encode(signature)}"


def verify(token: str) -> QRPayload:
    """Lève InvalidQRError si le jeton est mal formé ou si la signature est fausse."""
    try:
        prefix, payload_text, signature_text = token.strip().split(".")
        if prefix != PREFIX:
            raise InvalidQRError("Format de QR inconnu")
        payload = _b64decode(payload_text)
        signature = _b64decode(signature_text)
    except (ValueError, TypeError) as exc:
        raise InvalidQRError("QR illisible") from exc

    if len(payload) != PAYLOAD_SIZE or len(signature) != SIGNATURE_SIZE:
        raise InvalidQRError("QR illisible")

    try:
        _public_key().verify(signature, payload)
    except InvalidSignature as exc:
        raise InvalidQRError("QR non authentique") from exc

    return QRPayload(
        ticket_id=uuid.UUID(bytes=payload[:16]),
        event_id=uuid.UUID(bytes=payload[16:32]),
        version=payload[32],
    )