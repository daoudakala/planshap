"""
Moyens de retrait et retraits (cahier des charges §26).

Règles :
- Seul le PROPRIÉTAIRE de l'organisateur ajoute un moyen de retrait et demande un retrait.
- Un moyen de retrait doit être vérifié par l'admin avant usage (anti-détournement).
- La demande est faite SOUS VERROU de l'organisateur : deux demandes simultanées
  ne peuvent pas retirer deux fois le même argent.
- Le montant est débité du grand livre dès la demande ; il est restitué
  (withdrawal_reversal) si le retrait échoue ou est annulé.
- Coordonnées masquées partout, sauf pour l'admin qui effectue le transfert.
"""

import uuid

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import PayoutMethodStatus, PayoutMethodType, WithdrawalStatus
from app.core.exceptions import BusinessRuleError, NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.permissions import ORGANIZER_MANAGERS, ORGANIZER_OWNER_ONLY, ensure_organizer_access
from app.core.utils import random_code, utcnow
from app.modules.finance import ledger
from app.modules.notifications import service as notifications_service
from app.modules.finance.models import PayoutMethod, Withdrawal
from app.modules.finance.schemas import (
    PayoutMethodAdminOut,
    PayoutMethodCreate,
    PayoutMethodOut,
    WithdrawalAction,
    WithdrawalAdminOut,
    WithdrawalCreate,
    WithdrawalOut,
    WithdrawalProcess,
)
from app.modules.organizers import service as organizers_service
from app.modules.organizers.models import Organizer
from app.modules.users.models import User

OPEN_STATUSES = (WithdrawalStatus.PENDING, WithdrawalStatus.PROCESSING)


# ======================================================================
# Mise en forme
# ======================================================================

def _mask(method: PayoutMethod) -> str:
    if method.type == PayoutMethodType.MOBILE_MONEY and method.phone:
        return f"{method.phone[:6]} •• •• {method.phone[-4:-2]} {method.phone[-2:]}"
    if method.account_number:
        return f"•••• {method.account_number[-4:]}"
    return "••••"


def _method_out(method: PayoutMethod) -> PayoutMethodOut:
    return PayoutMethodOut(
        id=method.id,
        type=method.type,
        provider_name=method.provider_name,
        account_holder=method.account_holder,
        masked_details=_mask(method),
        status=method.status,
        is_default=method.is_default,
        verified_at=method.verified_at,
        created_at=method.created_at,
    )


def _snapshot(method: PayoutMethod) -> dict:
    """Copie conservée dans le retrait (complète : réservée à l'admin)."""
    return {
        "payout_method_id": str(method.id),
        "type": method.type.value,
        "provider_name": method.provider_name,
        "account_holder": method.account_holder,
        "phone": method.phone,
        "account_number": method.account_number,
        "masked": _mask(method),
    }


def _withdrawal_data(w: Withdrawal) -> dict:
    snap = w.payout_snapshot or {}
    return {
        "id": w.id,
        "reference": w.reference,
        "amount": w.amount,
        "status": w.status,
        "payout_method": {
            "type": snap.get("type"),
            "provider_name": snap.get("provider_name"),
            "account_holder": snap.get("account_holder"),
            "masked_details": snap.get("masked"),
        },
        "external_reference": w.external_reference,
        "failure_reason": w.failure_reason,
        "note": w.note,
        "created_at": w.created_at,
        "processing_at": w.processing_at,
        "completed_at": w.completed_at,
        "closed_at": w.closed_at,
    }


# ======================================================================
# Moyens de retrait (organisateur)
# ======================================================================

async def list_payout_methods(db: AsyncSession, user: User, organizer_id: uuid.UUID) -> list[PayoutMethodOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    methods = await db.scalars(
        select(PayoutMethod)
        .where(PayoutMethod.organizer_id == organizer_id, PayoutMethod.status != PayoutMethodStatus.DISABLED)
        .order_by(PayoutMethod.is_default.desc(), PayoutMethod.created_at)
    )
    return [_method_out(m) for m in methods]


async def _clear_default(db: AsyncSession, organizer_id: uuid.UUID) -> None:
    await db.execute(
        update(PayoutMethod).where(PayoutMethod.organizer_id == organizer_id).values(is_default=False)
    )


async def create_payout_method(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, data: PayoutMethodCreate
) -> PayoutMethodOut:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)
    if data.is_default:
        await _clear_default(db, organizer_id)

    method = PayoutMethod(
        organizer_id=organizer_id,
        type=data.type,
        provider_name=data.provider_name.strip(),
        account_holder=data.account_holder.strip(),
        phone=data.phone if data.type == PayoutMethodType.MOBILE_MONEY else None,
        account_number=(
            data.account_number.replace(" ", "").upper()
            if data.type == PayoutMethodType.BANK_TRANSFER and data.account_number
            else None
        ),
        is_default=data.is_default,
        status=PayoutMethodStatus.PENDING_VERIFICATION,
        created_by=user.id,
    )
    db.add(method)
    await db.commit()
    await db.refresh(method)
    return _method_out(method)


async def _get_method(db: AsyncSession, organizer_id: uuid.UUID, method_id: uuid.UUID) -> PayoutMethod:
    method = await db.get(PayoutMethod, method_id)
    if method is None or method.organizer_id != organizer_id:
        raise NotFoundError("Moyen de retrait introuvable")
    return method


async def set_default_payout_method(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, method_id: uuid.UUID
) -> list[PayoutMethodOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)
    method = await _get_method(db, organizer_id, method_id)
    if method.status == PayoutMethodStatus.DISABLED:
        raise BusinessRuleError("Ce moyen de retrait est désactivé", code="method_disabled")
    await _clear_default(db, organizer_id)
    method.is_default = True
    await db.commit()
    return await list_payout_methods(db, user, organizer_id)


async def disable_payout_method(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, method_id: uuid.UUID
) -> list[PayoutMethodOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)
    method = await _get_method(db, organizer_id, method_id)
    method.status = PayoutMethodStatus.DISABLED
    method.is_default = False
    await db.commit()
    return await list_payout_methods(db, user, organizer_id)


# ======================================================================
# Retraits (organisateur)
# ======================================================================

async def _unique_reference(db: AsyncSession) -> str:
    while True:
        reference = f"RET-{utcnow().year}-{random_code(6)}"
        if not await db.scalar(select(Withdrawal.id).where(Withdrawal.reference == reference)):
            return reference


async def request_withdrawal(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, data: WithdrawalCreate
) -> WithdrawalOut:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)

    # Verrou de l'organisateur : les demandes simultanées sont traitées l'une après l'autre
    organizer = await db.scalar(select(Organizer).where(Organizer.id == organizer_id).with_for_update())
    organizers_service.ensure_active(organizer)

    method = await _get_method(db, organizer_id, data.payout_method_id)
    if method.status != PayoutMethodStatus.VERIFIED:
        raise BusinessRuleError(
            "Ce moyen de retrait n'a pas encore été vérifié par PLAN SHAP", code="method_not_verified"
        )
    if data.amount < settings.MIN_WITHDRAWAL_AMOUNT:
        raise BusinessRuleError(
            f"Montant minimum de retrait : {settings.MIN_WITHDRAWAL_AMOUNT} FCFA", code="amount_too_low"
        )

    available = await ledger.available_amount(db, organizer_id)
    if data.amount > available:
        raise BusinessRuleError(
            f"Solde disponible insuffisant ({max(available, 0)} FCFA)",
            code="insufficient_balance",
            details={"available": available},
        )

    withdrawal = Withdrawal(
        id=uuid.uuid4(),
        reference=await _unique_reference(db),
        organizer_id=organizer_id,
        payout_method_id=method.id,
        payout_snapshot=_snapshot(method),
        amount=data.amount,
        status=WithdrawalStatus.PENDING,
        requested_by=user.id,
        note=data.note,
    )
    db.add(withdrawal)
    await db.flush()
    ledger.record_withdrawal(db, withdrawal)

    await db.commit()
    await db.refresh(withdrawal)
    return WithdrawalOut(**_withdrawal_data(withdrawal))


async def list_withdrawals(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, pagination: PaginationParams
) -> Page[WithdrawalOut]:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    query = (
        select(Withdrawal)
        .where(Withdrawal.organizer_id == organizer_id)
        .order_by(Withdrawal.created_at.desc(), Withdrawal.id)
    )
    withdrawals, total = await paginate(db, query, pagination)
    return Page.build([WithdrawalOut(**_withdrawal_data(w)) for w in withdrawals], total, pagination)


async def _lock_withdrawal(db: AsyncSession, withdrawal_id: uuid.UUID) -> Withdrawal:
    withdrawal = await db.scalar(select(Withdrawal).where(Withdrawal.id == withdrawal_id).with_for_update())
    if withdrawal is None:
        raise NotFoundError("Retrait introuvable")
    return withdrawal


def _close(db: AsyncSession, w: Withdrawal, status: WithdrawalStatus, actor_id: uuid.UUID, reason: str) -> None:
    w.status = status
    w.failure_reason = reason
    w.processed_by = actor_id
    w.closed_at = utcnow()
    ledger.record_withdrawal_reversal(db, w, actor_id, reason)


async def cancel_my_withdrawal(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, withdrawal_id: uuid.UUID
) -> WithdrawalOut:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_OWNER_ONLY)
    w = await _lock_withdrawal(db, withdrawal_id)
    if w.organizer_id != organizer_id:
        raise NotFoundError("Retrait introuvable")
    if w.status != WithdrawalStatus.PENDING:
        raise BusinessRuleError("Seul un retrait en attente peut être annulé", code="invalid_status")
    _close(db, w, WithdrawalStatus.CANCELLED, user.id, "Annulé par l'organisateur")
    await db.commit()
    return WithdrawalOut(**_withdrawal_data(w))


# ======================================================================
# Administration
# ======================================================================

async def admin_list_payout_methods(
    db: AsyncSession, pagination: PaginationParams, *, status: PayoutMethodStatus | None
) -> Page[PayoutMethodAdminOut]:
    query = select(PayoutMethod, Organizer.name).join(Organizer, Organizer.id == PayoutMethod.organizer_id)
    if status:
        query = query.where(PayoutMethod.status == status)
    rows, total = await paginate(
        db, query.order_by(PayoutMethod.created_at.asc(), PayoutMethod.id), pagination, scalars=False
    )
    return Page.build(
        [
            PayoutMethodAdminOut(
                **_method_out(m).model_dump(),
                organizer_id=m.organizer_id,
                organizer_name=name,
                phone=m.phone,
                account_number=m.account_number,
            )
            for m, name in rows
        ],
        total,
        pagination,
    )


async def admin_verify_payout_method(db: AsyncSession, admin: User, method_id: uuid.UUID) -> PayoutMethodOut:
    method = await db.get(PayoutMethod, method_id)
    if method is None:
        raise NotFoundError("Moyen de retrait introuvable")
    if method.status == PayoutMethodStatus.DISABLED:
        # Un moyen désactivé (ancien numéro, compte fermé) ne redevient jamais utilisable :
        # le propriétaire en ajoute un nouveau, qui passe à son tour par la vérification.
        raise BusinessRuleError("Ce moyen de retrait est désactivé", code="method_disabled")
    method.status = PayoutMethodStatus.VERIFIED
    method.verified_at = utcnow()
    method.verified_by = admin.id
    await db.commit()
    return _method_out(method)


async def admin_disable_payout_method(db: AsyncSession, method_id: uuid.UUID) -> PayoutMethodOut:
    method = await db.get(PayoutMethod, method_id)
    if method is None:
        raise NotFoundError("Moyen de retrait introuvable")
    method.status = PayoutMethodStatus.DISABLED
    method.is_default = False
    await db.commit()
    return _method_out(method)


async def _admin_outs(db: AsyncSession, withdrawals: list[Withdrawal]) -> list[WithdrawalAdminOut]:
    if not withdrawals:
        return []
    organizers = dict(
        (await db.execute(
            select(Organizer.id, Organizer.name).where(Organizer.id.in_({w.organizer_id for w in withdrawals}))
        )).all()
    )
    users = dict(
        (await db.execute(
            select(User.id, User.full_name).where(User.id.in_({w.requested_by for w in withdrawals}))
        )).all()
    )
    return [
        WithdrawalAdminOut(
            **_withdrawal_data(w),
            organizer_id=w.organizer_id,
            organizer_name=organizers.get(w.organizer_id, ""),
            payout_details=w.payout_snapshot,
            requested_by_name=users.get(w.requested_by, ""),
        )
        for w in withdrawals
    ]


async def admin_list_withdrawals(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: WithdrawalStatus | None = None,
    organizer_id: uuid.UUID | None = None,
) -> Page[WithdrawalAdminOut]:
    query = select(Withdrawal)
    if status:
        query = query.where(Withdrawal.status == status)
    if organizer_id:
        query = query.where(Withdrawal.organizer_id == organizer_id)
    # File de traitement : les plus anciennes demandes d'abord
    withdrawals, total = await paginate(
        db, query.order_by(Withdrawal.created_at.asc(), Withdrawal.id), pagination
    )
    return Page.build(await _admin_outs(db, withdrawals), total, pagination)


async def admin_process_withdrawal(
    db: AsyncSession, admin: User, withdrawal_id: uuid.UUID, data: WithdrawalProcess
) -> WithdrawalAdminOut:
    w = await _lock_withdrawal(db, withdrawal_id)

    if data.action == WithdrawalAction.START:
        if w.status != WithdrawalStatus.PENDING:
            raise BusinessRuleError("Seul un retrait en attente peut passer en traitement", code="invalid_status")
        w.status = WithdrawalStatus.PROCESSING
        w.processing_at = utcnow()
        w.processed_by = admin.id

    elif data.action == WithdrawalAction.COMPLETE:
        if w.status not in OPEN_STATUSES:
            raise BusinessRuleError("Ce retrait est déjà clôturé", code="invalid_status")
        w.status = WithdrawalStatus.COMPLETED
        w.external_reference = data.external_reference
        w.completed_at = utcnow()
        w.processing_at = w.processing_at or w.completed_at
        w.processed_by = admin.id

    elif data.action == WithdrawalAction.FAIL:
        if w.status not in OPEN_STATUSES:
            raise BusinessRuleError("Ce retrait est déjà clôturé", code="invalid_status")
        _close(db, w, WithdrawalStatus.FAILED, admin.id, data.reason)

    else:  # CANCEL
        if w.status != WithdrawalStatus.PENDING:
            raise BusinessRuleError("Seul un retrait en attente peut être annulé", code="invalid_status")
        _close(db, w, WithdrawalStatus.CANCELLED, admin.id, data.reason)

    if data.action == WithdrawalAction.COMPLETE:
        await notifications_service.notify_withdrawal(db, w, completed=True)
    elif data.action == WithdrawalAction.FAIL:
        await notifications_service.notify_withdrawal(db, w, completed=False)

    await db.commit()
    return (await _admin_outs(db, [w]))[0]