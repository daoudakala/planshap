"""
Logique d'authentification.

- Inscription (rôles selon le type de compte)
- Connexion e-mail OU téléphone + mot de passe
- Connexion Google
- Rotation des refresh tokens avec détection de réutilisation
- Déconnexion, changement de mot de passe

Les commits sont faits ici (transactions explicites).
"""

import uuid
from datetime import UTC, datetime

from sqlalchemy import or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import ACCOUNT_TYPE_ROLES, AccountType, UserStatus
from app.core.exceptions import (
    BusinessRuleError,
    ConflictError,
    ForbiddenError,
    UnauthorizedError,
)
from app.core.security import (
    create_access_token,
    generate_refresh_token,
    hash_password,
    hash_token,
    password_needs_rehash,
    refresh_token_expiry,
    verify_password,
)
from app.modules.auth.google import verify_google_id_token
from app.modules.auth.schemas import (
    GoogleLoginRequest,
    LoginRequest,
    RegisterRequest,
    TokenPair,
)
from app.modules.users.models import RefreshToken, User, UserProfile, UserRoleAssignment
from app.modules.users.schemas import UserOut, normalize_email, normalize_phone

# Hash factice : on vérifie quand même un mot de passe si l'utilisateur n'existe pas,
# pour que le temps de réponse ne révèle pas l'existence d'un compte.
_DUMMY_HASH = hash_password("dummy-password-for-timing-1")

INVALID_CREDENTIALS = "Identifiants invalides"


class ClientInfo:
    """Contexte de la requête, transmis par le router."""

    def __init__(self, user_agent: str | None = None, ip_address: str | None = None) -> None:
        self.user_agent = (user_agent or "")[:500] or None
        self.ip_address = ip_address


# ----------------------------------------------------------------------
# Outils internes
# ----------------------------------------------------------------------

def _now() -> datetime:
    return datetime.now(UTC)


async def _ensure_unique(db: AsyncSession, phone: str, email: str | None) -> None:
    if await db.scalar(select(User.id).where(User.phone == phone)):
        raise ConflictError("Ce numéro de téléphone est déjà utilisé", code="phone_taken")
    if email and await db.scalar(select(User.id).where(User.email == email)):
        raise ConflictError("Cette adresse e-mail est déjà utilisée", code="email_taken")


def _build_user(
    *,
    account_type: AccountType,
    full_name: str,
    phone: str,
    email: str | None,
    password_hash: str | None,
    google_sub: str | None = None,
    avatar_url: str | None = None,
    email_verified: bool = False,
) -> User:
    user = User(
        full_name=full_name.strip(),
        phone=phone,
        email=email,
        password_hash=password_hash,
        google_sub=google_sub,
        avatar_url=avatar_url,
        status=UserStatus.ACTIVE,
        email_verified_at=_now() if email_verified else None,
    )
    user.roles = [UserRoleAssignment(role=role) for role in ACCOUNT_TYPE_ROLES[account_type]]
    user.profile = UserProfile()
    return user


def _ensure_can_login(user: User) -> None:
    if user.status == UserStatus.SUSPENDED:
        raise ForbiddenError("Ce compte est suspendu", code="account_suspended")
    if user.status == UserStatus.DEACTIVATED:
        raise UnauthorizedError(INVALID_CREDENTIALS, code="invalid_credentials")


async def _issue_tokens(db: AsyncSession, user: User, client: ClientInfo) -> tuple[TokenPair, RefreshToken]:
    """Crée access + refresh token. Ne commit pas : l'appelant s'en charge."""
    access_token = create_access_token(user.id, user.role_values)
    plain_refresh, refresh_hash = generate_refresh_token()

    refresh = RefreshToken(
        id=uuid.uuid4(),
        user_id=user.id,
        token_hash=refresh_hash,
        expires_at=refresh_token_expiry(),
        user_agent=client.user_agent,
        ip_address=client.ip_address,
    )
    db.add(refresh)

    pair = TokenPair(
        access_token=access_token,
        refresh_token=plain_refresh,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=UserOut.model_validate(user),
    )
    return pair, refresh


async def _revoke_all_user_tokens(db: AsyncSession, user_id: uuid.UUID) -> None:
    await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user_id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=_now())
    )


async def _find_by_identifier(db: AsyncSession, identifier: str) -> User | None:
    identifier = identifier.strip()
    if "@" in identifier:
        return await db.scalar(select(User).where(User.email == normalize_email(identifier)))
    try:
        phone = normalize_phone(identifier)
    except ValueError:
        return None
    return await db.scalar(select(User).where(User.phone == phone))


# ----------------------------------------------------------------------
# Cas d'usage
# ----------------------------------------------------------------------

async def register(db: AsyncSession, data: RegisterRequest, client: ClientInfo) -> TokenPair:
    await _ensure_unique(db, data.phone, data.email)

    user = _build_user(
        account_type=data.account_type,
        full_name=data.full_name,
        phone=data.phone,
        email=data.email,
        password_hash=hash_password(data.password),
    )
    db.add(user)
    await db.flush()

    pair, _ = await _issue_tokens(db, user, client)
    user.last_login_at = _now()
    await db.commit()
    return pair


async def login(db: AsyncSession, data: LoginRequest, client: ClientInfo) -> TokenPair:
    user = await _find_by_identifier(db, data.identifier)

    if user is None or not user.password_hash:
        verify_password(data.password, _DUMMY_HASH)
        raise UnauthorizedError(INVALID_CREDENTIALS, code="invalid_credentials")

    if not verify_password(data.password, user.password_hash):
        raise UnauthorizedError(INVALID_CREDENTIALS, code="invalid_credentials")

    _ensure_can_login(user)

    if password_needs_rehash(user.password_hash):
        user.password_hash = hash_password(data.password)

    pair, _ = await _issue_tokens(db, user, client)
    user.last_login_at = _now()
    await db.commit()
    return pair


async def login_with_google(db: AsyncSession, data: GoogleLoginRequest, client: ClientInfo) -> TokenPair:
    identity = await verify_google_id_token(data.id_token)

    # 1. Compte déjà lié à Google
    user = await db.scalar(select(User).where(User.google_sub == identity.sub))

    # 2. Compte existant avec le même e-mail (vérifié par Google) → liaison
    if user is None and identity.email and identity.email_verified:
        user = await db.scalar(select(User).where(User.email == identity.email))
        if user is not None:
            user.google_sub = identity.sub
            if user.email_verified_at is None:
                user.email_verified_at = _now()
            if not user.avatar_url and identity.picture:
                user.avatar_url = identity.picture

    # 3. Nouveau compte : le téléphone est obligatoire
    if user is None:
        if not data.phone:
            raise BusinessRuleError(
                "Un numéro de téléphone est requis pour créer votre compte",
                code="phone_required",
            )
        email = identity.email if identity.email_verified else None
        await _ensure_unique(db, data.phone, email)
        user = _build_user(
            account_type=data.account_type,
            full_name=identity.name or (email or "Utilisateur").split("@")[0],
            phone=data.phone,
            email=email,
            password_hash=None,
            google_sub=identity.sub,
            avatar_url=identity.picture,
            email_verified=bool(email),
        )
        db.add(user)
        await db.flush()

    _ensure_can_login(user)

    pair, _ = await _issue_tokens(db, user, client)
    user.last_login_at = _now()
    await db.commit()
    return pair


async def refresh_tokens(db: AsyncSession, plain_token: str, client: ClientInfo) -> TokenPair:
    token = await db.scalar(
        select(RefreshToken).where(RefreshToken.token_hash == hash_token(plain_token))
    )
    if token is None:
        raise UnauthorizedError("Session invalide", code="invalid_refresh_token")

    # Jeton déjà utilisé (remplacé) → probable vol : on coupe toutes les sessions
    if token.revoked_at is not None:
        if token.replaced_by_id is not None:
            await _revoke_all_user_tokens(db, token.user_id)
            await db.commit()
        raise UnauthorizedError("Session expirée, reconnectez-vous", code="invalid_refresh_token")

    if token.expires_at <= _now():
        raise UnauthorizedError("Session expirée, reconnectez-vous", code="invalid_refresh_token")

    user = await db.get(User, token.user_id)
    if user is None:
        raise UnauthorizedError("Session invalide", code="invalid_refresh_token")
    _ensure_can_login(user)

    pair, new_token = await _issue_tokens(db, user, client)
    # INSERT du nouveau jeton avant l'UPDATE de l'ancien : replaced_by_id référence
    # refresh_tokens.id, et sans relation déclarée l'ORM n'ordonne pas les deux requêtes.
    await db.flush()
    token.revoked_at = _now()
    token.replaced_by_id = new_token.id
    await db.commit()
    return pair


async def logout(db: AsyncSession, plain_token: str) -> None:
    token = await db.scalar(
        select(RefreshToken).where(RefreshToken.token_hash == hash_token(plain_token))
    )
    if token is not None and token.revoked_at is None:
        token.revoked_at = _now()
        await db.commit()


async def logout_all(db: AsyncSession, user: User) -> None:
    await _revoke_all_user_tokens(db, user.id)
    await db.commit()


async def change_password(db: AsyncSession, user: User, current_password: str, new_password: str) -> None:
    if user.password_hash and not verify_password(current_password, user.password_hash):
        raise BusinessRuleError("Mot de passe actuel incorrect", code="wrong_password")

    user.password_hash = hash_password(new_password)
    await _revoke_all_user_tokens(db, user.id)  # déconnecte les autres appareils
    await db.commit()