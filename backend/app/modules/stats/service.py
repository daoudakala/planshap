"""
Logique du module stats.

Mesure :
- record_view() : +1 vue, +1 visiteur si l'empreinte est nouvelle aujourd'hui (Redis)
- record_search() : +1 sur le terme normalisé

Tableaux de bord : lieu, événement, organisateur (§22), admin (§33).
Toutes les dates « jour » sont en heure locale (Africa/Abidjan).
"""

import hashlib
import logging
import unicodedata
import uuid
from datetime import date, datetime, time, timedelta

from redis.exceptions import RedisError
from sqlalchemy import Date, case, cast, distinct, func, literal_column, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.enums import (
    EventStatus,
    LedgerEntryType,
    OrderStatus,
    OrganizerStatus,
    PaymentStatus,
    ReviewStatus,
    SpaceStatus,
    TicketStatus,
    VerificationLevel,
    WithdrawalStatus,
)
from app.core.filters import local_now, local_tz
from app.core.permissions import ORGANIZER_MANAGERS, ensure_organizer_access, ensure_space_access
from app.core.redis import get_redis
from app.modules.announcements.models import Announcement
from app.modules.catalog.models import Category
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.favorites.models import FavoriteSpace
from app.modules.finance import ledger
from app.modules.finance.models import LedgerEntry, Withdrawal
from app.modules.organizers.models import Organizer
from app.modules.payments.models import Payment
from app.modules.reviews.models import Review
from app.modules.spaces.models import Space
from app.modules.stats.models import (
    AnnouncementDailyView,
    EventDailyView,
    SearchTermDaily,
    SpaceDailyView,
)
from app.modules.stats.schemas import (
    AdminDailyPoint,
    AdminOverviewOut,
    DailyPoint,
    EventStatsOut,
    OrganizerDashboardOut,
    RankedItem,
    SpaceStatsOut,
    TicketTypeSales,
    UpcomingEventStat,
)
from app.modules.ticketing.models import Order, Ticket, TicketType
from app.modules.users.models import User

logger = logging.getLogger("planshap.stats")

_VIEW_MODELS = {
    "space": (SpaceDailyView, SpaceDailyView.space_id),
    "event": (EventDailyView, EventDailyView.event_id),
    "announcement": (AnnouncementDailyView, AnnouncementDailyView.announcement_id),
}
TOP_LIMIT = 10


# ======================================================================
# Outils
# ======================================================================

def viewer_key(user: User | None, ip: str | None, user_agent: str | None) -> str:
    """Empreinte anonyme du visiteur : compte connecté, sinon hachage IP + navigateur."""
    if user is not None:
        return f"u:{user.id.hex}"
    raw = f"{ip or ''}|{user_agent or ''}|{settings.JWT_SECRET_KEY[:8]}"
    return "a:" + hashlib.sha256(raw.encode()).hexdigest()[:32]


def _today() -> date:
    return local_now().date()


def _period(days: int) -> tuple[date, date, datetime]:
    """(premier jour, dernier jour, début de période en datetime local)."""
    end = _today()
    start = end - timedelta(days=days - 1)
    return start, end, datetime.combine(start, time(0, 0), tzinfo=local_tz())


def _local_day(column):  # noqa: ANN001,ANN202
    """
    Date locale d'une colonne timestamptz (pour les regroupements par jour).

    Fuseau écrit en littéral SQL, pas en paramètre : la même expression apparaît dans SELECT
    et GROUP BY, et deux paramètres distincts ($1, $2) empêcheraient PostgreSQL de les reconnaître
    comme identiques (« must appear in the GROUP BY clause »). Le nom vient de la configuration
    et est vérifié par zoneinfo (local_tz) : aucune saisie utilisateur.
    """
    zone = settings.DEFAULT_TIMEZONE.replace("'", "")
    return cast(func.timezone(literal_column(f"'{zone}'"), column), Date)


def _all_days(start: date, end: date) -> list[date]:
    return [start + timedelta(days=i) for i in range((end - start).days + 1)]


def _rate(numerator: int, denominator: int) -> float | None:
    return round(100 * numerator / denominator, 1) if denominator else None


def normalize_term(term: str) -> str:
    text = unicodedata.normalize("NFKD", term.strip().lower())
    text = "".join(c for c in text if not unicodedata.combining(c))
    return " ".join(text.split())[:100]


# ======================================================================
# Mesure
# ======================================================================

async def record_view(db: AsyncSession, kind: str, target_id: uuid.UUID, visitor: str) -> None:
    """Appelée après l'affichage d'une fiche. N'échoue jamais (statistique non critique)."""
    model, id_column = _VIEW_MODELS[kind]
    day = _today()

    new_visitor = 0
    try:
        redis_key = f"uv:{kind}:{target_id.hex}:{day.isoformat()}"
        redis = get_redis()
        async with redis.pipeline(transaction=True) as pipe:
            pipe.sadd(redis_key, visitor)
            pipe.expire(redis_key, 2 * 86400)
            added, _ = await pipe.execute()
        new_visitor = int(added)
    except RedisError:
        logger.warning("Redis indisponible : visiteur unique non compté")

    try:
        await db.execute(
            insert(model)
            .values({id_column.key: target_id, "day": day, "views": 1, "visitors": new_visitor})
            .on_conflict_do_update(
                index_elements=[id_column.key, "day"],
                set_={"views": model.views + 1, "visitors": model.visitors + new_visitor},
            )
        )
        await db.commit()
    except Exception:  # noqa: BLE001
        await db.rollback()
        logger.exception("Enregistrement de vue impossible (%s %s)", kind, target_id)


async def record_search(db: AsyncSession, term: str | None) -> None:
    if not term or len(term.strip()) < 2:
        return
    normalized = normalize_term(term)
    try:
        await db.execute(
            insert(SearchTermDaily)
            .values(term=normalized, day=_today(), count=1)
            .on_conflict_do_update(
                index_elements=["term", "day"], set_={"count": SearchTermDaily.count + 1}
            )
        )
        await db.commit()
    except Exception:  # noqa: BLE001
        await db.rollback()
        logger.exception("Enregistrement de recherche impossible")


# ======================================================================
# Séries journalières
# ======================================================================

async def _views_by_day(db: AsyncSession, kind: str, ids: list[uuid.UUID], start: date) -> dict[date, tuple[int, int]]:
    if not ids:
        return {}
    model, id_column = _VIEW_MODELS[kind]
    rows = await db.execute(
        select(model.day, func.sum(model.views), func.sum(model.visitors))
        .where(id_column.in_(ids), model.day >= start)
        .group_by(model.day)
    )
    return {day: (int(v), int(u)) for day, v, u in rows}


async def _sales_by_day(
    db: AsyncSession, event_ids: list[uuid.UUID], since: datetime
) -> dict[date, tuple[int, int, int]]:
    """{jour: (commandes payées, billets vendus, CA brut)} — billets payants et gratuits."""
    if not event_ids:
        return {}
    orders = {
        day: (int(n), int(amount))
        for day, n, amount in await db.execute(
            select(_local_day(Order.paid_at), func.count(Order.id), func.coalesce(func.sum(Order.subtotal), 0))
            .where(
                Order.event_id.in_(event_ids),
                Order.status == OrderStatus.PAID,
                Order.paid_at >= since,
            )
            .group_by(_local_day(Order.paid_at))
        )
    }
    tickets = dict(
        (
            await db.execute(
                select(_local_day(Ticket.created_at), func.count(Ticket.id))
                .where(
                    Ticket.event_id.in_(event_ids),
                    Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)),
                    Ticket.created_at >= since,
                )
                .group_by(_local_day(Ticket.created_at))
            )
        ).all()
    )
    days = set(orders) | set(tickets)
    return {d: (orders.get(d, (0, 0))[0], int(tickets.get(d, 0)), orders.get(d, (0, 0))[1]) for d in days}


def _daily(
    start: date,
    end: date,
    views: dict[date, tuple[int, int]],
    sales: dict[date, tuple[int, int, int]] | None = None,
) -> list[DailyPoint]:
    sales = sales or {}
    return [
        DailyPoint(
            day=d,
            views=views.get(d, (0, 0))[0],
            visitors=views.get(d, (0, 0))[1],
            tickets_sold=sales.get(d, (0, 0, 0))[1],
            revenue=sales.get(d, (0, 0, 0))[2],
        )
        for d in _all_days(start, end)
    ]


# ======================================================================
# Lieu (gestionnaire d'espace)
# ======================================================================

async def space_stats(db: AsyncSession, user: User, space_id: uuid.UUID, days: int) -> SpaceStatsOut:
    await ensure_space_access(db, user, space_id)
    space = await db.get(Space, space_id)
    start, end, since = _period(days)

    views = await _views_by_day(db, "space", [space_id], start)
    announcement_ids = list(await db.scalars(select(Announcement.id).where(Announcement.space_id == space_id)))
    announcement_views = await _views_by_day(db, "announcement", announcement_ids, start)

    favorites = await db.scalar(
        select(func.count()).select_from(FavoriteSpace).where(FavoriteSpace.space_id == space_id)
    )
    new_reviews = await db.scalar(
        select(func.count()).select_from(Review).where(
            Review.space_id == space_id,
            Review.status == ReviewStatus.PUBLISHED,
            Review.created_at >= since,
        )
    )
    return SpaceStatsOut(
        space_id=space.id,
        name=space.name,
        period_days=days,
        views=sum(v for v, _ in views.values()),
        visitors=sum(u for _, u in views.values()),
        favorites=favorites or 0,
        rating_avg=round(float(space.rating_avg or 0), 1),
        rating_count=space.rating_count,
        new_reviews=new_reviews or 0,
        announcement_views=sum(v for v, _ in announcement_views.values()),
        daily=_daily(start, end, views),
    )


# ======================================================================
# Événement
# ======================================================================

async def event_stats(db: AsyncSession, user: User, event_id: uuid.UUID, days: int) -> EventStatsOut:
    event = await events_service.get_event(db, event_id)
    await ensure_organizer_access(db, user, event.organizer_id, allowed=ORGANIZER_MANAGERS)
    start, end, since = _period(days)

    views = await _views_by_day(db, "event", [event_id], start)
    sales = await _sales_by_day(db, [event_id], since)
    visitors = sum(u for _, u in views.values())
    paid_orders = sum(o for o, _, _ in sales.values())

    by_type = [
        TicketTypeSales(
            ticket_type_id=tt.id,
            name=tt.name,
            price=tt.price,
            quantity=tt.quantity,
            sold=tt.sold_count,
            revenue=tt.sold_count * tt.price,   # prix verrouillé dès la 1re vente
            fill_rate=round(100 * tt.sold_count / tt.quantity, 1) if tt.quantity else 0.0,
        )
        for tt in await db.scalars(
            select(TicketType).where(TicketType.event_id == event_id).order_by(TicketType.sort_order, TicketType.price)
        )
    ]
    total_revenue = await db.scalar(
        select(func.coalesce(func.sum(Order.subtotal), 0)).where(
            Order.event_id == event_id, Order.status == OrderStatus.PAID
        )
    )

    return EventStatsOut(
        event_id=event.id,
        title=event.title,
        status=event.status,
        period_days=days,
        views=sum(v for v, _ in views.values()),
        visitors=visitors,
        paid_orders=paid_orders,
        tickets_sold=sum(t for _, t, _ in sales.values()),
        revenue=sum(r for _, _, r in sales.values()),
        conversion_rate=_rate(paid_orders, visitors),
        total_tickets_sold=sum(t.sold for t in by_type),
        total_revenue=int(total_revenue or 0),
        capacity=event.capacity,
        by_ticket_type=by_type,
        daily=_daily(start, end, views, sales),
    )


# ======================================================================
# Organisateur (§22)
# ======================================================================

async def organizer_dashboard(
    db: AsyncSession, user: User, organizer_id: uuid.UUID, days: int
) -> OrganizerDashboardOut:
    await ensure_organizer_access(db, user, organizer_id, allowed=ORGANIZER_MANAGERS)
    start, end, since = _period(days)
    now = datetime.now(local_tz())

    event_ids = list(await db.scalars(select(Event.id).where(Event.organizer_id == organizer_id)))
    views = await _views_by_day(db, "event", event_ids, start)
    sales = await _sales_by_day(db, event_ids, since)
    visitors = sum(u for _, u in views.values())
    paid_orders = sum(o for o, _, _ in sales.values())

    active_events = await db.scalar(
        select(func.count()).select_from(Event).where(
            Event.organizer_id == organizer_id,
            Event.status == EventStatus.PUBLISHED,
            Event.ends_at > now,
        )
    )

    sold_per_event = dict(
        (
            await db.execute(
                select(Ticket.event_id, func.count(Ticket.id))
                .where(
                    Ticket.event_id.in_(event_ids),
                    Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)),
                )
                .group_by(Ticket.event_id)
            )
        ).all()
    ) if event_ids else {}

    upcoming = [
        UpcomingEventStat(
            id=e.id,
            title=e.title,
            starts_at=e.starts_at,
            status=e.status,
            tickets_sold=sold_per_event.get(e.id, 0),
            capacity=e.capacity,
        )
        for e in await db.scalars(
            select(Event)
            .where(
                Event.organizer_id == organizer_id,
                Event.starts_at > now,
                Event.status.in_((EventStatus.PUBLISHED, EventStatus.PENDING_REVIEW, EventStatus.DRAFT)),
            )
            .order_by(Event.starts_at)
            .limit(5)
        )
    ]

    return OrganizerDashboardOut(
        organizer_id=organizer_id,
        period_days=days,
        active_events=active_events or 0,
        upcoming_events=upcoming,
        total_tickets_sold=sum(sold_per_event.values()),
        views=sum(v for v, _ in views.values()),
        visitors=visitors,
        paid_orders=paid_orders,
        tickets_sold=sum(t for _, t, _ in sales.values()),
        revenue=sum(r for _, _, r in sales.values()),
        conversion_rate=_rate(paid_orders, visitors),
        balance=await ledger.compute_balance(db, organizer_id),
        daily=_daily(start, end, views, sales),
    )


# ======================================================================
# Administration (§33)
# ======================================================================

async def _count(db: AsyncSession, query) -> int:  # noqa: ANN001
    return int(await db.scalar(query) or 0)


async def admin_overview(db: AsyncSession, days: int) -> AdminOverviewOut:
    start, end, since = _period(days)
    now = datetime.now(local_tz())

    # --- Volumes ---
    users_total = await _count(db, select(func.count()).select_from(User).where(User.status == "active"))
    users_new = await _count(db, select(func.count()).select_from(User).where(User.created_at >= since))
    users_active = await _count(db, select(func.count()).select_from(User).where(User.last_login_at >= since))
    organizers_total = await _count(db, select(func.count()).select_from(Organizer))
    organizers_selling = await _count(
        db,
        select(func.count()).select_from(Organizer).where(
            Organizer.status == OrganizerStatus.ACTIVE,
            Organizer.verification_level >= int(VerificationLevel.SALES_ENABLED),
        ),
    )
    spaces_published = await _count(
        db, select(func.count()).select_from(Space).where(Space.status == SpaceStatus.PUBLISHED)
    )
    events_upcoming = await _count(
        db,
        select(func.count()).select_from(Event).where(Event.status == EventStatus.PUBLISHED, Event.ends_at > now),
    )
    cities_covered = await _count(
        db, select(func.count(distinct(Space.city_id))).where(Space.status == SpaceStatus.PUBLISHED)
    )

    # --- Argent (grand livre = source de vérité) ---
    sums = dict(
        (
            await db.execute(
                select(LedgerEntry.type, func.coalesce(func.sum(LedgerEntry.amount), 0))
                .where(LedgerEntry.created_at >= since)
                .group_by(LedgerEntry.type)
            )
        ).all()
    )
    gross_sales = int(sums.get(LedgerEntryType.SALE, 0))
    commissions = -int(sums.get(LedgerEntryType.COMMISSION, 0) + sums.get(LedgerEntryType.COMMISSION_REFUND, 0))
    tickets_sold = await _count(
        db,
        select(func.count()).select_from(Ticket).where(
            Ticket.created_at >= since, Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED))
        ),
    )
    successful_payments = await _count(
        db,
        select(func.count()).select_from(Payment).where(
            Payment.status == PaymentStatus.SUCCEEDED, Payment.completed_at >= since
        ),
    )
    withdrawals_completed = await _count(
        db,
        select(func.coalesce(func.sum(Withdrawal.amount), 0)).where(
            Withdrawal.status == WithdrawalStatus.COMPLETED, Withdrawal.completed_at >= since
        ),
    )
    withdrawals_pending = await _count(
        db,
        select(func.count()).select_from(Withdrawal).where(
            Withdrawal.status.in_((WithdrawalStatus.PENDING, WithdrawalStatus.PROCESSING))
        ),
    )

    # --- Classements ---
    top_categories = [
        RankedItem(id=cid, label=name, value=int(v), secondary=int(n))
        for cid, name, v, n in await db.execute(
            select(Category.id, Category.name, func.coalesce(func.sum(SpaceDailyView.views), 0), func.count(distinct(Space.id)))
            .join(Space, Space.category_id == Category.id)
            .outerjoin(SpaceDailyView, (SpaceDailyView.space_id == Space.id) & (SpaceDailyView.day >= start))
            .where(Space.status == SpaceStatus.PUBLISHED)
            .group_by(Category.id, Category.name)
            .order_by(func.coalesce(func.sum(SpaceDailyView.views), 0).desc())
            .limit(TOP_LIMIT)
        )
    ]
    top_spaces = [
        RankedItem(id=sid, label=name, value=int(v))
        for sid, name, v in await db.execute(
            select(Space.id, Space.name, func.sum(SpaceDailyView.views))
            .join(SpaceDailyView, SpaceDailyView.space_id == Space.id)
            .where(SpaceDailyView.day >= start)
            .group_by(Space.id, Space.name)
            .order_by(func.sum(SpaceDailyView.views).desc())
            .limit(TOP_LIMIT)
        )
    ]
    top_events = [
        RankedItem(id=eid, label=title, value=int(n), secondary=int(revenue))
        for eid, title, n, revenue in await db.execute(
            select(Event.id, Event.title, func.count(Order.id), func.coalesce(func.sum(Order.subtotal), 0))
            .join(Order, Order.event_id == Event.id)
            .where(Order.status == OrderStatus.PAID, Order.paid_at >= since)
            .group_by(Event.id, Event.title)
            .order_by(func.coalesce(func.sum(Order.subtotal), 0).desc(), func.count(Order.id).desc())
            .limit(TOP_LIMIT)
        )
    ]
    popular_searches = [
        RankedItem(id=None, label=term, value=int(n))
        for term, n in await db.execute(
            select(SearchTermDaily.term, func.sum(SearchTermDaily.count))
            .where(SearchTermDaily.day >= start)
            .group_by(SearchTermDaily.term)
            .order_by(func.sum(SearchTermDaily.count).desc())
            .limit(TOP_LIMIT)
        )
    ]

    # --- Courbes ---
    signups = dict(
        (await db.execute(
            select(_local_day(User.created_at), func.count(User.id))
            .where(User.created_at >= since)
            .group_by(_local_day(User.created_at))
        )).all()
    )
    tickets_by_day = dict(
        (await db.execute(
            select(_local_day(Ticket.created_at), func.count(Ticket.id))
            .where(Ticket.created_at >= since, Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)))
            .group_by(_local_day(Ticket.created_at))
        )).all()
    )
    revenue_by_day = dict(
        (await db.execute(
            select(_local_day(LedgerEntry.created_at), func.sum(LedgerEntry.amount))
            .where(LedgerEntry.created_at >= since, LedgerEntry.type == LedgerEntryType.SALE)
            .group_by(_local_day(LedgerEntry.created_at))
        )).all()
    )

    return AdminOverviewOut(
        period_days=days,
        users_total=users_total,
        users_new=users_new,
        users_active=users_active,
        organizers_total=organizers_total,
        organizers_selling=organizers_selling,
        spaces_published=spaces_published,
        events_upcoming=events_upcoming,
        cities_covered=cities_covered,
        tickets_sold=tickets_sold,
        gross_sales=gross_sales,
        commissions=commissions,
        successful_payments=successful_payments,
        withdrawals_completed=withdrawals_completed,
        withdrawals_pending=withdrawals_pending,
        top_categories=top_categories,
        top_spaces=top_spaces,
        top_events=top_events,
        popular_searches=popular_searches,
        daily=[
            AdminDailyPoint(
                day=d,
                signups=int(signups.get(d, 0)),
                tickets_sold=int(tickets_by_day.get(d, 0)),
                revenue=int(revenue_by_day.get(d, 0)),
            )
            for d in _all_days(start, end)
        ],
    )