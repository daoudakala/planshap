"""
Achats réels pour les tests de finance et de statistiques : commande via l'API, paiement
initié, webhook signé du prestataire simulé (comme test_payments.py).
"""

import uuid

from httpx import AsyncClient

from app.modules.payments.providers.mock import MockProvider

WEBHOOK_URL = "/webhooks/payments/mock"


async def buy(client: AsyncClient, buyer: dict, event, ticket_type, quantity: int = 2) -> dict:  # noqa: ANN001
    """Commande payée (ou gratuite) ; renvoie la commande telle que créée (id, subtotal…)."""
    response = await client.post(
        "/orders",
        headers=buyer,
        json={
            "event_id": str(event.id),
            "items": [{"ticket_type_id": str(ticket_type.id), "quantity": quantity}],
            "idempotency_key": uuid.uuid4().hex,
        },
    )
    assert response.status_code == 201, response.text
    order = response.json()
    if order["is_free"]:
        return order

    init = await client.post(f"/me/orders/{order['id']}/pay", headers=buyer)
    assert init.status_code == 200, init.text
    reference = init.json()["checkout_url"].rstrip("/").rsplit("/", 1)[-1]
    body, headers = MockProvider().build_notification(
        reference=reference, amount=init.json()["amount"], succeeded=True, method="wave"
    )
    webhook = await client.post(WEBHOOK_URL, content=body, headers=headers)
    assert webhook.status_code == 200, webhook.text
    assert webhook.json()["status"] == "succeeded", webhook.text
    return order