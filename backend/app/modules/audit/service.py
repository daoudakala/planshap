"""Consultation du journal d'audit (lecture seule)."""

from datetime import datetime, time, timedelta

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.filters import local_tz
from app.core.pagination import Page, PaginationParams, paginate
from app.modules.audit.models import AuditLog
from app.modules.audit.schemas import AuditFilters, AuditLogOut


async def list_logs(
    db: AsyncSession, filters: AuditFilters, pagination: PaginationParams
) -> Page[AuditLogOut]:
    query = select(AuditLog)
    if filters.actor_id:
        query = query.where(AuditLog.actor_id == filters.actor_id)
    if filters.resource:
        query = query.where(AuditLog.resource == filters.resource)
    if filters.target_id:
        query = query.where(AuditLog.target_id == filters.target_id)
    if filters.outcome:
        query = query.where(AuditLog.outcome == filters.outcome)
    if filters.date_from:
        query = query.where(AuditLog.created_at >= datetime.combine(filters.date_from, time(0), tzinfo=local_tz()))
    if filters.date_to:
        end = datetime.combine(filters.date_to + timedelta(days=1), time(0), tzinfo=local_tz())
        query = query.where(AuditLog.created_at < end)

    logs, total = await paginate(db, query.order_by(AuditLog.created_at.desc(), AuditLog.id), pagination)
    return Page.build(
        [
            AuditLogOut(
                id=log.id,
                actor_id=log.actor_id,
                actor_name=log.actor_name,
                actor_roles=log.actor_roles,
                action=log.action,
                resource=log.resource,
                target_id=log.target_id,
                path_params=log.path_params or {},
                payload=log.payload,
                outcome=log.outcome,
                error_code=log.error_code,
                ip_address=log.ip_address,
                user_agent=log.user_agent,
                created_at=log.created_at,
            )
            for log in logs
        ],
        total,
        pagination,
    )