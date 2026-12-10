"""
Notifications des prestataires : /api/v1/webhooks/payments/...

- POST /webhooks/payments/{provider}        : webhook (signé) d'un prestataire
- GET  /webhooks/payments/mock/checkout/{ref} : page de paiement SIMULÉE (hors production)
- POST /webhooks/payments/mock/checkout/{ref} : choix « Payer » / « Refuser » → vrai webhook signé
"""

import html

from fastapi import APIRouter, Form, Request
from fastapi.responses import HTMLResponse

from app.core.config import settings
from app.core.deps import DbSession
from app.core.enums import PaymentStatus
from app.core.exceptions import NotFoundError
from app.modules.payments import service
from app.modules.payments.providers.mock import SUPPORTED_METHODS, MockProvider
from app.modules.payments.providers.registry import get_provider

router = APIRouter(prefix="/payments", tags=["Webhooks"])

_METHOD_LABELS = {
    "orange_money": "Orange Money",
    "mtn_momo": "MTN MoMo",
    "moov_money": "Moov Money",
    "wave": "Wave",
    "card": "Carte bancaire",
}


# ----------------------------------------------------------------------
# Page de paiement simulée (développement uniquement)
# ----------------------------------------------------------------------

def _page(title: str, body: str) -> HTMLResponse:
    return HTMLResponse(
        f"""<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<style>
  body {{ font-family: system-ui, sans-serif; background: #FAF9F6; margin: 0; padding: 24px; color: #1f1f1f; }}
  .card {{ max-width: 420px; margin: 0 auto; background: #fff; border-radius: 20px; padding: 24px;
          box-shadow: 0 4px 20px rgba(0,0,0,.06); }}
  .badge {{ display: inline-block; background: #FDEDE8; color: #D75639; border-radius: 999px;
           padding: 4px 12px; font-size: 12px; font-weight: 600; }}
  .amount {{ font-size: 32px; font-weight: 700; margin: 16px 0 4px; }}
  select, button, a.btn {{ width: 100%; padding: 14px; border-radius: 999px; font-size: 16px;
          margin-top: 12px; box-sizing: border-box; text-align: center; text-decoration: none; display: block; }}
  select {{ border: 1px solid #e5e5e5; background: #fff; }}
  .pay {{ background: #D75639; color: #fff; border: none; }}
  .refuse {{ background: #fff; color: #1f1f1f; border: 1px solid #e5e5e5; }}
  .muted {{ color: #777; font-size: 14px; }}
</style></head>
<body><div class="card">{body}</div></body></html>"""
    )


def _ensure_mock_allowed() -> MockProvider:
    if settings.is_production:
        raise NotFoundError()
    provider = get_provider(MockProvider.name)
    assert isinstance(provider, MockProvider)
    return provider


@router.get("/mock/checkout/{reference}", response_class=HTMLResponse, include_in_schema=False)
async def mock_checkout(reference: str, db: DbSession) -> HTMLResponse:
    _ensure_mock_allowed()
    payment, order = await service.get_payment_by_reference(db, MockProvider.name, reference)

    if payment.status != PaymentStatus.INITIATED:
        return _page("Paiement", f"<p>Ce paiement est déjà traité ({html.escape(payment.status.value)}).</p>")

    options = "".join(
        f'<option value="{m}">{html.escape(_METHOD_LABELS[m])}</option>' for m in SUPPORTED_METHODS
    )
    amount = f"{payment.amount:,}".replace(",", " ")
    return _page(
        "Paiement simulé",
        f"""
        <span class="badge">SIMULATION — aucun débit réel</span>
        <p class="muted">Commande {html.escape(order.reference)}</p>
        <div class="amount">{amount} FCFA</div>
        <form method="post">
          <select name="method">{options}</select>
          <button class="pay" name="decision" value="pay">Payer</button>
          <button class="refuse" name="decision" value="refuse">Refuser</button>
        </form>
        """,
    )


@router.post("/mock/checkout/{reference}", response_class=HTMLResponse, include_in_schema=False)
async def mock_checkout_decision(
    reference: str,
    request: Request,
    db: DbSession,
    decision: str = Form(...),
    method: str = Form("orange_money"),
) -> HTMLResponse:
    provider = _ensure_mock_allowed()
    payment, _ = await service.get_payment_by_reference(db, MockProvider.name, reference)
    return_url = (payment.provider_response or {}).get("return_url", "")

    # Le « prestataire » envoie sa notification signée : même chemin qu'un vrai webhook
    body, headers = provider.build_notification(
        reference=reference,
        amount=payment.amount,
        succeeded=decision == "pay",
        method=method if method in SUPPORTED_METHODS else "orange_money",
    )
    result = await service.handle_webhook(db, MockProvider.name, headers, body)

    messages = {
        "succeeded": "Paiement accepté. Vos billets sont disponibles dans « Mes billets ».",
        "refund_required": "Paiement reçu, mais les places ont été vendues entre-temps : "
                           "vous serez remboursé.",
        "failed": "Paiement refusé. Vous pouvez réessayer depuis l'application.",
    }
    message = messages.get(result, f"Résultat : {result}")
    back = f'<a class="btn pay" href="{html.escape(return_url)}">Retour à l\'application</a>' if return_url else ""
    return _page("Paiement", f"<p>{html.escape(message)}</p>{back}")


# ----------------------------------------------------------------------
# Webhook des prestataires (déclaré après les routes /mock/… plus précises)
# ----------------------------------------------------------------------

@router.post("/{provider_name}")
async def payment_webhook(provider_name: str, request: Request, db: DbSession) -> dict[str, str]:
    """Signature vérifiée, notification dédoublonnée, commande confirmée ou en échec."""
    body = await request.body()
    headers = {k.lower(): v for k, v in request.headers.items()}
    result = await service.handle_webhook(db, provider_name, headers, body)
    return {"status": result}