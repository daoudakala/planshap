"""
Administration des paiements : /api/v1/admin/payments/...
(§32 « Gestion paiements » : transactions, statuts, anomalies)
"""

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import PaymentStatus
from app.core.pagination import Page, Pagination
from app.modules.payments import service
from app.modules.payments.schemas import PaymentAdminOut

router = APIRouter(prefix="/payments", tags=["Admin · Paiements"])


@router.get("", response_model=Page[PaymentAdminOut])
async def list_payments(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: PaymentStatus | None = None,
    provider: str | None = None,
    order_reference: str | None = None,
) -> Page[PaymentAdminOut]:
    return await service.admin_list_payments(
        db, pagination, status=status_filter, provider=provider, order_reference=order_reference
    )