"""
Référentiels de base : catégories (celles du prototype + Résidences du cahier
des charges), types, services, catégories d'événements, centres d'intérêt.

Idempotent : recherche par slug, mise à jour des valeurs existantes.
Couleurs reprises du prototype (pastilles de l'accueil).

Usage (depuis backend/) : python scripts/seed_catalog.py
"""

import asyncio
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sqlalchemy import select  # noqa: E402
from sqlalchemy.ext.asyncio import AsyncSession  # noqa: E402

import app.db.registry  # noqa: E402,F401
from app.core.database import async_session_factory, dispose_engine  # noqa: E402
from app.core.utils import slugify  # noqa: E402
from app.modules.catalog.models import (  # noqa: E402
    Category,
    EventCategory,
    Interest,
    Service,
    SpaceType,
)

# (nom, icône, couleur, affichée sur l'accueil, [types])
CATEGORIES = [
    ("Restaurants", "restaurant", "#E8743B", True, [
        "Cuisine ivoirienne", "Maquis", "Gastronomique", "Africaine", "Européenne",
        "Libanaise", "Asiatique", "Pizzeria", "Fast-food", "Café & Brunch",
    ]),
    ("Hôtels", "hotel", "#4A90D9", True, [
        "Luxe", "Business", "Boutique-hôtel", "Resort", "Économique",
    ]),
    ("Plages", "beach", "#3DAE6B", True, [
        "Plage publique", "Plage privée", "Complexe balnéaire",
    ]),
    ("Art & Culture", "museum", "#9B7FD1", True, [
        "Musée", "Galerie", "Centre culturel", "Monument", "Architecture",
        "Site historique", "Atelier d'artiste", "Artisanat", "Théâtre", "Street art",
    ]),
    ("Tourisme", "place", "#C4A07A", True, [
        "Parc national", "Réserve naturelle", "Site naturel", "Cascade", "Visite guidée",
    ]),
    ("Loisirs", "leisure", "#E8B931", True, [
        "Parc d'attractions", "Cinéma", "Bowling", "Salle de jeux", "Sport", "Spa & Bien-être",
    ]),
    ("Bars & Lounges", "bar", "#4FB3D9", True, [
        "Rooftop", "Lounge", "Bar", "Bar à cocktails", "Night-club",
    ]),
    ("Shopping", "shopping", "#E04E5A", True, [
        "Centre commercial", "Marché", "Boutique", "Artisanat local",
    ]),
    ("Résidences", "apartment", "#7C8C9A", False, [
        "Appartement meublé", "Villa", "Résidence hôtelière",
    ]),
]

# (nom, icône)
SERVICES = [
    ("Wi-Fi", "wifi"),
    ("Parking", "parking"),
    ("Climatisation", "ac"),
    ("Terrasse", "terrace"),
    ("Piscine", "pool"),
    ("Vue sur mer", "sea_view"),
    ("Musique live", "live_music"),
    ("Espace enfants", "kids"),
    ("Accès personnes à mobilité réduite", "accessible"),
    ("Réservation", "booking"),
    ("Livraison", "delivery"),
    ("Paiement Mobile Money", "mobile_money"),
    ("Carte bancaire", "card"),
]

# (nom, icône, couleur)
EVENT_CATEGORIES = [
    ("Concerts", "concert", "#D75639"),
    ("Soirées", "party", "#9B7FD1"),
    ("Vie nocturne", "nightlife", "#3B3F6B"),
    ("Brunch", "brunch", "#E8B931"),
    ("Expositions", "exhibition", "#4FB3D9"),
    ("Festivals", "festival", "#E8743B"),
    ("Spectacles", "show", "#E04E5A"),
    ("Conférences", "conference", "#7C8C9A"),
    ("Sport", "sport", "#3DAE6B"),
    ("Activités culturelles", "culture", "#C4A07A"),
]

# (nom, icône, slug de catégorie de lieu liée, slug de catégorie d'événement liée)
# Liste de l'écran Profil « Centres d'intérêt »
INTERESTS = [
    ("Restaurants", "restaurant", "restaurants", "brunch"),
    ("Hôtels", "hotel", "hotels", None),
    ("Plages", "beach", "plages", None),
    ("Art & Culture", "museum", "art-culture", "expositions"),
    ("Tourisme", "place", "tourisme", None),
    ("Loisirs", "leisure", "loisirs", None),
    ("Bars & Lounges", "bar", "bars-lounges", "soirees"),
    ("Shopping", "shopping", "shopping", None),
    ("Sports", "sport", None, "sport"),
    ("Bien-être", "wellness", None, None),
    ("Patrimoine", "heritage", None, "activites-culturelles"),
    ("Autres", "other", None, None),
]


async def _upsert(db: AsyncSession, model, lookup: dict, values: dict):  # noqa: ANN001,ANN202
    obj = await db.scalar(select(model).filter_by(**lookup))
    if obj is None:
        obj = model(**lookup, **values)
        db.add(obj)
        await db.flush()
        return obj, True
    for key, value in values.items():
        setattr(obj, key, value)
    return obj, False


async def seed(db: AsyncSession) -> None:
    counts = {"catégories": 0, "types": 0, "services": 0, "catégories d'événements": 0, "intérêts": 0}
    category_ids: dict[str, object] = {}
    event_category_ids: dict[str, object] = {}

    for order, (name, icon, color, on_home, types) in enumerate(CATEGORIES):
        category, created = await _upsert(
            db, Category, {"slug": slugify(name)},
            {"name": name, "icon": icon, "color": color, "show_on_home": on_home,
             "sort_order": order, "is_active": True},
        )
        counts["catégories"] += created
        category_ids[category.slug] = category.id

        for t_order, type_name in enumerate(types):
            _, created = await _upsert(
                db, SpaceType, {"category_id": category.id, "slug": slugify(type_name)},
                {"name": type_name, "sort_order": t_order, "is_active": True},
            )
            counts["types"] += created

    for order, (name, icon) in enumerate(SERVICES):
        _, created = await _upsert(
            db, Service, {"slug": slugify(name)},
            {"name": name, "icon": icon, "sort_order": order, "is_active": True},
        )
        counts["services"] += created

    for order, (name, icon, color) in enumerate(EVENT_CATEGORIES):
        event_category, created = await _upsert(
            db, EventCategory, {"slug": slugify(name)},
            {"name": name, "icon": icon, "color": color, "sort_order": order, "is_active": True},
        )
        counts["catégories d'événements"] += created
        event_category_ids[event_category.slug] = event_category.id

    for order, (name, icon, category_slug, event_category_slug) in enumerate(INTERESTS):
        _, created = await _upsert(
            db, Interest, {"slug": slugify(name)},
            {
                "name": name,
                "icon": icon,
                "category_id": category_ids.get(category_slug) if category_slug else None,
                "event_category_id": (
                    event_category_ids.get(event_category_slug) if event_category_slug else None
                ),
                "sort_order": order,
                "is_active": True,
            },
        )
        counts["intérêts"] += created

    await db.commit()
    print("Créés :", ", ".join(f"{v} {k}" for k, v in counts.items()))


async def main() -> None:
    async with async_session_factory() as db:
        await seed(db)
    await dispose_engine()


if __name__ == "__main__":
    asyncio.run(main())