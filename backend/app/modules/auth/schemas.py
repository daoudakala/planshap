"""Schémas d'entrée/sortie de l'authentification."""

from pydantic import BaseModel, Field

from app.core.enums import AccountType
from app.modules.users.schemas import (
    FullName,
    NormalizedEmail,
    Password,
    PhoneNumber,
    UserOut,
)


class RegisterRequest(BaseModel):
    account_type: AccountType = AccountType.VISITOR
    full_name: FullName
    phone: PhoneNumber
    email: NormalizedEmail | None = None
    password: Password


class LoginRequest(BaseModel):
    """identifier = e-mail ou numéro de téléphone."""
    identifier: str = Field(min_length=3, max_length=255)
    password: str = Field(min_length=1, max_length=128)


class GoogleLoginRequest(BaseModel):
    """
    Premier passage avec Google : le téléphone est obligatoire.
    Si absent pour un nouveau compte → erreur 'phone_required',
    l'app demande le numéro puis renvoie la requête.
    """
    id_token: str
    account_type: AccountType = AccountType.VISITOR
    phone: PhoneNumber | None = None


class RefreshRequest(BaseModel):
    refresh_token: str = Field(min_length=20, max_length=200)


class ChangePasswordRequest(BaseModel):
    current_password: str = Field(min_length=1, max_length=128)
    new_password: Password


class TokenPair(BaseModel):
    access_token: str
    # null pour le dashboard Web (en-tête X-PlanShap-Client: web) : refresh token en cookie HttpOnly
    refresh_token: str | None
    token_type: str = "bearer"
    expires_in: int  # secondes de validité de l'access token
    user: UserOut