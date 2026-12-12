"""
Fabriques de données pour les tests : écriture directe en base (comme seed_demo),
dans la session transactionnelle du test.

Chaque fabrique fait un commit : en mode « create_savepoint », il libère le SAVEPOINT
courant, si bien qu'un rollback déclenché plus tard par un service n'efface pas
les données préparées. La transaction englobante est annulée en fin de test.
"""

import itertools
import uuid
from datetime import UTC, datetime, timedelta
from decimal import Decimal

from geoalchemy2.elements import WKTElement
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import (
    AnnouncementStatus,
    AnnouncementType,
    EventStatus,
    OrganizerMemberRole,
    PayoutMethodStatus,
    PayoutMethodType,
    PriceLevel,
    SpaceManagerRole,
    SpaceStatus,
    UserRole,
)
from app.modules.announcements.models import Announcement
from app.modules.catalog.models import Category, EventCategory
from app.modules.events.models import Event, EventCategoryLink
from app.modules.finance.models import CommissionRule, PayoutMethod
from app.modules.geo.models import City, Region
from app.modules.organizers.models import Organizer, OrganizerMember, OrganizerStatus
from app.modules.spaces.models import Space, SpaceManager, SpaceMedia
from app.modules.reviews.models import Review
from app.modules.ticketing.models import TicketType
from app.modules.users.models import User

_seq = itertools.count(1)


def _slug(prefix: str) -> str:
    return f"test-{prefix}-{next(_seq)}-{uuid.uuid4().hex[:6]}"


def now() -> datetime:
    return datetime.now(UTC)


def point(lat: float, lng: float) -> WKTElement:
    return WKTElement(f"POINT({lng} {lat})", srid=4326)


async def create_city(db: AsyncSession, *, name: str = "Abidjan Test") -> City:
    region = Region(name="Région Test", slug=_slug("region"))
    db.add(region)
    await db.flush()
    city = City(region_id=region.id, name=name, slug=_slug("city"), location=point(5.3600, -4.0083))
    db.add(city)
    await db.commit()
    return city


async def create_organizer(
    db: AsyncSession,
    *,
    verification_level: int = 4,
    owner_id: uuid.UUID | str | None = None,
    name: str = "Organisateur Test",
) -> Organizer:
    """Organisateur actif (niveau 4 par défaut : vente payante autorisée). `owner_id` : propriétaire."""
    organizer = Organizer(
        slug=_slug("organizer"),
        name=name,
        verification_level=verification_level,
        verified_at=now() if verification_level > 1 else None,
        status=OrganizerStatus.ACTIVE,
    )
    db.add(organizer)
    await db.flush()
    if owner_id is not None:
        db.add(OrganizerMember(organizer_id=organizer.id, user_id=uuid.UUID(str(owner_id)), role=OrganizerMemberRole.OWNER))
    await db.commit()
    return organizer


async def add_organizer_member(
    db: AsyncSession,
    organizer: Organizer,
    user_id: uuid.UUID | str,
    *,
    role: OrganizerMemberRole = OrganizerMemberRole.CONTROLLER,
) -> OrganizerMember:
    member = OrganizerMember(organizer_id=organizer.id, user_id=uuid.UUID(str(user_id)), role=role)
    db.add(member)
    await db.commit()
    return member


async def create_event(
    db: AsyncSession,
    *,
    organizer: Organizer,
    city: City,
    starts_in: timedelta = timedelta(days=7),
    duration: timedelta = timedelta(hours=4),
    title: str = "Concert Test",
    status: EventStatus = EventStatus.PUBLISHED,
    complete: bool = False,
    category: EventCategory | None = None,
) -> Event:
    """
    Événement publié par défaut, avec GPS. `complete` : affiche et description (conditions de
    soumission, avec `category`).
    """
    starts_at = now() + starts_in
    event = Event(
        slug=_slug("event"),
        organizer_id=organizer.id,
        title=title,
        starts_at=starts_at,
        ends_at=starts_at + duration,
        venue_name="Salle Test",
        city_id=city.id,
        location=point(5.3600, -4.0083),
        cover_url="https://example.com/affiche.jpg" if complete else None,
        description="Événement de test." if complete else None,
        status=status,
        published_at=now() if status == EventStatus.PUBLISHED else None,
    )
    db.add(event)
    await db.flush()
    if category is not None:
        db.add(EventCategoryLink(event_id=event.id, event_category_id=category.id))
    await db.commit()
    return event


async def create_ticket_type(
    db: AsyncSession,
    event: Event,
    *,
    name: str = "Standard",
    price: int = 5000,
    quantity: int = 100,
    max_per_order: int = 10,
    requires_attendee_name: bool = False,
    sort_order: int = 0,
) -> TicketType:
    ticket_type = TicketType(
        event_id=event.id,
        name=name,
        price=price,
        quantity=quantity,
        max_per_order=max_per_order,
        requires_attendee_name=requires_attendee_name,
        sort_order=sort_order,
    )
    db.add(ticket_type)
    await db.commit()
    return ticket_type


async def create_event_with_tickets(
    db: AsyncSession,
    *,
    price: int = 5000,
    quantity: int = 100,
    max_per_order: int = 10,
    requires_attendee_name: bool = False,
) -> tuple[Event, TicketType]:
    """Raccourci : ville + organisateur vérifié (niveau 4) + événement publié + un type de billet."""
    city = await create_city(db)
    organizer = await create_organizer(db)
    event = await create_event(db, organizer=organizer, city=city)
    ticket_type = await create_ticket_type(
        db,
        event,
        price=price,
        quantity=quantity,
        max_per_order=max_per_order,
        requires_attendee_name=requires_attendee_name,
    )
    return event, ticket_type


async def create_category(db: AsyncSession, *, name: str = "Restaurants Test") -> Category:
    category = Category(name=name, slug=_slug("category"), icon="restaurant", color="#D75639")
    db.add(category)
    await db.commit()
    return category


async def create_space(
    db: AsyncSession,
    *,
    city: City | None = None,
    category: Category | None = None,
    name: str = "Maquis Test",
    status: SpaceStatus = SpaceStatus.PUBLISHED,
    manager_id: uuid.UUID | str | None = None,
    manager_role: SpaceManagerRole = SpaceManagerRole.OWNER,
) -> Space:
    """
    Lieu complet (GPS, couverture, description, téléphone : conditions de publication),
    publié par défaut. `manager_id` : l'utilisateur en devient gestionnaire.
    """
    city = city or await create_city(db)
    category = category or await create_category(db)
    space = Space(
        slug=_slug("space"),
        name=name,
        category_id=category.id,
        description="Lieu de test.",
        cover_url="https://example.com/cover.jpg",
        address="Rue des Tests",
        city_id=city.id,
        location=point(5.3600, -4.0083),
        phone="+2250700009999",
        price_level=PriceLevel.MODERATE,
        status=status,
        published_at=now() if status == SpaceStatus.PUBLISHED else None,
    )
    db.add(space)
    await db.flush()
    if manager_id is not None:
        await add_space_manager(db, space, manager_id, role=manager_role)
    await db.commit()
    return space


async def add_space_manager(
    db: AsyncSession,
    space: Space,
    user_id: uuid.UUID | str,
    *,
    role: SpaceManagerRole = SpaceManagerRole.OWNER,
) -> SpaceManager:
    manager = SpaceManager(space_id=space.id, user_id=uuid.UUID(str(user_id)), role=role)
    db.add(manager)
    await db.commit()
    return manager


async def create_space_media(db: AsyncSession, space: Space, count: int = 1) -> list[SpaceMedia]:
    """Ajoute `count` photos à la galerie, à la suite des existantes."""
    media = [
        SpaceMedia(
            space_id=space.id,
            url=f"https://example.com/photo-{uuid.uuid4().hex[:8]}.jpg",
            sort_order=position,
        )
        for position in range(count)
    ]
    db.add_all(media)
    await db.commit()
    return media


async def create_event_category(db: AsyncSession, *, name: str = "Musique Test") -> EventCategory:
    category = EventCategory(
        name=name, slug=_slug("event-category"), icon="music", color="#D75639", sort_order=0, is_active=True
    )
    db.add(category)
    await db.commit()
    return category


async def create_announcement(
    db: AsyncSession,
    space: Space,
    *,
    title: str = "Happy hour Test",
    status: AnnouncementStatus = AnnouncementStatus.PUBLISHED,
    starts_in: timedelta = timedelta(hours=-1),
    duration: timedelta = timedelta(days=2),
    image_url: str | None = "https://example.com/annonce.jpg",
) -> Announcement:
    """Annonce d'un lieu, publiée et en cours par défaut (commencée il y a 1 h, finit dans ~2 jours)."""
    starts_at = now() + starts_in
    announcement = Announcement(
        id=uuid.uuid4(),
        slug=_slug("announcement"),
        space_id=space.id,
        title=title,
        type=AnnouncementType.HAPPY_HOUR,
        image_url=image_url,
        starts_at=starts_at,
        ends_at=starts_at + duration,
        is_free=False,
        status=status,
        published_at=now() if status == AnnouncementStatus.PUBLISHED else None,
    )
    db.add(announcement)
    await db.commit()
    return announcement


async def end_event(db: AsyncSession, event: Event, *, hours_ago: float, duration: timedelta = timedelta(hours=4)) -> Event:
    """Déplace un événement dans le passé : terminé depuis `hours_ago` heures (fonds libérés au-delà du délai)."""
    event.ends_at = now() - timedelta(hours=hours_ago)
    event.starts_at = event.ends_at - duration
    await db.commit()
    return event


async def create_commission_rule(
    db: AsyncSession,
    *,
    percent: str | Decimal = "5",
    fixed_per_ticket: int = 0,
    organizer: Organizer | None = None,
    event: Event | None = None,
) -> CommissionRule:
    """Règle de commission active : globale par défaut, ou d'un organisateur / d'un événement."""
    rule = CommissionRule(
        percent=Decimal(str(percent)),
        fixed_per_ticket=fixed_per_ticket,
        organizer_id=organizer.id if organizer else None,
        event_id=event.id if event else None,
        is_active=True,
    )
    db.add(rule)
    await db.commit()
    return rule


async def create_payout_method(
    db: AsyncSession,
    organizer: Organizer,
    *,
    status: PayoutMethodStatus = PayoutMethodStatus.VERIFIED,
    phone: str = "+2250701020304",
    is_default: bool = True,
) -> PayoutMethod:
    """Moyen de retrait Mobile Money, vérifié par défaut (prêt pour un retrait)."""
    method = PayoutMethod(
        organizer_id=organizer.id,
        type=PayoutMethodType.MOBILE_MONEY,
        provider_name="Wave",
        account_holder="Titulaire Test",
        phone=phone,
        status=status,
        is_default=is_default,
        verified_at=now() if status == PayoutMethodStatus.VERIFIED else None,
    )
    db.add(method)
    await db.commit()
    return method


# ----------------------------------------------------------------------
# Administration et avis (lot A0a)
# ----------------------------------------------------------------------

async def make_admin(db: AsyncSession, user_id: uuid.UUID | str, *, role: UserRole = UserRole.ADMIN) -> User:
    """Donne le rôle admin (ou super_admin) à un compte inscrit par l'API ; rôles relus à chaque requête."""
    from app.modules.users import service as users_service

    user = await db.get(User, uuid.UUID(str(user_id)))
    users_service.add_role(user, role)
    await db.commit()
    return user


async def create_review(
    db: AsyncSession, space: Space, author_id: uuid.UUID | str, *, rating: int = 4, comment: str = "Très bon accueil."
) -> Review:
    """Avis publié, par le service (note du lieu recalculée comme en vrai)."""
    from app.modules.reviews import service as reviews_service
    from app.modules.reviews.schemas import ReviewUpsert

    author = await db.get(User, uuid.UUID(str(author_id)))
    await reviews_service.upsert_my_review(db, author, space.id, ReviewUpsert(rating=rating, comment=comment))
    return await db.scalar(select(Review).where(Review.space_id == space.id, Review.user_id == author.id))


async def report_review(db: AsyncSession, review: Review, reporter_id: uuid.UUID | str, *, reason: str = "spam") -> None:
    """Signalement par le service (masquage automatique au 3e signalement ouvert)."""
    from app.modules.reviews import service as reviews_service
    from app.modules.reviews.schemas import ReviewReportCreate

    reporter = await db.get(User, uuid.UUID(str(reporter_id)))
    await reviews_service.report_review(db, reporter, review.id, ReviewReportCreate(reason=reason))