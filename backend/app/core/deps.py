"""
Dépendances FastAPI partagées :
- session de base de données
- utilisateur courant (obligatoire ou optionnel)
- contrôle des rôles
- informations client (IP, user-agent)

Les vérifications d'appartenance (« cet espace est-il à moi ? ») sont dans core/permissions.py.
"""

import uuid
from collections.abc import Awaitable, Callable
from typing import Annotated

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.enums import UserRole, UserStatus
from app.core.exceptions import ForbiddenError, UnauthorizedError
from app.core.security import InvalidTokenError, decode_access_token
from app.modules.auth.service import ClientInfo
from app.modules.users.models import User

_bearer = HTTPBearer(auto_error=False)

DbSession = Annotated[AsyncSession, Depends(get_db)]
BearerCredentials = Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)]


# ----------------------------------------------------------------------
# Utilisateur courant
# ----------------------------------------------------------------------

async def _load_user_from_token(db: AsyncSession, token: str) -> User:
    try:
        payload = decode_access_token(token)
        user_id = uuid.UUID(payload["sub"])
    except (InvalidTokenError, ValueError) as exc:
        raise UnauthorizedError("Session invalide ou expirée", code="invalid_token") from exc

    # La base fait foi (statut et rôles à jour, même si le jeton est plus ancien)
    user = await db.get(User, user_id)
    if user is None or user.status == UserStatus.DEACTIVATED:
        raise UnauthorizedError("Session invalide ou expirée", code="invalid_token")
    if user.status == UserStatus.SUSPENDED:
        raise ForbiddenError("Ce compte est suspendu", code="account_suspended")
    return user


async def get_current_user(db: DbSession, credentials: BearerCredentials) -> User:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise UnauthorizedError()
    return await _load_user_from_token(db, credentials.credentials)


async def get_optional_user(db: DbSession, credentials: BearerCredentials) -> User | None:
    """
    Pour les routes publiques (« Continuer sans compte »).
    Un jeton absent ou expiré ne bloque pas la consultation : on traite en anonyme.
    """
    if credentials is None:
        return None
    try:
        return await _load_user_from_token(db, credentials.credentials)
    except (UnauthorizedError, ForbiddenError):
        return None


CurrentUser = Annotated[User, Depends(get_current_user)]
OptionalUser = Annotated[User | None, Depends(get_optional_user)]


# ----------------------------------------------------------------------
# Rôles
# ----------------------------------------------------------------------

def require_roles(*roles: UserRole) -> Callable[[User], Awaitable[User]]:
    """
    Usage :
        AdminUser = Annotated[User, Depends(require_roles(UserRole.ADMIN))]
    super_admin passe toujours.
    """

    async def checker(user: CurrentUser) -> User:
        if user.has_role(UserRole.SUPER_ADMIN) or user.has_role(*roles):
            return user
        raise ForbiddenError("Vous n'avez pas les droits nécessaires", code="insufficient_role")

    return checker


AdminUser = Annotated[User, Depends(require_roles(UserRole.ADMIN))]
SuperAdminUser = Annotated[User, Depends(require_roles(UserRole.SUPER_ADMIN))]
OrganizerUser = Annotated[User, Depends(require_roles(UserRole.ORGANIZER))]
SpaceManagerUser = Annotated[User, Depends(require_roles(UserRole.SPACE_MANAGER))]
BusinessUser = Annotated[
    User, Depends(require_roles(UserRole.ORGANIZER, UserRole.SPACE_MANAGER))
]


# ----------------------------------------------------------------------
# Contexte client
# ----------------------------------------------------------------------

def get_client_ip(request: Request) -> str | None:
    # Render (et la plupart des hébergeurs) placent l'IP réelle dans X-Forwarded-For
    forwarded = request.headers.get("x-forwarded-for")
    if forwarded:
        return forwarded.split(",")[0].strip()
    return request.client.host if request.client else None


def get_client_info(request: Request) -> ClientInfo:
    return ClientInfo(
        user_agent=request.headers.get("user-agent"),
        ip_address=get_client_ip(request),
    )


Client = Annotated[ClientInfo, Depends(get_client_info)]