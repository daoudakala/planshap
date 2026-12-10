"""
Primitives de sécurité :
- hachage des mots de passe (argon2id)
- jetons d'accès JWT (courte durée)
- refresh tokens opaques (aléatoires, stockés uniquement sous forme de hash SHA-256)

Aucune dépendance HTTP ici : les erreurs sont converties en 401 par core/deps.py.
"""

import hashlib
import secrets
import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError

from app.core.config import settings

_password_hasher = PasswordHasher()  # argon2id, paramètres recommandés par défaut

ACCESS_TOKEN_TYPE = "access"


class InvalidTokenError(Exception):
    """Jeton absent, expiré, mal signé ou de mauvais type."""


# ----------------------------------------------------------------------
# Mots de passe
# ----------------------------------------------------------------------

def hash_password(password: str) -> str:
    return _password_hasher.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return _password_hasher.verify(password_hash, password)
    except (VerifyMismatchError, VerificationError, InvalidHashError):
        return False


def password_needs_rehash(password_hash: str) -> bool:
    """True si les paramètres argon2 ont évolué : re-hacher au prochain login."""
    return _password_hasher.check_needs_rehash(password_hash)


# ----------------------------------------------------------------------
# Jetons d'accès (JWT)
# ----------------------------------------------------------------------

def create_access_token(
    user_id: uuid.UUID,
    roles: list[str],
    extra_claims: dict[str, Any] | None = None,
) -> str:
    now = datetime.now(UTC)
    payload: dict[str, Any] = {
        "sub": str(user_id),
        "roles": roles,
        "type": ACCESS_TOKEN_TYPE,
        "iat": now,
        "exp": now + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES),
        "jti": uuid.uuid4().hex,
    }
    if extra_claims:
        payload.update(extra_claims)
    return jwt.encode(payload, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM)


def decode_access_token(token: str) -> dict[str, Any]:
    try:
        payload = jwt.decode(
            token,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM],
            options={"require": ["sub", "exp", "iat", "type"]},
        )
    except jwt.PyJWTError as exc:
        raise InvalidTokenError(str(exc)) from exc

    if payload.get("type") != ACCESS_TOKEN_TYPE:
        raise InvalidTokenError("Type de jeton invalide")
    return payload


# ----------------------------------------------------------------------
# Refresh tokens (opaques)
# ----------------------------------------------------------------------

def generate_refresh_token() -> tuple[str, str]:
    """
    Retourne (jeton_en_clair, hash).
    Le jeton en clair est envoyé une seule fois au client ;
    seul le hash est stocké dans refresh_tokens.
    """
    token = secrets.token_urlsafe(48)
    return token, hash_token(token)


def hash_token(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def refresh_token_expiry() -> datetime:
    return datetime.now(UTC) + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)


# ----------------------------------------------------------------------
# Codes à usage unique (vérification téléphone/e-mail, mot de passe oublié)
# ----------------------------------------------------------------------

def generate_otp(length: int = 6) -> str:
    return "".join(secrets.choice("0123456789") for _ in range(length))