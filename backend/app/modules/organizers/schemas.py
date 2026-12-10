"""Schémas du module organizers."""

import uuid
from datetime import datetime
from typing import Annotated

from pydantic import BaseModel, Field, HttpUrl, field_validator

from app.core.enums import OrganizerMemberRole, OrganizerStatus, VerificationLevel
from app.modules.users.schemas import NormalizedEmail, PhoneNumber

OrganizerName = Annotated[str, Field(min_length=2, max_length=150)]


def _normalize_website(value: str | None) -> str | None:
    if value in (None, ""):
        return None
    return str(HttpUrl(value if "://" in value else f"https://{value}"))


# ----------------------------------------------------------------------
# Sorties
# ----------------------------------------------------------------------

class OrganizerPublicOut(BaseModel):
    """Vitrine publique (« Organisé par … » sur la fiche événement)."""
    id: uuid.UUID
    slug: str
    name: str
    description: str | None
    logo_url: str | None
    city_name: str | None
    is_verified: bool   # niveau ≥ 3 : badge « Organisateur vérifié »


class OrganizerBusinessOut(OrganizerPublicOut):
    """Vue de l'équipe organisatrice (dashboard) et de l'admin."""
    city_id: uuid.UUID | None
    phone: str | None
    whatsapp: str | None
    email: str | None
    website: str | None
    legal_name: str | None
    rccm: str | None
    tax_number: str | None
    verification_level: VerificationLevel
    verification_note: str | None
    verified_at: datetime | None
    can_sell_tickets: bool
    status: OrganizerStatus
    suspension_reason: str | None
    my_role: OrganizerMemberRole | None = None   # None pour un admin
    created_at: datetime
    updated_at: datetime


class OrganizerMemberOut(BaseModel):
    user_id: uuid.UUID
    full_name: str
    phone: str
    email: str | None
    avatar_url: str | None
    role: OrganizerMemberRole
    created_at: datetime


# ----------------------------------------------------------------------
# Entrées
# ----------------------------------------------------------------------

class OrganizerCreate(BaseModel):
    """« Compléter mon profil organisateur »."""
    name: OrganizerName
    description: str | None = Field(None, max_length=3000)
    logo_url: str | None = Field(None, max_length=500)
    city_id: uuid.UUID | None = None

    phone: PhoneNumber | None = None
    whatsapp: PhoneNumber | None = None
    email: NormalizedEmail | None = None
    website: str | None = Field(None, max_length=300)

    legal_name: str | None = Field(None, max_length=200)
    rccm: str | None = Field(None, max_length=50)
    tax_number: str | None = Field(None, max_length=50)

    @field_validator("website")
    @classmethod
    def check_website(cls, value: str | None) -> str | None:
        return _normalize_website(value)


class OrganizerUpdate(BaseModel):
    name: OrganizerName | None = None
    description: str | None = Field(None, max_length=3000)
    logo_url: str | None = Field(None, max_length=500)
    city_id: uuid.UUID | None = None

    phone: PhoneNumber | None = None
    whatsapp: PhoneNumber | None = None
    email: NormalizedEmail | None = None
    website: str | None = Field(None, max_length=300)

    legal_name: str | None = Field(None, max_length=200)
    rccm: str | None = Field(None, max_length=50)
    tax_number: str | None = Field(None, max_length=50)

    @field_validator("website")
    @classmethod
    def check_website(cls, value: str | None) -> str | None:
        return _normalize_website(value)


class OrganizerMemberAdd(BaseModel):
    """Ajout d'un membre par son téléphone ou son e-mail (il doit déjà avoir un compte)."""
    identifier: str = Field(min_length=3, max_length=255)
    role: OrganizerMemberRole = OrganizerMemberRole.CONTROLLER


class OrganizerMemberRoleUpdate(BaseModel):
    role: OrganizerMemberRole


# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

class OrganizerVerificationUpdate(BaseModel):
    level: VerificationLevel
    note: str | None = Field(None, max_length=500)


class OrganizerSuspend(BaseModel):
    reason: str = Field(min_length=5, max_length=500)