"""Schémas du module finance."""

import uuid
from datetime import datetime
from decimal import Decimal
from enum import Enum

from pydantic import AwareDatetime, BaseModel, Field, model_validator

from app.core.enums import (
    LedgerEntryType,
    PayoutMethodStatus,
    PayoutMethodType,
    WithdrawalStatus,
)
from app.modules.users.schemas import PhoneNumber


# ----------------------------------------------------------------------
# Soldes et tableau de bord (§22–23)
# ----------------------------------------------------------------------

class BalanceOut(BaseModel):
    """
    Exemple du cahier des charges :
      Ventes brutes 8 500 000 · Commission 425 000 · Frais … · Disponible … · Retraits … · Solde …
    """
    gross_sales: int              # ventes brutes
    commission: int               # commission PLAN SHAP (nette des commissions rendues)
    payment_fees: int             # frais des prestataires
    refunds: int                  # remboursements aux acheteurs
    adjustments: int              # corrections admin (±)
    net_earned: int               # gains nets (avant retraits)
    pending: int                  # en attente (événements à venir ou terminés depuis < délai)
    available: int                # disponible au retrait
    withdrawn: int                # retraits effectués
    withdrawals_in_progress: int  # retraits demandés / en traitement
    currency: str = "XOF"
    funds_hold_hours: int


class EventFinanceOut(BaseModel):
    event_id: uuid.UUID
    title: str
    starts_at: datetime
    ends_at: datetime
    tickets_sold: int
    gross_sales: int
    commission: int
    payment_fees: int
    refunds: int
    net: int
    funds_available_at: datetime      # fin de l'événement + délai
    is_available: bool


class LedgerEntryOut(BaseModel):
    id: uuid.UUID
    type: LedgerEntryType
    amount: int
    description: str
    event_id: uuid.UUID | None
    order_id: uuid.UUID | None
    withdrawal_id: uuid.UUID | None
    created_at: datetime


# ----------------------------------------------------------------------
# Moyens de retrait
# ----------------------------------------------------------------------

class PayoutMethodCreate(BaseModel):
    type: PayoutMethodType
    provider_name: str = Field(min_length=2, max_length=80)
    account_holder: str = Field(min_length=2, max_length=150)
    phone: PhoneNumber | None = None
    account_number: str | None = Field(None, min_length=8, max_length=50)
    is_default: bool = False

    @model_validator(mode="after")
    def check(self) -> "PayoutMethodCreate":
        if self.type == PayoutMethodType.MOBILE_MONEY and not self.phone:
            raise ValueError("Le numéro Mobile Money est requis")
        if self.type == PayoutMethodType.BANK_TRANSFER and not self.account_number:
            raise ValueError("Le numéro de compte (RIB / IBAN) est requis")
        return self


class PayoutMethodOut(BaseModel):
    """Coordonnées toujours masquées dans les réponses (ex. +225 07 •• •• 42 12)."""
    id: uuid.UUID
    type: PayoutMethodType
    provider_name: str
    account_holder: str
    masked_details: str
    status: PayoutMethodStatus
    is_default: bool
    verified_at: datetime | None
    created_at: datetime


class PayoutMethodAdminOut(PayoutMethodOut):
    """Vue admin : coordonnées complètes, nécessaires pour effectuer le virement."""
    organizer_id: uuid.UUID
    organizer_name: str
    phone: str | None
    account_number: str | None


# ----------------------------------------------------------------------
# Retraits (§26)
# ----------------------------------------------------------------------

class WithdrawalCreate(BaseModel):
    amount: int = Field(gt=0, le=1_000_000_000)
    payout_method_id: uuid.UUID
    note: str | None = Field(None, max_length=500)


class WithdrawalOut(BaseModel):
    id: uuid.UUID
    reference: str
    amount: int
    status: WithdrawalStatus
    payout_method: dict          # copie masquée au moment de la demande
    external_reference: str | None
    failure_reason: str | None
    note: str | None
    created_at: datetime
    processing_at: datetime | None
    completed_at: datetime | None
    closed_at: datetime | None


class WithdrawalAdminOut(WithdrawalOut):
    organizer_id: uuid.UUID
    organizer_name: str
    payout_details: dict          # coordonnées complètes (pour effectuer le transfert)
    requested_by_name: str


class WithdrawalAction(str, Enum):
    START = "start"          # pending → processing
    COMPLETE = "complete"    # processing → completed (référence du transfert obligatoire)
    FAIL = "fail"            # pending / processing → failed (montant restitué)
    CANCEL = "cancel"        # pending → cancelled (montant restitué)


class WithdrawalProcess(BaseModel):
    action: WithdrawalAction
    external_reference: str | None = Field(None, max_length=100)
    reason: str | None = Field(None, max_length=1000)

    @model_validator(mode="after")
    def check(self) -> "WithdrawalProcess":
        if self.action == WithdrawalAction.COMPLETE and not self.external_reference:
            raise ValueError("La référence du transfert est obligatoire pour valider un retrait")
        if self.action in (WithdrawalAction.FAIL, WithdrawalAction.CANCEL) and not self.reason:
            raise ValueError("Le motif est obligatoire")
        return self


# ----------------------------------------------------------------------
# Administration : commissions, ajustements, remboursements
# ----------------------------------------------------------------------

class CommissionRuleCreate(BaseModel):
    organizer_id: uuid.UUID | None = None
    event_id: uuid.UUID | None = None
    percent: Decimal = Field(ge=0, le=50, max_digits=5, decimal_places=2)
    fixed_per_ticket: int = Field(0, ge=0, le=100_000)
    valid_from: AwareDatetime | None = None
    valid_until: AwareDatetime | None = None
    label: str | None = Field(None, max_length=200)

    @model_validator(mode="after")
    def check(self) -> "CommissionRuleCreate":
        if self.organizer_id and self.event_id:
            raise ValueError("Une règle porte soit sur un organisateur, soit sur un événement")
        if self.valid_from and self.valid_until and self.valid_until <= self.valid_from:
            raise ValueError("La fin de validité doit être postérieure au début")
        return self


class CommissionRuleOut(BaseModel):
    id: uuid.UUID
    scope: str                     # global / organizer / event
    organizer_id: uuid.UUID | None
    event_id: uuid.UUID | None
    percent: Decimal
    fixed_per_ticket: int
    valid_from: datetime | None
    valid_until: datetime | None
    is_active: bool
    label: str | None
    created_at: datetime
    # Affichage (dashboard) : organisateur visé (ou organisateur de l'événement visé), titre de l'événement
    organizer_name: str | None = None
    event_title: str | None = None


class AdjustmentCreate(BaseModel):
    organizer_id: uuid.UUID
    amount: int = Field(description="Signé : positif = crédit, négatif = débit")
    description: str = Field(min_length=10, max_length=300)
    event_id: uuid.UUID | None = None

    @model_validator(mode="after")
    def check(self) -> "AdjustmentCreate":
        if self.amount == 0:
            raise ValueError("Le montant ne peut pas être nul")
        return self


class RefundRequest(BaseModel):
    reason: str = Field(min_length=5, max_length=500)
    # True : l'admin a déjà remboursé l'acheteur hors plateforme (prestataire sans remboursement automatique)
    manual: bool = False


class RefundOut(BaseModel):
    order_id: uuid.UUID
    order_reference: str
    refunded_amount: int
    tickets_refunded: int
    provider_reference: str | None


class EventRefundOut(BaseModel):
    event_id: uuid.UUID
    orders_refunded: int
    total_refunded: int
    failures: list[str]           # références des commandes en échec (à reprendre)