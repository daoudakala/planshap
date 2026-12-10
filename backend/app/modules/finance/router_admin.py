"""
Administration financière : /api/v1/admin/finance/...
(cahier des charges §24, §26, §32 « Gestion paiements », « retraits »)

  Commissions    GET/POST /commission-rules · POST /commission-rules/{id}/deactivate
  Ajustements    POST /adjustments
  Organisateurs  GET /organizers/{id}/balance · /events · /ledger
  Moyens         GET /payout-methods · POST /payout-methods/{id}/verify · /disable
  Retraits       GET /withdrawals · POST /withdrawals/{id}/process
  Remboursements POST /orders/{id}/refund · POST /events/{id}/refund
"""

import uuid

from fastapi import APIRouter, status

from app.core.deps import AdminUser, DbSession
from app.core.enums import LedgerEntryType, PayoutMethodStatus, WithdrawalStatus
from app.core.pagination import Page, Pagination
from app.modules.finance import commission, ledger, refund_service, withdrawal_service
from app.modules.finance.schemas import (
    AdjustmentCreate,
    BalanceOut,
    CommissionRuleCreate,
    CommissionRuleOut,
    EventFinanceOut,
    EventRefundOut,
    LedgerEntryOut,
    PayoutMethodAdminOut,
    PayoutMethodOut,
    RefundOut,
    RefundRequest,
    WithdrawalAdminOut,
    WithdrawalProcess,
)
from app.modules.organizers import service as organizers_service

router = APIRouter(prefix="/finance", tags=["Admin · Finance"])


# --- Règles de commission ---

@router.get("/commission-rules", response_model=Page[CommissionRuleOut])
async def list_commission_rules(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    active_only: bool = True,
    organizer_id: uuid.UUID | None = None,
    event_id: uuid.UUID | None = None,
) -> Page[CommissionRuleOut]:
    return await commission.admin_list_rules(
        db, pagination, active_only=active_only, organizer_id=organizer_id, event_id=event_id
    )


@router.post("/commission-rules", response_model=CommissionRuleOut, status_code=status.HTTP_201_CREATED)
async def create_commission_rule(
    data: CommissionRuleCreate, admin: AdminUser, db: DbSession
) -> CommissionRuleOut:
    """Sans organizer_id ni event_id : règle globale."""
    return await commission.admin_create_rule(db, admin, data)


@router.post("/commission-rules/{rule_id}/deactivate", response_model=CommissionRuleOut)
async def deactivate_commission_rule(rule_id: uuid.UUID, _: AdminUser, db: DbSession) -> CommissionRuleOut:
    return await commission.admin_deactivate_rule(db, rule_id)


# --- Ajustements ---

@router.post("/adjustments", response_model=LedgerEntryOut, status_code=status.HTTP_201_CREATED)
async def create_adjustment(data: AdjustmentCreate, admin: AdminUser, db: DbSession) -> LedgerEntryOut:
    """Correction motivée du grand livre (montant positif = crédit, négatif = débit)."""
    return await ledger.admin_create_adjustment(db, admin.id, data)


# --- Finances d'un organisateur ---

@router.get("/organizers/{organizer_id}/balance", response_model=BalanceOut)
async def get_organizer_balance(organizer_id: uuid.UUID, _: AdminUser, db: DbSession) -> BalanceOut:
    await organizers_service.get_organizer(db, organizer_id)
    return await ledger.compute_balance(db, organizer_id)


@router.get("/organizers/{organizer_id}/events", response_model=Page[EventFinanceOut])
async def list_organizer_event_finances(
    organizer_id: uuid.UUID, _: AdminUser, db: DbSession, pagination: Pagination
) -> Page[EventFinanceOut]:
    await organizers_service.get_organizer(db, organizer_id)
    return await ledger.event_finances(db, organizer_id, pagination)


@router.get("/organizers/{organizer_id}/ledger", response_model=Page[LedgerEntryOut])
async def list_organizer_ledger(
    organizer_id: uuid.UUID,
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    type_filter: LedgerEntryType | None = None,
    event_id: uuid.UUID | None = None,
) -> Page[LedgerEntryOut]:
    await organizers_service.get_organizer(db, organizer_id)
    return await ledger.list_entries(db, organizer_id, pagination, type_=type_filter, event_id=event_id)


# --- Moyens de retrait ---

@router.get("/payout-methods", response_model=Page[PayoutMethodAdminOut])
async def list_payout_methods(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: PayoutMethodStatus | None = PayoutMethodStatus.PENDING_VERIFICATION,
) -> Page[PayoutMethodAdminOut]:
    """Par défaut : moyens en attente de vérification, les plus anciens d'abord."""
    return await withdrawal_service.admin_list_payout_methods(db, pagination, status=status_filter)


@router.post("/payout-methods/{method_id}/verify", response_model=PayoutMethodOut)
async def verify_payout_method(method_id: uuid.UUID, admin: AdminUser, db: DbSession) -> PayoutMethodOut:
    return await withdrawal_service.admin_verify_payout_method(db, admin, method_id)


@router.post("/payout-methods/{method_id}/disable", response_model=PayoutMethodOut)
async def disable_payout_method(method_id: uuid.UUID, _: AdminUser, db: DbSession) -> PayoutMethodOut:
    return await withdrawal_service.admin_disable_payout_method(db, method_id)


# --- Retraits ---

@router.get("/withdrawals", response_model=Page[WithdrawalAdminOut])
async def list_withdrawals(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    status_filter: WithdrawalStatus | None = WithdrawalStatus.PENDING,
    organizer_id: uuid.UUID | None = None,
) -> Page[WithdrawalAdminOut]:
    """File de traitement : demandes en attente, les plus anciennes d'abord."""
    return await withdrawal_service.admin_list_withdrawals(
        db, pagination, status=status_filter, organizer_id=organizer_id
    )


@router.post("/withdrawals/{withdrawal_id}/process", response_model=WithdrawalAdminOut)
async def process_withdrawal(
    withdrawal_id: uuid.UUID, data: WithdrawalProcess, admin: AdminUser, db: DbSession
) -> WithdrawalAdminOut:
    """start → complete (référence du transfert) ; ou fail / cancel (motif, montant restitué)."""
    return await withdrawal_service.admin_process_withdrawal(db, admin, withdrawal_id, data)


# --- Remboursements ---

@router.post("/orders/{order_id}/refund", response_model=RefundOut)
async def refund_order(
    order_id: uuid.UUID, data: RefundRequest, admin: AdminUser, db: DbSession
) -> RefundOut:
    """Commande payée, ou paiement tardif sans place (?refund_required=true dans /admin/orders)."""
    return await refund_service.refund_order(db, admin, order_id, data.reason, manual=data.manual)


@router.post("/events/{event_id}/refund", response_model=EventRefundOut)
async def refund_event(
    event_id: uuid.UUID, data: RefundRequest, admin: AdminUser, db: DbSession
) -> EventRefundOut:
    """Rembourse toutes les commandes payées d'un événement annulé."""
    return await refund_service.refund_event(db, admin, event_id, data.reason)