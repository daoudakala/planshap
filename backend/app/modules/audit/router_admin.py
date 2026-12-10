"""
Journal d'audit : /api/v1/admin/audit-logs  (cahier des charges §37)

Exemples :
  ?resource=finance                       toutes les actions financières
  ?target_id=<id d'un retrait>            historique complet d'un retrait
  ?actor_id=<id d'un admin>&outcome=failure   tentatives refusées d'un compte
"""

import uuid
from datetime import date

from fastapi import APIRouter, Query

from app.core.deps import AdminUser, DbSession
from app.core.pagination import Page, Pagination
from app.modules.audit import service
from app.modules.audit.schemas import AuditFilters, AuditLogOut

router = APIRouter(prefix="/audit-logs", tags=["Admin · Audit"])


@router.get("", response_model=Page[AuditLogOut])
async def list_audit_logs(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    actor_id: uuid.UUID | None = None,
    resource: str | None = Query(None, description="spaces, events, finance, organizers…"),
    target_id: uuid.UUID | None = None,
    outcome: str | None = Query(None, pattern="^(success|failure)$"),
    date_from: date | None = None,
    date_to: date | None = None,
) -> Page[AuditLogOut]:
    filters = AuditFilters(
        actor_id=actor_id,
        resource=resource,
        target_id=target_id,
        outcome=outcome,
        date_from=date_from,
        date_to=date_to,
    )
    return await service.list_logs(db, filters, pagination)