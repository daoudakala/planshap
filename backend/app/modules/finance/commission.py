"""
Commission PLAN SHAP (cahier des charges §24).

Règle applicable = la plus spécifique, active et valide à l'instant de la commande :
    événement  >  organisateur  >  globale
Sans aucune règle : commission nulle (le back-office doit en créer une globale).

Montant = arrondi(sous-total × pourcentage) + fixe par billet, plafonné au sous-total.
Commande gratuite : commission nulle.

Une règle n'est jamais modifiée : on en crée une nouvelle et on désactive l'ancienne.
"""

import uuid
from dataclasses import dataclass
from datetime import datetime
from decimal import ROUND_HALF_UP, Decimal

from sqlalchemy import and_, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.utils import utcnow
from app.modules.events.models import Event
from app.modules.finance.models import CommissionRule
from app.modules.organizers.models import Organizer
from app.modules.finance.schemas import CommissionRuleCreate, CommissionRuleOut
from app.modules.users.models import User


@dataclass(frozen=True)
class CommissionQuote:
    rule_id: uuid.UUID | None
    percent: Decimal
    fixed_per_ticket: int
    amount: int


# ======================================================================
# Calcul
# ======================================================================

def compute_amount(subtotal: int, ticket_count: int, percent: Decimal, fixed_per_ticket: int) -> int:
    if subtotal <= 0:
        return 0
    variable = (Decimal(subtotal) * percent / Decimal(100)).quantize(Decimal(1), rounding=ROUND_HALF_UP)
    return min(int(variable) + fixed_per_ticket * ticket_count, subtotal)


async def resolve_rule(
    db: AsyncSession,
    *,
    organizer_id: uuid.UUID,
    event_id: uuid.UUID,
    at: datetime | None = None,
) -> CommissionRule | None:
    at = at or utcnow()
    candidates = await db.scalars(
        select(CommissionRule).where(
            CommissionRule.is_active.is_(True),
            or_(CommissionRule.valid_from.is_(None), CommissionRule.valid_from <= at),
            or_(CommissionRule.valid_until.is_(None), CommissionRule.valid_until > at),
            or_(
                CommissionRule.event_id == event_id,
                CommissionRule.organizer_id == organizer_id,
                and_(CommissionRule.event_id.is_(None), CommissionRule.organizer_id.is_(None)),
            ),
        )
    )

    def priority(rule: CommissionRule) -> tuple[int, float]:
        scope = 0 if rule.event_id else 1 if rule.organizer_id else 2
        # À portée égale, la règle la plus récente l'emporte
        return scope, -rule.created_at.timestamp()

    rules = sorted(candidates, key=priority)
    return rules[0] if rules else None


async def quote(
    db: AsyncSession,
    *,
    organizer_id: uuid.UUID,
    event_id: uuid.UUID,
    subtotal: int,
    ticket_count: int,
) -> CommissionQuote:
    rule = await resolve_rule(db, organizer_id=organizer_id, event_id=event_id)
    if rule is None:
        return CommissionQuote(rule_id=None, percent=Decimal(0), fixed_per_ticket=0, amount=0)
    return CommissionQuote(
        rule_id=rule.id,
        percent=rule.percent,
        fixed_per_ticket=rule.fixed_per_ticket,
        amount=compute_amount(subtotal, ticket_count, rule.percent, rule.fixed_per_ticket),
    )


# ======================================================================
# Administration
# ======================================================================

async def _rule_outs(db: AsyncSession, rules: list[CommissionRule]) -> list[CommissionRuleOut]:
    """Règles mises en forme avec les noms des cibles (lecture seule en lot, pour l'affichage)."""
    event_ids = {r.event_id for r in rules if r.event_id}
    events = {}
    if event_ids:
        rows = await db.execute(select(Event.id, Event.title, Event.organizer_id).where(Event.id.in_(event_ids)))
        events = {row.id: (row.title, row.organizer_id) for row in rows}

    organizer_ids = {r.organizer_id for r in rules if r.organizer_id} | {org for _, org in events.values()}
    names = {}
    if organizer_ids:
        rows = await db.execute(select(Organizer.id, Organizer.name).where(Organizer.id.in_(organizer_ids)))
        names = {row.id: row.name for row in rows}

    outs = []
    for rule in rules:
        title, event_organizer = events.get(rule.event_id, (None, None)) if rule.event_id else (None, None)
        outs.append(
            _rule_out(rule).model_copy(
                update={
                    "organizer_name": names.get(rule.organizer_id or event_organizer),
                    "event_title": title,
                }
            )
        )
    return outs


def _rule_out(rule: CommissionRule) -> CommissionRuleOut:
    scope = "event" if rule.event_id else "organizer" if rule.organizer_id else "global"
    return CommissionRuleOut(
        id=rule.id,
        scope=scope,
        organizer_id=rule.organizer_id,
        event_id=rule.event_id,
        percent=rule.percent,
        fixed_per_ticket=rule.fixed_per_ticket,
        valid_from=rule.valid_from,
        valid_until=rule.valid_until,
        is_active=rule.is_active,
        label=rule.label,
        created_at=rule.created_at,
    )


async def admin_list_rules(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    active_only: bool = True,
    organizer_id: uuid.UUID | None = None,
    event_id: uuid.UUID | None = None,
) -> Page[CommissionRuleOut]:
    query = select(CommissionRule)
    if active_only:
        query = query.where(CommissionRule.is_active.is_(True))
    if organizer_id:
        query = query.where(CommissionRule.organizer_id == organizer_id)
    if event_id:
        query = query.where(CommissionRule.event_id == event_id)
    rules, total = await paginate(
        db, query.order_by(CommissionRule.created_at.desc(), CommissionRule.id), pagination
    )
    return Page.build(await _rule_outs(db, list(rules)), total, pagination)


async def admin_create_rule(db: AsyncSession, admin: User, data: CommissionRuleCreate) -> CommissionRuleOut:
    # Vérification de l'existence de la cible via les services propriétaires
    if data.organizer_id:
        from app.modules.organizers import service as organizers_service

        await organizers_service.get_organizer(db, data.organizer_id)
    if data.event_id:
        from app.modules.events import service as events_service

        await events_service.get_event(db, data.event_id)

    rule = CommissionRule(**data.model_dump(), created_by=admin.id)
    db.add(rule)
    await db.commit()
    await db.refresh(rule)
    return (await _rule_outs(db, [rule]))[0]


async def admin_deactivate_rule(db: AsyncSession, rule_id: uuid.UUID) -> CommissionRuleOut:
    rule = await db.get(CommissionRule, rule_id)
    if rule is None:
        raise NotFoundError("Règle de commission introuvable")
    rule.is_active = False
    await db.commit()
    return (await _rule_outs(db, [rule]))[0]