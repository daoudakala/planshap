"""
Logique du module notifications (cahier des charges §30).

Principe « après validation » :
- notify() AJOUTE les notifications dans la transaction en cours (sans commit)
  et met le push en attente dans la session ;
- le push part seulement quand la transaction est validée (after_commit) ;
- si la transaction est annulée, notifications et push disparaissent ensemble.

Ciblage :
- préférences respectées pour les types réglables ; transactionnels et
  professionnels toujours envoyés ;
- push uniquement si push_enabled (sinon : visible seulement dans l'app).
"""

import uuid
from collections.abc import Iterable
from datetime import timedelta

from sqlalchemy import event, func, insert, or_, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import Session

from app.core.enums import (
    NotificationType,
    OrganizerMemberRole,
    TicketStatus,
    UserStatus,
)
from app.core.exceptions import NotFoundError
from app.core.filters import local_now
from app.core.pagination import Page, PaginationParams, paginate
from app.core.utils import utcnow
from app.core.filters import local_tz
from app.modules.events.models import Event, EventCategoryLink
from app.modules.finance.models import Withdrawal
from app.modules.organizers.models import Organizer
from app.modules.spaces.models import Space
from app.modules.ticketing.models import Order
from app.modules.catalog import service as catalog_service
from app.modules.favorites.models import FavoriteEvent
from app.modules.notifications import push
from app.modules.notifications.models import DeviceToken, Notification, NotificationPreference
from app.modules.notifications.schemas import (
    DeviceRegister,
    NotificationOut,
    NotificationPreferencesOut,
    NotificationPreferencesUpdate,
    UnreadCountOut,
)
from app.modules.organizers.models import OrganizerMember
from app.modules.spaces.models import SpaceManager
from app.modules.ticketing.models import Ticket
from app.modules.users.models import User, UserInterest, UserProfile

N = NotificationType

# Type réglable → colonne de préférence ; les autres types sont toujours envoyés
PREFERENCE_FIELD: dict[NotificationType, str] = {
    N.NEW_EVENT: "new_events",
    N.NEARBY_EVENT: "nearby_events",
    N.EVENT_REMINDER: "event_reminders",
    N.EVENT_UPDATED: "event_updates",
    N.PROMOTION: "promotions",
    N.NEW_SPACE: "new_spaces",
}

_PENDING_PUSH = "pending_push"


# ======================================================================
# Push après validation de la transaction
# ======================================================================

@event.listens_for(Session, "after_commit")
def _send_pending_push(session: Session) -> None:
    messages = session.info.pop(_PENDING_PUSH, None)
    if messages:
        push.dispatch(messages)


@event.listens_for(Session, "after_rollback")
def _drop_pending_push(session: Session) -> None:
    session.info.pop(_PENDING_PUSH, None)


# ======================================================================
# Création (sans commit)
# ======================================================================

async def notify(
    db: AsyncSession,
    user_ids: Iterable[uuid.UUID],
    type_: NotificationType,
    title: str,
    body: str,
    data: dict | None = None,
    image_url: str | None = None,
) -> int:
    """Crée les notifications et programme le push. Retourne le nombre de destinataires."""
    recipients = set(user_ids)
    if not recipients:
        return 0

    # Préférences : on retire ceux qui ont désactivé ce type
    field = PREFERENCE_FIELD.get(type_)
    if field:
        opted_out = set(
            await db.scalars(
                select(NotificationPreference.user_id).where(
                    NotificationPreference.user_id.in_(recipients),
                    getattr(NotificationPreference, field).is_(False),
                )
            )
        )
        recipients -= opted_out
    if not recipients:
        return 0

    payload = {**(data or {}), "type": type_.value}
    await db.execute(
        insert(Notification),
        [
            {
                "id": uuid.uuid4(),
                "user_id": uid,
                "type": type_,
                "title": title[:150],
                "body": body[:500],
                "image_url": image_url,
                "data": payload,
            }
            for uid in recipients
        ],
    )

    # Push : seulement pour ceux qui n'ont pas coupé les notifications push
    push_off = set(
        await db.scalars(
            select(NotificationPreference.user_id).where(
                NotificationPreference.user_id.in_(recipients),
                NotificationPreference.push_enabled.is_(False),
            )
        )
    )
    push_recipients = list(recipients - push_off)
    if push_recipients:
        db.info.setdefault(_PENDING_PUSH, []).append(
            push.PushMessage(
                user_ids=push_recipients, title=title, body=body, data=payload, image_url=image_url
            )
        )
    return len(recipients)


# ======================================================================
# Destinataires
# ======================================================================

async def interested_user_ids(
    db: AsyncSession,
    *,
    category_id: uuid.UUID | None = None,
    event_category_ids: list[uuid.UUID] | None = None,
    city_id: uuid.UUID | None = None,
    exclude: Iterable[uuid.UUID] = (),
) -> set[uuid.UUID]:
    """Utilisateurs intéressés par la catégorie, dans la ville (ou ville non renseignée)."""
    interest_ids = await catalog_service.get_interest_ids_for_category(
        db, category_id=category_id, event_category_ids=event_category_ids
    )
    if not interest_ids:
        return set()

    query = (
        select(UserInterest.user_id)
        .join(User, User.id == UserInterest.user_id)
        .outerjoin(UserProfile, UserProfile.user_id == UserInterest.user_id)
        .where(UserInterest.interest_id.in_(interest_ids), User.status == UserStatus.ACTIVE)
        .distinct()
    )
    if city_id:
        query = query.where(or_(UserProfile.city_id == city_id, UserProfile.city_id.is_(None)))
    return set(await db.scalars(query)) - set(exclude)


async def ticket_holder_ids(db: AsyncSession, event_id: uuid.UUID) -> set[uuid.UUID]:
    return set(
        await db.scalars(
            select(Ticket.owner_id)
            .where(Ticket.event_id == event_id, Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)))
            .distinct()
        )
    )


async def event_follower_ids(db: AsyncSession, event_id: uuid.UUID) -> set[uuid.UUID]:
    return set(await db.scalars(select(FavoriteEvent.user_id).where(FavoriteEvent.event_id == event_id)))


async def space_manager_ids(db: AsyncSession, space_id: uuid.UUID) -> set[uuid.UUID]:
    return set(await db.scalars(select(SpaceManager.user_id).where(SpaceManager.space_id == space_id)))


async def organizer_manager_ids(
    db: AsyncSession, organizer_id: uuid.UUID, *, owners_only: bool = False
) -> set[uuid.UUID]:
    roles = (
        (OrganizerMemberRole.OWNER,)
        if owners_only
        else (OrganizerMemberRole.OWNER, OrganizerMemberRole.MANAGER)
    )
    return set(
        await db.scalars(
            select(OrganizerMember.user_id).where(
                OrganizerMember.organizer_id == organizer_id, OrganizerMember.role.in_(roles)
            )
        )
    )


# ======================================================================
# Rappels de la veille (appelé par le worker / une tâche planifiée)
# ======================================================================

async def send_event_reminders(db: AsyncSession) -> int:
    """
    Événements de DEMAIN (heure d'Abidjan) : rappel aux détenteurs de billets
    et aux personnes qui l'ont en favori. Un seul rappel par personne et par événement.
    """
    from app.core.enums import EventStatus
    from app.modules.events.models import Event

    tomorrow = local_now().date() + timedelta(days=1)
    start = local_now().replace(year=tomorrow.year, month=tomorrow.month, day=tomorrow.day,
                                hour=0, minute=0, second=0, microsecond=0)
    events = list(
        await db.scalars(
            select(Event).where(
                Event.status == EventStatus.PUBLISHED,
                Event.starts_at >= start,
                Event.starts_at < start + timedelta(days=1),
            )
        )
    )

    sent = 0
    for ev in events:
        recipients = await ticket_holder_ids(db, ev.id) | await event_follower_ids(db, ev.id)
        already = set(
            await db.scalars(
                select(Notification.user_id).where(
                    Notification.type == N.EVENT_REMINDER,
                    Notification.data["event_id"].astext == str(ev.id),
                )
            )
        )
        local_start = ev.starts_at.astimezone(start.tzinfo)
        sent += await notify(
            db,
            recipients - already,
            N.EVENT_REMINDER,
            f"C'est demain : {ev.title}",
            f"Rendez-vous à {local_start.hour}h{local_start.minute:02d} — {ev.venue_name}",
            data={"screen": "event", "slug": ev.slug, "event_id": str(ev.id)},
            image_url=ev.cover_url,
        )
    await db.commit()
    return sent


# ======================================================================
# Centre de notifications (utilisateur)
# ======================================================================

def _out(n: Notification) -> NotificationOut:
    return NotificationOut(
        id=n.id,
        type=n.type,
        title=n.title,
        body=n.body,
        image_url=n.image_url,
        data=n.data or {},
        is_read=n.read_at is not None,
        created_at=n.created_at,
    )


async def list_notifications(
    db: AsyncSession, user: User, pagination: PaginationParams, *, unread_only: bool = False
) -> Page[NotificationOut]:
    query = select(Notification).where(Notification.user_id == user.id)
    if unread_only:
        query = query.where(Notification.read_at.is_(None))
    items, total = await paginate(
        db, query.order_by(Notification.created_at.desc(), Notification.id), pagination
    )
    return Page.build([_out(n) for n in items], total, pagination)


async def unread_count(db: AsyncSession, user: User) -> UnreadCountOut:
    count = await db.scalar(
        select(func.count()).select_from(Notification).where(
            Notification.user_id == user.id, Notification.read_at.is_(None)
        )
    )
    return UnreadCountOut(unread=count or 0)


async def mark_read(db: AsyncSession, user: User, notification_id: uuid.UUID) -> UnreadCountOut:
    result = await db.execute(
        update(Notification)
        .where(Notification.id == notification_id, Notification.user_id == user.id)
        .values(read_at=func.coalesce(Notification.read_at, utcnow()))
    )
    if result.rowcount == 0:
        raise NotFoundError("Notification introuvable")
    await db.commit()
    return await unread_count(db, user)


async def mark_all_read(db: AsyncSession, user: User) -> UnreadCountOut:
    """« Tout lire »."""
    await db.execute(
        update(Notification)
        .where(Notification.user_id == user.id, Notification.read_at.is_(None))
        .values(read_at=utcnow())
    )
    await db.commit()
    return UnreadCountOut(unread=0)


# --- Appareils ---

async def register_device(db: AsyncSession, user: User, data: DeviceRegister) -> None:
    now = utcnow()
    await db.execute(
        pg_insert(DeviceToken)
        .values(
            id=uuid.uuid4(),
            user_id=user.id,
            token=data.token,
            platform=data.platform,
            is_active=True,
            last_seen_at=now,
            created_at=now,
            updated_at=now,
        )
        .on_conflict_do_update(
            index_elements=["token"],
            # Le jeton passe au compte actuellement connecté sur l'appareil
            set_={"user_id": user.id, "platform": data.platform, "is_active": True,
                  "last_seen_at": now, "updated_at": now},
        )
    )
    await db.commit()


async def unregister_device(db: AsyncSession, user: User, token: str) -> None:
    await db.execute(
        update(DeviceToken)
        .where(DeviceToken.token == token, DeviceToken.user_id == user.id)
        .values(is_active=False, updated_at=utcnow())
    )
    await db.commit()


# --- Préférences ---

_PREFERENCE_FIELDS = (
    "push_enabled", "new_events", "nearby_events", "event_reminders",
    "event_updates", "promotions", "new_spaces",
)


async def get_preferences(db: AsyncSession, user: User) -> NotificationPreferencesOut:
    prefs = await db.get(NotificationPreference, user.id)
    if prefs is None:
        return NotificationPreferencesOut(**{f: True for f in _PREFERENCE_FIELDS})
    return NotificationPreferencesOut(**{f: getattr(prefs, f) for f in _PREFERENCE_FIELDS})


async def update_preferences(
    db: AsyncSession, user: User, data: NotificationPreferencesUpdate
) -> NotificationPreferencesOut:
    changes = {k: v for k, v in data.model_dump(exclude_unset=True).items() if v is not None}
    prefs = await db.get(NotificationPreference, user.id)
    if prefs is None:
        prefs = NotificationPreference(user_id=user.id)
        db.add(prefs)
    for key, value in changes.items():
        setattr(prefs, key, value)
    await db.commit()
    return await get_preferences(db, user)


# ======================================================================
# Messages métier (appelés par les autres modules, avant leur commit)
# ======================================================================

def _when(moment) -> str:  # noqa: ANN001
    local = moment.astimezone(local_tz())
    return f"{local.day:02d}/{local.month:02d} à {local.hour}h{local.minute:02d}"


def _amount(value: int) -> str:
    return f"{value:,}".replace(",", " ") + " FCFA"


# --- Acheteurs ---

async def notify_tickets_issued(db: AsyncSession, order: Order) -> None:
    ev = await db.get(Event, order.event_id)
    count = await db.scalar(select(func.count(Ticket.id)).where(Ticket.order_id == order.id))
    await notify(
        db, [order.user_id], N.TICKET_PURCHASED,
        "Vos billets sont prêts 🎟️",
        f"{count} billet(s) pour « {ev.title} » le {_when(ev.starts_at)}. Retrouvez-les dans Mes billets.",
        data={"screen": "tickets", "order_id": str(order.id), "event_id": str(ev.id)},
        image_url=ev.cover_url,
    )


async def notify_payment_failed(db: AsyncSession, order: Order) -> None:
    ev = await db.get(Event, order.event_id)
    await notify(
        db, [order.user_id], N.PAYMENT_FAILED,
        "Paiement non abouti",
        f"Votre paiement pour « {ev.title} » n'a pas été validé. Vous pouvez réessayer.",
        data={"screen": "event", "slug": ev.slug, "order_id": str(order.id)},
    )


async def notify_order_refunded(db: AsyncSession, order: Order) -> None:
    ev = await db.get(Event, order.event_id)
    await notify(
        db, [order.user_id], N.ORDER_REFUNDED,
        "Remboursement effectué",
        f"Votre commande {order.reference} pour « {ev.title} » a été remboursée ({_amount(order.subtotal)}).",
        data={"screen": "orders", "order_id": str(order.id)},
    )


# --- Lieux ---

async def notify_space_published(db: AsyncSession, space: Space) -> None:
    managers = await space_manager_ids(db, space.id)
    await notify(
        db, managers, N.SPACE_PUBLISHED,
        "Votre fiche est en ligne ✅",
        f"« {space.name} » est maintenant visible sur PLAN SHAP.",
        data={"screen": "space", "slug": space.slug, "space_id": str(space.id)},
        image_url=space.cover_url,
    )
    # Nouveau lieu → personnes intéressées par la catégorie, dans la même ville
    interested = await interested_user_ids(
        db, category_id=space.category_id, city_id=space.city_id, exclude=managers
    )
    await notify(
        db, interested, N.NEW_SPACE,
        f"Nouveau lieu : {space.name}",
        "Découvrez-le sur PLAN SHAP.",
        data={"screen": "space", "slug": space.slug, "space_id": str(space.id)},
        image_url=space.cover_url,
    )


async def notify_space_rejected(db: AsyncSession, space: Space) -> None:
    await notify(
        db, await space_manager_ids(db, space.id), N.SPACE_REJECTED,
        "Votre fiche nécessite des corrections",
        f"« {space.name} » : {space.rejection_reason or 'voir le motif dans votre espace'}",
        data={"screen": "business_space", "space_id": str(space.id)},
    )


# --- Événements ---

async def notify_event_published(db: AsyncSession, ev: Event) -> None:
    team = await organizer_manager_ids(db, ev.organizer_id)
    await notify(
        db, team, N.EVENT_PUBLISHED,
        "Votre événement est en ligne ✅",
        f"« {ev.title} » est maintenant visible sur PLAN SHAP.",
        data={"screen": "business_event", "event_id": str(ev.id)},
        image_url=ev.cover_url,
    )
    category_ids = list(
        await db.scalars(select(EventCategoryLink.event_category_id).where(EventCategoryLink.event_id == ev.id))
    )
    interested = await interested_user_ids(
        db, event_category_ids=category_ids, city_id=ev.city_id, exclude=team
    )
    await notify(
        db, interested, N.NEW_EVENT,
        f"Nouvel événement : {ev.title}",
        f"Le {_when(ev.starts_at)} — {ev.venue_name}",
        data={"screen": "event", "slug": ev.slug, "event_id": str(ev.id)},
        image_url=ev.cover_url,
    )


async def notify_event_rejected(db: AsyncSession, ev: Event) -> None:
    await notify(
        db, await organizer_manager_ids(db, ev.organizer_id), N.EVENT_REJECTED,
        "Votre événement nécessite des corrections",
        f"« {ev.title} » : {ev.rejection_reason or 'voir le motif dans votre espace'}",
        data={"screen": "business_event", "event_id": str(ev.id)},
    )


async def notify_event_cancelled(db: AsyncSession, ev: Event) -> None:
    holders = await ticket_holder_ids(db, ev.id)
    await notify(
        db, holders, N.EVENT_CANCELLED,
        f"Événement annulé : {ev.title}",
        "Votre billet sera remboursé. Nous vous tiendrons informé.",
        data={"screen": "tickets", "event_id": str(ev.id)},
        image_url=ev.cover_url,
    )
    followers = await event_follower_ids(db, ev.id) - holders
    await notify(
        db, followers, N.EVENT_UPDATED,
        f"Événement annulé : {ev.title}",
        ev.cancellation_reason or "L'organisateur a annulé cet événement.",
        data={"screen": "event", "slug": ev.slug, "event_id": str(ev.id)},
    )


# --- Organisateurs et finances ---

async def notify_organizer_verified(db: AsyncSession, org: Organizer) -> None:
    can_sell = org.can_sell_tickets
    await notify(
        db, await organizer_manager_ids(db, org.id, owners_only=True), N.ORGANIZER_VERIFIED,
        "Vous pouvez vendre des billets 🎉" if can_sell else "Organisateur vérifié",
        (f"« {org.name} » est autorisé à vendre des billets sur PLAN SHAP."
         if can_sell else f"L'identité de « {org.name} » a été vérifiée."),
        data={"screen": "business_organizer", "organizer_id": str(org.id)},
    )


async def notify_withdrawal(db: AsyncSession, withdrawal: Withdrawal, completed: bool) -> None:
    owners = await organizer_manager_ids(db, withdrawal.organizer_id, owners_only=True)
    if completed:
        await notify(
            db, owners, N.WITHDRAWAL_COMPLETED,
            "Retrait effectué 💸",
            f"{_amount(withdrawal.amount)} ont été envoyés (réf. {withdrawal.external_reference}).",
            data={"screen": "business_withdrawals", "withdrawal_id": str(withdrawal.id)},
        )
    else:
        await notify(
            db, owners, N.WITHDRAWAL_FAILED,
            "Retrait non effectué",
            f"{withdrawal.reference} : {withdrawal.failure_reason}. Le montant est de nouveau disponible.",
            data={"screen": "business_withdrawals", "withdrawal_id": str(withdrawal.id)},
        )