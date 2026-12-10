"""
Interface commune à tous les prestataires de paiement.

PLAN SHAP n'encaisse pas lui-même (cahier des charges §25) : le prestataire agréé
présente une page de paiement (Orange Money, MTN MoMo, Moov, Wave, carte…)
puis notifie le résultat par webhook.

Ajouter un prestataire = une classe qui implémente PaymentProvider,
déclarée dans registry.py. Aucun autre fichier ne change.
"""

from abc import ABC, abstractmethod
from collections.abc import Mapping
from dataclasses import dataclass, field
from enum import Enum
from typing import Any


class PaymentOutcome(str, Enum):
    SUCCEEDED = "succeeded"
    FAILED = "failed"
    PENDING = "pending"     # notification intermédiaire : rien à faire


@dataclass(frozen=True)
class InitiationRequest:
    order_reference: str            # CMD-2026-XXXXXX
    amount: int                     # FCFA
    currency: str
    description: str                # « 2 billets — Giga Concert Magic System »
    customer_name: str
    customer_phone: str
    customer_email: str | None
    return_url: str                 # où renvoyer l'acheteur après paiement (deep link de l'app)
    notify_url: str                 # webhook PLAN SHAP
    api_base_url: str               # base publique de l'API (utile au prestataire simulé)


@dataclass(frozen=True)
class InitiationResult:
    external_reference: str         # identifiant de la transaction chez le prestataire
    checkout_url: str               # page de paiement à ouvrir dans l'app
    raw: dict[str, Any] = field(default_factory=dict)


@dataclass(frozen=True)
class WebhookNotification:
    event_key: str                  # identifiant unique de la notification (dédoublonnage)
    external_reference: str
    outcome: PaymentOutcome
    fee_amount: int = 0             # frais prélevés par le prestataire (FCFA)
    method: str | None = None       # orange_money, mtn_momo, wave, card…
    failure_reason: str | None = None


@dataclass(frozen=True)
class RefundResult:
    success: bool
    refund_reference: str | None = None
    failure_reason: str | None = None


class InvalidWebhookError(Exception):
    """Notification illisible ou incomplète."""


class PaymentProvider(ABC):
    name: str

    @abstractmethod
    async def initiate(self, request: InitiationRequest) -> InitiationResult:
        """Crée la transaction chez le prestataire et renvoie l'URL de paiement."""

    @abstractmethod
    def verify_signature(self, headers: Mapping[str, str], body: bytes) -> bool:
        """Vérifie que la notification vient bien du prestataire."""

    @abstractmethod
    def parse_notification(self, payload: dict[str, Any]) -> WebhookNotification:
        """Traduit la notification du prestataire dans notre format. Lève InvalidWebhookError."""

    async def fetch_status(self, external_reference: str) -> WebhookNotification | None:
        """
        Interrogation directe du statut (filet de sécurité si un webhook se perd).
        Optionnel : None si le prestataire ne le permet pas.
        """
        return None

    async def refund(self, external_reference: str, amount: int, reason: str) -> RefundResult:
        """
        Remboursement de l'acheteur sur son moyen de paiement.
        Par défaut : non supporté → l'admin effectue le remboursement manuellement.
        """
        return RefundResult(
            success=False,
            failure_reason=f"Remboursement automatique non supporté par {self.name}",
        )