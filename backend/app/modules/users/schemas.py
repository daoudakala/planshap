"""
Schémas Pydantic du module users.

Contient aussi le type PhoneNumber (normalisation E.164), réutilisé par auth.
"""

import re
import uuid
from datetime import date, datetime
from typing import Annotated

import phonenumbers
from pydantic import AfterValidator, BaseModel, ConfigDict, EmailStr, Field

from app.core.enums import Language, UserRole, UserStatus

DEFAULT_PHONE_REGION = "CI"


# ----------------------------------------------------------------------
# Types réutilisables
# ----------------------------------------------------------------------

def normalize_phone(value: str) -> str:
    """'07 00 00 00 00' ou '+225 0700000000' → '+2250700000000'."""
    try:
        number = phonenumbers.parse(value, DEFAULT_PHONE_REGION)
    except phonenumbers.NumberParseException as exc:
        raise ValueError("Numéro de téléphone invalide") from exc
    if not phonenumbers.is_valid_number(number):
        raise ValueError("Numéro de téléphone invalide")
    return phonenumbers.format_number(number, phonenumbers.PhoneNumberFormat.E164)


def normalize_email(value: str) -> str:
    return value.strip().lower()


def check_password_strength(value: str) -> str:
    if not re.search(r"[A-Za-z]", value) or not re.search(r"\d", value):
        raise ValueError("Le mot de passe doit contenir au moins une lettre et un chiffre")
    return value


PhoneNumber = Annotated[str, AfterValidator(normalize_phone)]
NormalizedEmail = Annotated[EmailStr, AfterValidator(normalize_email)]
Password = Annotated[
    str,
    Field(min_length=8, max_length=128),
    AfterValidator(check_password_strength),
]
FullName = Annotated[str, Field(min_length=2, max_length=150)]


class ORMModel(BaseModel):
    model_config = ConfigDict(from_attributes=True)


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class UserOut(ORMModel):
    id: uuid.UUID
    phone: str
    email: str | None
    full_name: str
    avatar_url: str | None
    status: UserStatus
    roles: list[UserRole] = Field(validation_alias="role_values")
    phone_verified_at: datetime | None
    email_verified_at: datetime | None
    created_at: datetime


class ProfileOut(ORMModel):
    bio: str | None
    bio_public: bool
    country_code: str | None
    city_id: uuid.UUID | None
    commune_id: uuid.UUID | None
    neighborhood_id: uuid.UUID | None
    city_public: bool
    language: Language
    birth_date: date | None
    preferred_activities: str | None


class MeOut(UserOut):
    """Réponse de GET /me : utilisateur + profil + complétion (écran Profil)."""
    profile: ProfileOut | None
    interest_ids: list[uuid.UUID] = []
    profile_completion: int = Field(0, ge=0, le=100)
    has_password: bool = False        # « Changer le mot de passe » masqué sinon (compte Google seul)
    google_linked: bool = False


class PublicUserOut(BaseModel):
    """Vue publique d'un utilisateur (auteur d'un avis…). Respecte bio_public / city_public."""
    id: uuid.UUID
    full_name: str
    avatar_url: str | None
    bio: str | None = None
    city_name: str | None = None


# ----------------------------------------------------------------------
# Entrées
# ----------------------------------------------------------------------

class UserUpdate(BaseModel):
    """Modification des infos du compte. Le changement de téléphone aura son propre flux (OTP)."""
    full_name: FullName | None = None
    email: NormalizedEmail | None = None
    avatar_url: str | None = Field(None, max_length=500)


class ProfileUpdate(BaseModel):
    bio: str | None = Field(None, max_length=1000)
    bio_public: bool | None = None
    country_code: str | None = Field(None, min_length=2, max_length=2)
    city_id: uuid.UUID | None = None
    commune_id: uuid.UUID | None = None
    neighborhood_id: uuid.UUID | None = None
    city_public: bool | None = None
    language: Language | None = None
    birth_date: date | None = None
    preferred_activities: str | None = Field(None, max_length=500)


class InterestsUpdate(BaseModel):
    interest_ids: list[uuid.UUID] = Field(default_factory=list, max_length=30)


# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

class UserStatusUpdate(BaseModel):
    status: UserStatus
    reason: str | None = Field(None, max_length=500)


class UserRolesUpdate(BaseModel):
    roles: list[UserRole] = Field(min_length=1)


class UserAdminOut(UserOut):
    """Vue admin d'un compte."""
    last_login_at: datetime | None
    updated_at: datetime
    # Valeurs par défaut obligatoires : model_validate(user) les valide AVANT que le service ne les
    # renseigne par model_copy (sans défaut : ValidationError → 500 sur toutes les routes /admin/users)
    has_password: bool = False
    google_linked: bool = False