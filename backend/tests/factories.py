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

from geoalchemy2.elements import WKTElement
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus
from app.modules.organizers.models import Organizer, OrganizerStatus
from app.modules.events.models import Event
from app.modules.geo.models import City, Region
from app.modules.organizers.models import Organizer
from app.modules.ticketing.models import TicketType
from app.core.enums import PriceLevel, SpaceStatus
from app.modules.catalog.models import Category
from app.modules.spaces.models import Space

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


async def create_organizer(db: AsyncSession, *, verification_level: int = 4) -> Organizer:
    organizer = Organizer(
        slug=_slug("organizer"),
        name="Organisateur Test",
        verification_level=verification_level,
        verified_at=now() if verification_level > 1 else None,
        status=OrganizerStatus.ACTIVE,
    )
    db.add(organizer)
    await db.commit()
    return organizer


async def create_event(
    db: AsyncSession,
    *,
    organizer: Organizer,
    city: City,
    starts_in: timedelta = timedelta(days=7),
    duration: timedelta = timedelta(hours=4),
    title: str = "Concert Test",
) -> Event:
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
        status=EventStatus.PUBLISHED,
        published_at=now(),
    )
    db.add(event)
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
) -> Space:
    """Lieu publié, avec GPS, couverture, description et téléphone (conditions de publication)."""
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
        status=SpaceStatus.PUBLISHED,
        published_at=now(),
    )
    db.add(space)
    await db.commit()
    return space