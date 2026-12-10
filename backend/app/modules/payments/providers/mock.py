"""
Prestataire SIMULÉ (développement et tests uniquement — refusé en production par config.py).

Parcours identique à un vrai prestataire :
1. initiate() renvoie une URL de paiement :
     {api}/api/v1/webhooks/payments/mock/checkout/{référence}
2. Cette page (servie par payments/webhooks.py) propose « Payer » / « Refuser ».
3. Le clic envoie un VRAI webhook signé (HMAC-SHA256, PAYMENT_WEBHOOK_SECRET)
   sur /api/v1/webhooks/payments/mock, traité comme celui d'un vrai prestataire.

Frais simulés : 2 % du montant (pour vérifier le calcul du net organisateur).
Remboursement simulé : toujours accepté.
"""

import hashlib
import hmac
import json
import uuid
from collections.abc import Mapping
from decimal import ROUND_HALF_UP, Decimal
from typing import Any

from app.core.config import settings
from app.modules.payments.providers.base import (
    InitiationRequest,
    InitiationResult,
    InvalidWebhookError,
    PaymentOutcome,
    PaymentProvider,
    RefundResult,
    WebhookNotification,
)

SIGNATURE_HEADER = "x-mock-signature"
SIMULATED_FEE_PERCENT = Decimal("2")
SUPPORTED_METHODS = ("orange_money", "mtn_momo", "moov_money", "wave", "card")


def _sign(body: bytes) -> str:
    return hmac.new(settings.PAYMENT_WEBHOOK_SECRET.encode(), body, hashlib.sha256).hexdigest()


def simulated_fee(amount: int) -> int:
    return int((Decimal(amount) * SIMULATED_FEE_PERCENT / 100).quantize(Decimal(1), rounding=ROUND_HALF_UP))


class MockProvider(PaymentProvider):
    name = "mock"

    async def initiate(self, request: InitiationRequest) -> InitiationResult:
        reference = f"MOCK-{uuid.uuid4().hex[:16].upper()}"
        checkout_url = (
            f"{request.api_base_url.rstrip('/')}{settings.API_V1_PREFIX}"
            f"/webhooks/payments/mock/checkout/{reference}"
        )
        return InitiationResult(
            external_reference=reference,
            checkout_url=checkout_url,
            raw={
                "simulated": True,
                "order_reference": request.order_reference,
                "amount": request.amount,
                "return_url": request.return_url,
            },
        )

    def verify_signature(self, headers: Mapping[str, str], body: bytes) -> bool:
        received = headers.get(SIGNATURE_HEADER, "")
        return bool(received) and hmac.compare_digest(received, _sign(body))

    def parse_notification(self, payload: dict[str, Any]) -> WebhookNotification:
        try:
            outcome = PaymentOutcome(payload["status"])
            return WebhookNotification(
                event_key=str(payload["event_id"]),
                external_reference=str(payload["reference"]),
                outcome=outcome,
                fee_amount=int(payload.get("fee", 0)),
                method=payload.get("method"),
                failure_reason=payload.get("failure_reason"),
            )
        except (KeyError, ValueError, TypeError) as exc:
            raise InvalidWebhookError("Notification simulée incomplète") from exc

    async def refund(self, external_reference: str, amount: int, reason: str) -> RefundResult:
        return RefundResult(success=True, refund_reference=f"MOCKREF-{uuid.uuid4().hex[:12].upper()}")

    # ------------------------------------------------------------------
    # Spécifique au simulateur : fabrique la notification que le
    # « prestataire » enverrait après le choix de l'acheteur.
    # ------------------------------------------------------------------

    def build_notification(
        self, *, reference: str, amount: int, succeeded: bool, method: str
    ) -> tuple[bytes, dict[str, str]]:
        payload = {
            "event_id": f"evt_{uuid.uuid4().hex}",
            "reference": reference,
            "status": PaymentOutcome.SUCCEEDED.value if succeeded else PaymentOutcome.FAILED.value,
            "method": method,
            "fee": simulated_fee(amount) if succeeded else 0,
            "failure_reason": None if succeeded else "Paiement refusé par l'acheteur (simulation)",
        }
        body = json.dumps(payload, separators=(",", ":")).encode()
        return body, {SIGNATURE_HEADER: _sign(body), "content-type": "application/json"}