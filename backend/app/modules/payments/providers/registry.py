"""
Sélection du prestataire de paiement.

Le prestataire actif est choisi par PAYMENT_PROVIDER (.env).
Les webhooks arrivent sur /webhooks/payments/{nom} : get_provider(nom) retrouve
le bon prestataire, même si l'actif a changé entre-temps (transactions en cours).

Pour ajouter un prestataire agréé :
  1. créer providers/<nom>.py (classe implémentant PaymentProvider) ;
  2. l'ajouter dans _PROVIDERS ci-dessous ;
  3. PAYMENT_PROVIDER=<nom> dans .env.
"""

from app.core.config import settings
from app.core.exceptions import BadRequestError, NotFoundError
from app.modules.payments.providers.base import PaymentProvider
from app.modules.payments.providers.mock import MockProvider

_PROVIDERS: dict[str, PaymentProvider] = {
    MockProvider.name: MockProvider(),
}


def get_provider(name: str) -> PaymentProvider:
    provider = _PROVIDERS.get(name)
    if provider is None:
        raise NotFoundError(f"Prestataire de paiement inconnu : {name}", code="unknown_provider")
    if provider.name == MockProvider.name and settings.is_production:
        raise BadRequestError("Le paiement simulé est interdit en production", code="mock_forbidden")
    return provider


def get_active_provider() -> PaymentProvider:
    return get_provider(settings.PAYMENT_PROVIDER)