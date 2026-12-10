"""Schémas du module audit."""

import uuid
from datetime import date, datetime

from pydantic import BaseModel


class AuditLogOut(BaseModel):
    id: uuid.UUID
    actor_id: uuid.UUID | None
    actor_name: str
    actor_roles: list[str]
    action: str
    resource: str
    target_id: uuid.UUID | None
    path_params: dict
    payload: dict | None
    outcome: str
    error_code: str | None
    ip_address: str | None
    user_agent: str | None
    created_at: datetime


class AuditFilters(BaseModel):
    actor_id: uuid.UUID | None = None
    resource: str | None = None
    target_id: uuid.UUID | None = None
    outcome: str | None = None          # success / failure
    date_from: date | None = None
    date_to: date | None = None