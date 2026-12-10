"""
Administration de la billetterie : /api/v1/admin/orders/...
(§32 « Gestion billets » : ventes, contrôles, anomalies)

?refund_required=true : paiements tardifs reçus sans place disponible (à rembourser).
Les remboursements et annulations seront exécutés par le module finance.
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import OrderStatus
from app.core.pagination import Page, Pagination
from app.modules.ticketing import order_service
from app.modules.ticketing.schemas import OrderBusinessOut

router = APIRouter(prefix="/orders", tags=["Admin · Billetterie"])


@router.get("", response_model=Page[OrderBusinessOut])
async def list_orders(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: OrderStatus | None = None,
    event_id: uuid.UUID | None = None,
    reference: str | None = None,
    refund_required: bool = False,
) -> Page[OrderBusinessOut]:
    return await order_service.admin_list_orders(
        db,
        pagination,
        status=status_filter,
        event_id=event_id,
        reference=reference,
        refund_required=refund_required,
    )


@router.get("/{order_id}", response_model=OrderBusinessOut)
async def get_order(order_id: uuid.UUID, _: AdminUser, db: DbSession) -> OrderBusinessOut:
    return await order_service.admin_get_order(db, order_id)