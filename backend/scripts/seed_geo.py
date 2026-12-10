"""
Données géographiques de base : régions, villes, communes, quartiers.

Idempotent : peut être relancé sans créer de doublons (recherche par slug,
mise à jour des valeurs existantes).

Coordonnées : centres APPROXIMATIFS, suffisants pour « Près de vous ».
À affiner depuis le back-office.

Usage (depuis backend/) : python scripts/seed_geo.py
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
from app.modules.geo.models import City, Commune, Neighborhood, Region  # noqa: E402
from app.modules.geo.schemas import Coordinates  # noqa: E402
from app.modules.geo.service import coordinates_to_geom  # noqa: E402

# (nom de la région, [ (ville, lat, lng, mise_en_avant, description, communes) ])
# communes : None = ville sans découpage (commune unique du même nom)
#            sinon liste de (commune, lat, lng, [quartiers])
GEO_DATA = [
    (
        "District autonome d'Abidjan",
        [
            (
                "Abidjan", 5.3600, -4.0083, True,
                "Capitale économique, entre lagune Ébrié et océan Atlantique.",
                [
                    ("Abobo", 5.4180, -4.0200, []),
                    ("Adjamé", 5.3600, -4.0250, []),
                    ("Attécoubé", 5.3350, -4.0400, []),
                    ("Cocody", 5.3600, -3.9700, [
                        "Riviera", "Riviera Palmeraie", "Angré", "Deux-Plateaux",
                        "Danga", "Ambassades", "Blockhauss",
                    ]),
                    ("Koumassi", 5.2950, -3.9500, []),
                    ("Marcory", 5.3050, -3.9850, [
                        "Zone 4", "Biétry", "Marcory Résidentiel", "Anoumabo",
                    ]),
                    ("Plateau", 5.3230, -4.0170, []),
                    ("Port-Bouët", 5.2550, -3.9300, ["Vridi", "Gonzagueville"]),
                    ("Treichville", 5.2950, -4.0050, []),
                    ("Yopougon", 5.3450, -4.0800, ["Niangon", "Selmer", "Toits Rouges", "Maroc"]),
                    ("Anyama", 5.4950, -4.0520, []),
                    ("Bingerville", 5.3550, -3.8850, []),
                    ("Songon", 5.3100, -4.2600, []),
                ],
            ),
        ],
    ),
    (
        "District autonome de Yamoussoukro",
        [
            ("Yamoussoukro", 6.8276, -5.2893, True,
             "Capitale politique, célèbre pour sa basilique Notre-Dame-de-la-Paix.", None),
        ],
    ),
    (
        "Région du Sud-Comoé",
        [
            ("Grand-Bassam", 5.2118, -3.7388, True,
             "Ancienne capitale coloniale, quartier France classé au patrimoine mondial de l'UNESCO.",
             None),
            ("Assinie", 5.1333, -3.2833, True,
             "Plages, lagune et week-ends au bord de l'océan.", None),
        ],
    ),
    (
        "Région du Tonkpi",
        [
            ("Man", 7.4125, -7.5539, True,
             "La ville aux dix-huit montagnes : cascades, Dent de Man, ponts de lianes.", None),
        ],
    ),
    (
        "Région de San-Pédro",
        [
            ("San-Pédro", 4.7485, -6.6363, False, "Ville portuaire du sud-ouest.", None),
        ],
    ),
    (
        "Région du Poro",
        [
            ("Korhogo", 9.4580, -5.6296, False,
             "Capitale du Nord, artisanat sénoufo et toiles de Korhogo.", None),
        ],
    ),
]


def _geom(lat: float | None, lng: float | None):  # noqa: ANN202
    if lat is None or lng is None:
        return None
    return coordinates_to_geom(Coordinates(latitude=lat, longitude=lng))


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
    counts = {"régions": 0, "villes": 0, "communes": 0, "quartiers": 0}

    for r_order, (region_name, cities) in enumerate(GEO_DATA):
        region, created = await _upsert(
            db, Region, {"slug": slugify(region_name)},
            {"name": region_name, "sort_order": r_order, "is_active": True},
        )
        counts["régions"] += created

        for c_order, (city_name, lat, lng, featured, description, communes) in enumerate(cities):
            city, created = await _upsert(
                db, City, {"slug": slugify(city_name)},
                {
                    "region_id": region.id,
                    "name": city_name,
                    "location": _geom(lat, lng),
                    "is_featured": featured,
                    "description": description,
                    "sort_order": c_order,
                    "is_active": True,
                },
            )
            counts["villes"] += created

            # Ville sans découpage : commune unique du même nom
            commune_list = communes or [(city_name, lat, lng, [])]

            for m_order, (commune_name, m_lat, m_lng, neighborhoods) in enumerate(commune_list):
                commune, created = await _upsert(
                    db, Commune, {"city_id": city.id, "slug": slugify(commune_name)},
                    {
                        "name": commune_name,
                        "location": _geom(m_lat, m_lng),
                        "sort_order": m_order,
                        "is_active": True,
                    },
                )
                counts["communes"] += created

                for n_order, neighborhood_name in enumerate(neighborhoods):
                    _, created = await _upsert(
                        db, Neighborhood,
                        {"commune_id": commune.id, "slug": slugify(neighborhood_name)},
                        {"name": neighborhood_name, "sort_order": n_order, "is_active": True},
                    )
                    counts["quartiers"] += created

    await db.commit()
    print("Créés :", ", ".join(f"{v} {k}" for k, v in counts.items()))


async def main() -> None:
    async with async_session_factory() as db:
        await seed(db)
    await dispose_engine()


if __name__ == "__main__":
    asyncio.run(main())