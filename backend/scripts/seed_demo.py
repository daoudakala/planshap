"""
Contenu de démonstration publié : lieux, organisateur, événements (billetterie), annonces.

Idempotent : tout est retrouvé par slug (comptes : par téléphone) puis mis à jour.
Les dates sont relatives à « maintenant » (heure d'Abidjan = UTC) et recalculées à chaque
exécution : « Ce soir », « Demain », « Ce week-end », « Semaine prochaine » restent testables.

Statuts écrits directement (publié, vérifié, à la une) : aucune notification push n'est
déclenchée. Les calculs dérivés passent par le service propriétaire (events_service.set_pricing).

Refuse de s'exécuter en production.

Prérequis : seed_geo.py et seed_catalog.py.
Usage (depuis backend/) : python scripts/seed_demo.py
"""

import asyncio
import inspect
import sys
from datetime import UTC, date, datetime, time, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from geoalchemy2 import Geography, Geometry  # noqa: E402
from geoalchemy2.elements import WKTElement  # noqa: E402
from sqlalchemy import delete, select  # noqa: E402
from sqlalchemy import inspect as sa_inspect  # noqa: E402
from sqlalchemy.ext.asyncio import AsyncSession  # noqa: E402

import app.db.registry  # noqa: E402,F401
from app.core.config import settings  # noqa: E402
from app.core.database import async_session_factory, dispose_engine  # noqa: E402
from app.core.enums import (  # noqa: E402
    AnnouncementStatus,
    AnnouncementType,
    EventStatus,
    OrganizerMemberRole,
    OrganizerStatus,
    PriceLevel,
    SpaceManagerRole,
    SpaceStatus,
    UserRole,
    UserStatus,
)
from app.core.security import hash_password  # noqa: E402
from app.core.utils import slugify  # noqa: E402
from app.modules.announcements.models import Announcement, AnnouncementCategoryLink  # noqa: E402
from app.modules.catalog.models import Category, EventCategory, Service, SpaceType  # noqa: E402
from app.modules.events import service as events_service  # noqa: E402
from app.modules.events.models import Event, EventCategoryLink  # noqa: E402
from app.modules.geo.models import City, Commune  # noqa: E402
from app.modules.organizers.models import Organizer, OrganizerMember  # noqa: E402
from app.modules.spaces.models import Space, SpaceManager, SpaceOpeningHours, SpaceService  # noqa: E402
from app.modules.ticketing.models import TicketType  # noqa: E402
from app.modules.users.models import User, UserProfile, UserRoleAssignment  # noqa: E402

DEMO_PASSWORD = "Demo2026!"

# ======================================================================
# Dates relatives (Abidjan = UTC toute l'année)
# ======================================================================

NOW = datetime.now(UTC)
TODAY = NOW.date()
MONDAY = TODAY - timedelta(days=TODAY.weekday())
NEXT_MONDAY = MONDAY + timedelta(days=7)
SATURDAY = max(MONDAY + timedelta(days=5), TODAY)  # dimanche : « ce week-end » = aujourd'hui
SUNDAY = MONDAY + timedelta(days=6)
FEATURED_UNTIL = NOW + timedelta(days=30)


def day(offset: int) -> date:
    return TODAY + timedelta(days=offset)


def at(on: date, hour: int, minute: int = 0) -> datetime:
    return datetime.combine(on, time(hour, minute), tzinfo=UTC)


# ======================================================================
# Données
# ======================================================================

ACCOUNTS = [
    # (clé, téléphone, nom, rôles)
    ("establishment", "+2250700000101", "Démo Établissement", [UserRole.USER, UserRole.SPACE_MANAGER]),
    ("organizer", "+2250700000102", "Démo Organisateur", [UserRole.USER, UserRole.ORGANIZER]),
    ("visitor", "+2250700000103", "Démo Visiteur", [UserRole.USER]),
]

EVERY_DAY = range(7)

# slug, nom, catégorie, type, ville, commune, (lat, lng), budget, prix indicatif,
# horaires [(jours, ouverture, fermeture)], services, à la une, description
SPACES = [
    ("demo-maquis-coin-des-amis", "Maquis Le Coin des Amis", "Restaurants", "Maquis",
     "abidjan", "cocody", (5.3549, -3.9877), PriceLevel.BUDGET, 4000,
     [(EVERY_DAY, "11:00", "23:30")], ["Terrasse", "Parking", "Paiement Mobile Money"], True,
     "Poisson braisé, attiéké et alloco dans une ambiance conviviale."),
    ("demo-jardin-de-cocody", "Le Jardin de Cocody", "Restaurants", "Cuisine ivoirienne",
     "abidjan", "cocody", (5.3601, -3.9902), PriceLevel.MODERATE, 12000,
     [(range(1, 7), "12:00", "22:30")], ["Wi-Fi", "Terrasse", "Climatisation", "Réservation"], False,
     "Cuisine ivoirienne revisitée dans un jardin ombragé."),
    ("demo-brasserie-du-plateau", "Brasserie du Plateau", "Restaurants", "Européenne",
     "abidjan", "plateau", (5.3197, -4.0170), PriceLevel.PREMIUM, 25000,
     [(range(0, 6), "12:00", "15:00")], ["Wi-Fi", "Climatisation", "Carte bancaire"], False,
     "Brasserie d'affaires au cœur du Plateau."),
    ("demo-rooftop-lagune", "Rooftop Lagune", "Bars & Lounges", "Rooftop",
     "abidjan", "plateau", (5.3230, -4.0190), PriceLevel.PREMIUM, 8000,
     [(EVERY_DAY, "18:00", "02:00")], ["Musique live", "Wi-Fi", "Carte bancaire"], True,
     "Vue panoramique sur la lagune Ébrié, cocktails et DJ sets."),
    ("demo-lounge-le-baobab", "Lounge Le Baobab", "Bars & Lounges", "Lounge",
     "abidjan", "marcory", (5.3010, -3.9820), PriceLevel.MODERATE, 6000,
     [(range(2, 7), "19:00", "03:00")], ["Musique live", "Parking", "Paiement Mobile Money"], False,
     "Lounge afro-chic, soirées à thème toute la semaine."),
    ("demo-hotel-palmiers-assinie", "Hôtel Les Palmiers d'Assinie", "Hôtels", "Resort",
     "assinie", None, (5.1330, -3.2830), PriceLevel.PREMIUM, 85000,
     [], ["Piscine", "Vue sur mer", "Wi-Fi", "Parking", "Climatisation"], False,
     "Resort les pieds dans l'eau entre lagune et océan."),
    ("demo-plage-sable-dor", "Plage Sable d'Or", "Plages", "Plage privée",
     "assinie", None, (5.1300, -3.2700), PriceLevel.MODERATE, 5000,
     [(EVERY_DAY, "08:00", "19:00")], ["Parking", "Vue sur mer", "Espace enfants"], False,
     "Plage privée, transats et restauration sur place."),
    ("demo-musee-arts-lagune", "Musée des Arts de la Lagune", "Art & Culture", "Musée",
     "abidjan", "plateau", (5.3250, -4.0230), PriceLevel.FREE, None,
     [(range(1, 7), "09:00", "18:00")], ["Climatisation", "Accès personnes à mobilité réduite"], False,
     "Collections d'art contemporain ivoirien et expositions temporaires."),
    ("demo-galerie-couleurs-afrique", "Galerie Couleurs d'Afrique", "Art & Culture", "Galerie",
     "abidjan", "cocody", (5.3480, -3.9950), PriceLevel.FREE, None,
     [(range(1, 6), "10:00", "19:00")], ["Climatisation"], False,
     "Galerie de jeunes artistes, vernissages réguliers."),
    ("demo-espace-akwaba", "Espace Akwaba", "Art & Culture", "Centre culturel",
     "abidjan", "marcory", (5.3000, -3.9900), PriceLevel.MODERATE, None,
     [], ["Parking", "Musique live"], False,
     "Salle de concerts et de spectacles de 800 places."),
    ("demo-parc-aventure-banco", "Parc Aventure Banco", "Loisirs", "Parc d'attractions",
     "abidjan", "yopougon", (5.3800, -4.0600), PriceLevel.MODERATE, 7000,
     [(range(2, 7), "09:00", "18:00")], ["Parking", "Espace enfants"], False,
     "Accrobranche et jeux en pleine nature."),
    ("demo-marche-artisanal-treichville", "Marché Artisanal de Treichville", "Shopping", "Marché",
     "abidjan", "treichville", (5.2950, -4.0050), PriceLevel.BUDGET, None,
     [(range(0, 6), "08:00", "18:00")], ["Paiement Mobile Money"], False,
     "Pagnes, sculptures et bijoux d'artisans locaux."),
]

# Lieu libre (événement hors fiche PLAN SHAP)
FREE_VENUE = ("Auditorium de la Lagune", "Boulevard de la République", "abidjan", "plateau", (5.3215, -4.0205))


def _events() -> list[dict]:
    return [
        dict(slug="demo-live-afro-jazz-rooftop", title="Live Afro Jazz au Rooftop",
             categories=["Concerts"], space="demo-rooftop-lagune",
             starts=at(TODAY, 21), ends=at(day(1), 3), featured=True, min_age=None,
             tickets=[("Standard", 5000, 200), ("VIP", 15000, 40)],
             description="Quartet afro-jazz en live face à la lagune."),
        dict(slug="demo-coupe-decale-night", title="Coupé-Décalé Night",
             categories=["Soirées", "Vie nocturne"], space="demo-lounge-le-baobab",
             starts=at(day(1), 22), ends=at(day(2), 4), featured=False, min_age=18,
             tickets=[("Standard", 3000, 300)],
             description="Les meilleurs DJs de la scène coupé-décalé."),
        dict(slug="demo-afrobeats-party-samedi", title="Afrobeats Party du Samedi",
             categories=["Soirées"], space="demo-espace-akwaba",
             starts=at(SATURDAY, 22), ends=at(SATURDAY + timedelta(days=1), 4), featured=True, min_age=18,
             tickets=[("Early bird", 3000, 100), ("Standard", 5000, 400)],
             description="Afrobeats, amapiano et coupé-décalé jusqu'au bout de la nuit."),
        dict(slug="demo-brunch-dominical-jardin", title="Brunch Dominical au Jardin",
             categories=["Brunch"], space="demo-jardin-de-cocody",
             starts=at(SUNDAY, 11), ends=at(SUNDAY, 15), featured=False, min_age=None,
             tickets=[("Formule brunch", 12000, 60)],
             description="Buffet ivoirien et international, musique acoustique."),
        dict(slug="demo-festival-lagune-sound", title="Festival Lagune Sound",
             categories=["Festivals", "Concerts"], space="demo-plage-sable-dor",
             starts=at(day(3), 16), ends=at(day(5), 23), featured=True, min_age=None,
             tickets=[("Pass 1 jour", 10000, 1000), ("Pass 3 jours", 25000, 500)],
             description="Trois jours de concerts sur la plage d'Assinie."),
        dict(slug="demo-expo-regards-abidjan", title="Exposition « Regards d'Abidjan »",
             categories=["Expositions"], space="demo-musee-arts-lagune",
             starts=at(TODAY, 10), ends=at(day(14), 18), featured=False, min_age=None,
             tickets=[("Entrée libre", 0, 500)],
             description="Photographies de la ville par douze artistes ivoiriens."),
        dict(slug="demo-conference-tech-culture", title="Conférence Tech & Culture",
             categories=["Conférences"], space=None,
             starts=at(NEXT_MONDAY + timedelta(days=2), 18), ends=at(NEXT_MONDAY + timedelta(days=2), 21),
             featured=False, min_age=None, tickets=[],
             description="Le numérique au service des industries culturelles ivoiriennes."),
        dict(slug="demo-tournoi-maracana-plage", title="Tournoi de Maracana sur la plage",
             categories=["Sport"], space="demo-plage-sable-dor",
             starts=at(NEXT_MONDAY + timedelta(days=5), 9), ends=at(NEXT_MONDAY + timedelta(days=5), 18),
             featured=False, min_age=None, tickets=[],
             description="Tournoi amical ouvert à tous, inscription sur place."),
        dict(slug="demo-concert-acoustique-passe", title="Concert Acoustique (passé)",
             categories=["Concerts"], space="demo-espace-akwaba",
             starts=at(day(-7), 20), ends=at(day(-7), 23), featured=False, min_age=None,
             tickets=[("Standard", 5000, 300)],
             description="Événement passé : ne doit apparaître dans aucun préréglage de date."),
    ]


def _announcements() -> list[dict]:
    return [
        dict(slug="demo-happy-hour-rooftop", space="demo-rooftop-lagune", type=AnnouncementType.HAPPY_HOUR,
             title="Happy hour 18 h – 20 h : cocktails à moitié prix", categories=["Vie nocturne"],
             starts=at(day(-3), 18), ends=at(day(25), 20), is_free=False, price_from=2500, featured=True),
        dict(slug="demo-promo-garba-maquis", space="demo-maquis-coin-des-amis", type=AnnouncementType.PROMOTION,
             title="Garba + boisson à 1 500 FCFA", categories=[],
             starts=at(day(-1), 11), ends=at(day(10), 23), is_free=False, price_from=1500, featured=True),
        dict(slug="demo-karaoke-baobab", space="demo-lounge-le-baobab", type=AnnouncementType.PARTY,
             title="Soirée karaoké tous les jeudis", categories=["Soirées"],
             starts=at(day(-10), 20), ends=at(day(60), 23), is_free=True, price_from=None, featured=False),
        dict(slug="demo-nouveau-spa-palmiers", space="demo-hotel-palmiers-assinie", type=AnnouncementType.NEW,
             title="Nouveau : spa face à la mer", categories=[],
             starts=at(day(-5), 9), ends=at(day(30), 20), is_free=False, price_from=None, featured=False),
        dict(slug="demo-journee-plage-dejeuner", space="demo-plage-sable-dor", type=AnnouncementType.SPECIAL_OFFER,
             title="Journée plage + déjeuner : 15 000 FCFA", categories=[],
             starts=at(day(3), 9), ends=at(day(40), 18), is_free=False, price_from=15000, featured=False),
        dict(slug="demo-nocturne-musee", space="demo-musee-arts-lagune", type=AnnouncementType.INFORMATION,
             title="Nocturne gratuite le premier vendredi du mois", categories=["Expositions"],
             starts=at(day(-2), 18), ends=at(day(30), 22), is_free=True, price_from=None, featured=False),
    ]


# ======================================================================
# Outils
# ======================================================================

def _geo_attribute(model) -> str | None:  # noqa: ANN001
    """Nom de la colonne PostGIS du model (trouvé automatiquement)."""
    for attribute in sa_inspect(model).column_attrs:
        if isinstance(attribute.columns[0].type, (Geography, Geometry)):
            return attribute.key
    return None


def _point(lat: float, lng: float) -> WKTElement:
    return WKTElement(f"POINT({lng} {lat})", srid=4326)


def _time(value: str) -> time:
    hours, minutes = value.split(":")
    return time(int(hours), int(minutes))


async def _upsert(db: AsyncSession, model, lookup: dict, values: dict):  # noqa: ANN001,ANN202
    obj = await db.scalar(select(model).filter_by(**lookup))
    created = obj is None
    if created:
        obj = model(**lookup, **values)
        db.add(obj)
    else:
        for key, value in values.items():
            setattr(obj, key, value)
    await db.flush()
    return obj, created


async def _require(db: AsyncSession, model, label: str, **lookup):  # noqa: ANN001,ANN202
    obj = await db.scalar(select(model).filter_by(**lookup))
    if obj is None:
        raise SystemExit(f"{label} introuvable ({lookup}) : lance d'abord seed_geo.py et seed_catalog.py.")
    return obj


class Geo:
    """Villes et communes du seed_geo (Assinie : repli sur Abidjan si absente)."""

    def __init__(self, db: AsyncSession) -> None:
        self.db = db
        self._cities: dict[str, City] = {}

    async def city(self, slug: str) -> City:
        if slug not in self._cities:
            city = await self.db.scalar(select(City).filter_by(slug=slug))
            if city is None:
                print(f"  ! ville « {slug} » absente du référentiel : rattachement à Abidjan")
                city = await _require(self.db, City, "Ville Abidjan", slug="abidjan")
            self._cities[slug] = city
        return self._cities[slug]

    async def commune(self, city: City, slug: str | None) -> Commune | None:
        if slug is None:
            return None
        return await self.db.scalar(select(Commune).filter_by(city_id=city.id, slug=slug))


# ======================================================================
# Seed
# ======================================================================

async def seed(db: AsyncSession) -> dict[str, int]:
    counts = {"comptes": 0, "lieux": 0, "événements": 0, "billets": 0, "annonces": 0}
    space_geo = _geo_attribute(Space)
    event_geo = _geo_attribute(Event)
    geo = Geo(db)

    # --- Comptes ---
    users: dict[str, User] = {}
    for key, phone, name, roles in ACCOUNTS:
        user, created = await _upsert(
            db, User, {"phone": phone},
            {
                "full_name": name,
                "password_hash": hash_password(DEMO_PASSWORD),
                "status": UserStatus.ACTIVE,
                "phone_verified_at": NOW,
            },
        )
        if created:
            db.add(UserProfile(user_id=user.id))
            counts["comptes"] += 1
        for role in roles:
            await _upsert(db, UserRoleAssignment, {"user_id": user.id, "role": role}, {})
        users[key] = user

    # --- Organisateur vérifié niveau 4 (vente payante autorisée) ---
    abidjan = await geo.city("abidjan")
    organizer, _ = await _upsert(
        db, Organizer, {"slug": "demo-plan-shap-events"},
        {
            "name": "PLAN SHAP Démo Events",
            "description": "Organisateur de démonstration (contenu de test).",
            "city_id": abidjan.id,
            "phone": "+2250700000102",
            "legal_name": "PLAN SHAP Démo SARL",
            "rccm": "CI-ABJ-DEMO-0001",
            "verification_level": 4,
            "verified_at": NOW,
            "status": OrganizerStatus.ACTIVE,
            "created_by": users["organizer"].id,
        },
    )
    await _upsert(
        db, OrganizerMember, {"organizer_id": organizer.id, "user_id": users["organizer"].id},
        {"role": OrganizerMemberRole.OWNER},
    )

    # --- Lieux ---
    spaces: dict[str, Space] = {}
    for (slug, name, category_name, type_name, city_slug, commune_slug, (lat, lng), level, price,
         hours, services, featured, description) in SPACES:
        category = await _require(db, Category, "Catégorie", slug=slugify(category_name))
        space_type = await db.scalar(
            select(SpaceType).filter_by(category_id=category.id, slug=slugify(type_name))
        )
        city = await geo.city(city_slug)
        commune = await geo.commune(city, commune_slug)

        values = {
            "name": name,
            "category_id": category.id,
            "space_type_id": space_type.id if space_type else None,
            "description": description,
            "city_id": city.id,
            "commune_id": commune.id if commune else None,
            "phone": "+2250700000101",
            "whatsapp": "+2250700000101",
            "price_level": level,
            "price_indicative": price,
            "status": SpaceStatus.PUBLISHED,
            "published_at": NOW,
            "featured_until": FEATURED_UNTIL if featured else None,
            "created_by": users["establishment"].id,
        }
        if space_geo:
            values[space_geo] = _point(lat, lng)
        space, created = await _upsert(db, Space, {"slug": slug}, values)
        counts["lieux"] += int(created)
        spaces[slug] = space

        await _upsert(
            db, SpaceManager, {"space_id": space.id, "user_id": users["establishment"].id},
            {"role": SpaceManagerRole.OWNER},
        )

        # Horaires et services : remplacés à chaque exécution (liaisons, pas des entités métier)
        await db.execute(delete(SpaceOpeningHours).where(SpaceOpeningHours.space_id == space.id))
        for days, opens, closes in hours:
            for weekday in days:
                db.add(SpaceOpeningHours(
                    space_id=space.id, day_of_week=weekday, opens_at=_time(opens), closes_at=_time(closes),
                ))
        await db.execute(delete(SpaceService).where(SpaceService.space_id == space.id))
        for service_name in services:
            service = await db.scalar(select(Service).filter_by(slug=slugify(service_name)))
            if service:
                db.add(SpaceService(space_id=space.id, service_id=service.id))
        await db.flush()

    # --- Événements ---
    accepts_is_free = "is_free" in inspect.signature(events_service.set_pricing).parameters
    for data in _events():
        space = spaces.get(data["space"]) if data["space"] else None
        if space is not None:
            venue_name, address = space.name, None
            city_id, commune_id = space.city_id, space.commune_id
            location = getattr(space, space_geo) if space_geo else None
        else:
            venue_name, address, city_slug, commune_slug, (lat, lng) = FREE_VENUE
            city = await geo.city(city_slug)
            commune = await geo.commune(city, commune_slug)
            city_id, commune_id = city.id, (commune.id if commune else None)
            location = _point(lat, lng)

        values = {
            "organizer_id": organizer.id,
            "title": data["title"],
            "description": data["description"],
            "starts_at": data["starts"],
            "ends_at": data["ends"],
            "space_id": space.id if space else None,
            "venue_name": venue_name,
            "address": address,
            "city_id": city_id,
            "commune_id": commune_id,
            "capacity": sum(quantity for _, _, quantity in data["tickets"]) or None,
            "min_age": data["min_age"],
            "status": EventStatus.PUBLISHED,
            "submitted_at": NOW,
            "published_at": NOW,
            "featured_until": FEATURED_UNTIL if data["featured"] else None,
            "created_by": users["organizer"].id,
        }
        if event_geo and location is not None:
            values[event_geo] = location
        event, created = await _upsert(db, Event, {"slug": data["slug"]}, values)
        counts["événements"] += int(created)

        await db.execute(delete(EventCategoryLink).where(EventCategoryLink.event_id == event.id))
        for category_name in data["categories"]:
            category = await _require(db, EventCategory, "Catégorie d'événements", slug=slugify(category_name))
            db.add(EventCategoryLink(event_id=event.id, event_category_id=category.id))

        # Catégories de billets ; le prix d'une catégorie déjà vendue n'est jamais modifié
        for order, (ticket_name, ticket_price, quantity) in enumerate(data["tickets"]):
            existing = await db.scalar(select(TicketType).filter_by(event_id=event.id, name=ticket_name))
            if existing is None:
                db.add(TicketType(
                    event_id=event.id, name=ticket_name, price=ticket_price, quantity=quantity,
                    sales_end_at=data["ends"], sort_order=order, is_active=True,
                ))
                counts["billets"] += 1
            else:
                existing.quantity = max(quantity, existing.sold_count + existing.reserved_count)
                existing.sales_end_at = data["ends"]
                existing.is_active = True
                if existing.sold_count == 0:
                    existing.price = ticket_price
        await db.flush()

        # price_from / is_free : tenus par le service propriétaire
        paid = [price for _, price, _ in data["tickets"] if price > 0]
        pricing = {"price_from": min(paid) if paid else None}
        if accepts_is_free:
            pricing["is_free"] = not paid
        await events_service.set_pricing(db, event.id, **pricing)

    # --- Annonces ---
    for data in _announcements():
        space = spaces[data["space"]]
        announcement, created = await _upsert(
            db, Announcement, {"slug": data["slug"]},
            {
                "space_id": space.id,
                "title": data["title"],
                "type": data["type"],
                "description": f"{data['title']} chez {space.name}.",
                "starts_at": data["starts"],
                "ends_at": data["ends"],
                "is_free": data["is_free"],
                "price_from": data["price_from"],
                "status": AnnouncementStatus.PUBLISHED,
                "published_at": NOW,
                "featured_until": FEATURED_UNTIL if data["featured"] else None,
                "created_by": users["establishment"].id,
            },
        )
        counts["annonces"] += int(created)
        await db.execute(
            delete(AnnouncementCategoryLink).where(AnnouncementCategoryLink.announcement_id == announcement.id)
        )
        for category_name in data["categories"]:
            category = await _require(db, EventCategory, "Catégorie d'événements", slug=slugify(category_name))
            db.add(AnnouncementCategoryLink(announcement_id=announcement.id, event_category_id=category.id))
        await db.flush()

    if not space_geo or not event_geo:
        print("  ! colonne PostGIS introuvable sur Space ou Event : positions non renseignées")
    return counts


async def main() -> None:
    if settings.APP_ENV == "production":
        raise SystemExit("seed_demo refuse de s'exécuter en production (APP_ENV=production).")

    async with async_session_factory() as db:
        counts = await seed(db)
        await db.commit()
    await dispose_engine()

    print("Contenu de démonstration à jour (créés lors de cette exécution) :")
    for label, value in counts.items():
        print(f"  {label:<12} {value}")
    print(f"\nComptes de démonstration (mot de passe : {DEMO_PASSWORD}) :")
    for _, phone, name, _ in ACCOUNTS:
        print(f"  {name:<22} {phone}")


if __name__ == "__main__":
    asyncio.run(main())