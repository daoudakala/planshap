"""
Paiement d'une commande par l'acheteur :
- POST /api/v1/me/orders/{order_id}/pay      → URL de la page de paiement du prestataire
- GET  /api/v1/me/orders/{order_id}/payment  → suivi au retour dans l'app
"""

import uuid

from fastapi import APIRouter, Depends, Request

from app.core.config import settings
from app.core.deps import CurrentUser, DbSession
from app.core.rate_limit import rate_limit
from app.modules.payments import service
from app.modules.payments.schemas import PaymentInitOut, PaymentStatusOut

router = APIRouter(prefix="/me/orders", tags=["Paiement"])


def _public_base_url(request: Request) -> str:
    """Base publique de l'API (derrière le proxy de Render : en-têtes X-Forwarded-*)."""
    proto = request.headers.get("x-forwarded-proto", request.url.scheme)
    host = request.headers.get("x-forwarded-host", request.headers.get("host", request.url.netloc))
    return f"{proto}://{host}"


@router.post(
    "/{order_id}/pay",
    response_model=PaymentInitOut,
    dependencies=[Depends(rate_limit("payment", settings.RATE_LIMIT_PAYMENT))],
)
async def pay_order(
    order_id: uuid.UUID, request: Request, user: CurrentUser, db: DbSession
) -> PaymentInitOut:
    """L'app ouvre checkout_url ; un second appel renvoie la même page."""
    return await service.initiate_payment(db, user, order_id, _public_base_url(request))


@router.get("/{order_id}/payment", response_model=PaymentStatusOut)
async def get_payment_status(order_id: uuid.UUID, user: CurrentUser, db: DbSession) -> PaymentStatusOut:
    """À appeler au retour de la page de paiement (et toutes les quelques secondes si en attente)."""
    return await service.get_payment_status(db, user, order_id)