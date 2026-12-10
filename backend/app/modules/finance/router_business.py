"""
Espace financier de l'organisateur : /api/v1/business/organizers/{organizer_id}/finance/...
(cahier des charges §22, §23, §26)

  GET    /balance                          solde (ventes, commission, frais, disponible, retraits…)
  GET    /events                           détail par événement
  GET    /ledger                           historique des mouvements
  GET    /payout-methods                   moyens de retrait (masqués)
  POST   /payout-methods                   ajouter (propriétaire) — vérifié ensuite par PLAN SHAP
  PUT    /payout-methods/{id}/default      définir par défaut (propriétaire)
  DELETE /payout-methods/{id}              désactiver (propriétaire)
  GET    /withdrawals                      historique des retraits
  POST   /withdrawals                      demander un retrait (propriétaire)
  POST   /withdrawals/{id}/cancel          annuler une demande en attente (propriétaire)

Consultation : propriétaire et gestionnaires. Argent : propriétaire uniquement.
"""

import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, status

from app.core.deps import CurrentUser, DbSession
from app.core.enums import LedgerEntryType
from app.core.pagination import Page, Pagination
from app.core.permissions import ORGANIZER_MANAGERS, ensure_organizer_access
from app.modules.finance import ledger, withdrawal_service
from app.modules.finance.schemas import (
    BalanceOut,
    EventFinanceOut,
    LedgerEntryOut,
    PayoutMethodCreate,
    PayoutMethodOut,
    WithdrawalCreate,
    WithdrawalOut,
)

router = APIRouter(prefix="/organizers/{organizer_id}/finance", tags=["Business · Finance"])


async def _finance_access(organizer_id: uuid.UUID, user: CurrentUser, db: DbSession) -> uuid.UUID:
    """Propriétaires et gestionnaires peuvent consulter les finances de l'organisateur."""
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    return organizer_id


OrganizerFinanceAccess = Annotated[uuid.UUID, Depends(_finance_access)]


# --- Soldes et historique ---

@router.get("/balance", response_model=BalanceOut)
async def get_balance(organizer_id: OrganizerFinanceAccess, db: DbSession) -> BalanceOut:
    return await ledger.compute_balance(db, organizer_id)


@router.get("/events", response_model=Page[EventFinanceOut])
async def list_event_finances(
    organizer_id: OrganizerFinanceAccess, db: DbSession, pagination: Pagination
) -> Page[EventFinanceOut]:
    return await ledger.event_finances(db, organizer_id, pagination)


@router.get("/ledger", response_model=Page[LedgerEntryOut])
async def list_ledger(
    organizer_id: OrganizerFinanceAccess,
    db: DbSession,
    pagination: Pagination,
    type_filter: LedgerEntryType | None = None,
    event_id: uuid.UUID | None = None,
) -> Page[LedgerEntryOut]:
    return await ledger.list_entries(db, organizer_id, pagination, type_=type_filter, event_id=event_id)


# --- Moyens de retrait ---

@router.get("/payout-methods", response_model=list[PayoutMethodOut])
async def list_payout_methods(organizer_id: uuid.UUID, user: CurrentUser, db: DbSession) -> list[PayoutMethodOut]:
    return await withdrawal_service.list_payout_methods(db, user, organizer_id)


@router.post("/payout-methods", response_model=PayoutMethodOut, status_code=status.HTTP_201_CREATED)
async def create_payout_method(
    organizer_id: uuid.UUID, data: PayoutMethodCreate, user: CurrentUser, db: DbSession
) -> PayoutMethodOut:
    return await withdrawal_service.create_payout_method(db, user, organizer_id, data)


@router.put("/payout-methods/{method_id}/default", response_model=list[PayoutMethodOut])
async def set_default_payout_method(
    organizer_id: uuid.UUID, method_id: uuid.UUID, user: CurrentUser, db: DbSession
) -> list[PayoutMethodOut]:
    return await withdrawal_service.set_default_payout_method(db, user, organizer_id, method_id)


@router.delete("/payout-methods/{method_id}", response_model=list[PayoutMethodOut])
async def disable_payout_method(
    organizer_id: uuid.UUID, method_id: uuid.UUID, user: CurrentUser, db: DbSession
) -> list[PayoutMethodOut]:
    return await withdrawal_service.disable_payout_method(db, user, organizer_id, method_id)


# --- Retraits ---

@router.get("/withdrawals", response_model=Page[WithdrawalOut])
async def list_withdrawals(
    organizer_id: uuid.UUID, user: CurrentUser, db: DbSession, pagination: Pagination
) -> Page[WithdrawalOut]:
    return await withdrawal_service.list_withdrawals(db, user, organizer_id, pagination)


@router.post("/withdrawals", response_model=WithdrawalOut, status_code=status.HTTP_201_CREATED)
async def request_withdrawal(
    organizer_id: uuid.UUID, data: WithdrawalCreate, user: CurrentUser, db: DbSession
) -> WithdrawalOut:
    """Le montant est bloqué immédiatement sur le solde disponible."""
    return await withdrawal_service.request_withdrawal(db, user, organizer_id, data)


@router.post("/withdrawals/{withdrawal_id}/cancel", response_model=WithdrawalOut)
async def cancel_withdrawal(
    organizer_id: uuid.UUID, withdrawal_id: uuid.UUID, user: CurrentUser, db: DbSession
) -> WithdrawalOut:
    return await withdrawal_service.cancel_my_withdrawal(db, user, organizer_id, withdrawal_id)