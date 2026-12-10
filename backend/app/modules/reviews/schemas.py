"""Schémas du module reviews."""

import uuid
from datetime import datetime
from enum import Enum

from pydantic import BaseModel, Field, field_validator

from app.core.enums import ReportReason, ReportStatus, ReviewStatus
from app.core.pagination import Page


# ----------------------------------------------------------------------
# Sorties publiques
# ----------------------------------------------------------------------

class ReviewAuthorOut(BaseModel):
    id: uuid.UUID
    display_name: str
    initials: str              # pastille « AM » quand il n'y a pas de photo
    avatar_url: str | None


class ReviewOut(BaseModel):
    id: uuid.UUID
    rating: int
    comment: str | None
    author: ReviewAuthorOut
    is_mine: bool = False
    created_at: datetime
    updated_at: datetime


class RatingBucket(BaseModel):
    stars: int = Field(ge=1, le=5)
    count: int


class RatingSummaryOut(BaseModel):
    """Bloc « Avis des visiteurs » : moyenne, nombre et barres 5 → 1."""
    average: float             # arrondi à 1 décimale
    count: int
    distribution: list[RatingBucket]   # toujours 5 éléments, de 5 à 1 étoile


class SpaceReviewsOut(BaseModel):
    summary: RatingSummaryOut
    my_review: ReviewOut | None = None   # renseigné pour un utilisateur connecté
    reviews: Page[ReviewOut]


# ----------------------------------------------------------------------
# Entrées utilisateur
# ----------------------------------------------------------------------

class ReviewUpsert(BaseModel):
    rating: int = Field(ge=1, le=5)
    comment: str | None = Field(None, max_length=1000)

    @field_validator("comment")
    @classmethod
    def clean_comment(cls, value: str | None) -> str | None:
        if value is None:
            return None
        value = value.strip()
        return value or None


class ReviewReportCreate(BaseModel):
    reason: ReportReason
    comment: str | None = Field(None, max_length=500)


# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

class ReviewAdminOut(ReviewOut):
    space_id: uuid.UUID
    space_name: str
    space_slug: str
    status: ReviewStatus
    open_report_count: int
    hidden_reason: str | None
    hidden_at: datetime | None


class ReportAdminOut(BaseModel):
    id: uuid.UUID
    reason: ReportReason
    comment: str | None
    status: ReportStatus
    reporter_id: uuid.UUID
    created_at: datetime
    resolved_at: datetime | None
    review: ReviewAdminOut


class ReportDecision(str, Enum):
    HIDE_REVIEW = "hide_review"   # signalement fondé → avis masqué
    DISMISS = "dismiss"           # signalement rejeté → avis maintenu (rétabli s'il était masqué)


class ReportResolve(BaseModel):
    decision: ReportDecision
    note: str | None = Field(None, max_length=500, description="Motif, si l'avis est masqué")


class ReviewHide(BaseModel):
    reason: str = Field(min_length=3, max_length=500)