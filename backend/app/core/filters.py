"""
Socle de filtres commun (lieux, annonces, événements, flux unifié).

Garantit que « Ce soir », « Ce week-end », « Gratuit », « Près de moi » ou la
recherche texte se comportent exactement de la même façon dans tous les écrans.

Toutes les périodes sont calculées en heure locale (Africa/Abidjan),
puis comparées à des dates stockées en UTC.
"""

from datetime import date, datetime, time, timedelta
from enum import Enum
from zoneinfo import ZoneInfo

from geoalchemy2 import Geography
from sqlalchemy import ColumnElement, and_, cast, func

from app.core.config import settings


# ======================================================================
# Dates
# ======================================================================

class DatePreset(str, Enum):
    TODAY = "today"             # Aujourd'hui
    TONIGHT = "tonight"         # Ce soir (18h → 06h)
    TOMORROW = "tomorrow"       # Demain
    THIS_WEEK = "this_week"     # Cette semaine (maintenant → dimanche minuit)
    WEEKEND = "weekend"         # Ce week-end (vendredi 18h → dimanche minuit)
    NEXT_WEEK = "next_week"     # Semaine prochaine (lundi → dimanche)
    CUSTOM = "custom"           # Choisir… (date_from / date_to)


EVENING_START = time(18, 0)
NIGHT_END = time(6, 0)


def local_tz() -> ZoneInfo:
    return ZoneInfo(settings.DEFAULT_TIMEZONE)


def local_now() -> datetime:
    return datetime.now(local_tz())


def _at(day: date, t: time = time(0, 0)) -> datetime:
    return datetime.combine(day, t, tzinfo=local_tz())


def resolve_date_range(
    preset: DatePreset | None,
    *,
    date_from: date | None = None,
    date_to: date | None = None,
    now: datetime | None = None,
) -> tuple[datetime, datetime] | None:
    """
    Convertit un préréglage en intervalle [début, fin[ en heure locale.
    Retourne None si aucun filtre de date n'est demandé.
    """
    if preset is None:
        return None

    now = now or local_now()
    today = now.date()
    monday = today - timedelta(days=today.weekday())
    next_monday = monday + timedelta(days=7)

    if preset == DatePreset.TODAY:
        return _at(today), _at(today + timedelta(days=1))
    if preset == DatePreset.TONIGHT:
        return _at(today, EVENING_START), _at(today + timedelta(days=1), NIGHT_END)
    if preset == DatePreset.TOMORROW:
        tomorrow = today + timedelta(days=1)
        return _at(tomorrow), _at(tomorrow + timedelta(days=1))
    if preset == DatePreset.THIS_WEEK:
        return now, _at(next_monday)
    if preset == DatePreset.WEEKEND:
        friday_evening = _at(monday + timedelta(days=4), EVENING_START)
        return max(now, friday_evening), _at(next_monday)
    if preset == DatePreset.NEXT_WEEK:
        return _at(next_monday), _at(next_monday + timedelta(days=7))

    # CUSTOM : dates incluses ; une seule borne possible
    start = _at(date_from) if date_from else now
    end = _at(date_to + timedelta(days=1)) if date_to else _at(start.date() + timedelta(days=366))
    return start, end


def period_overlaps(
    starts_at: ColumnElement,
    ends_at: ColumnElement,
    period: tuple[datetime, datetime],
) -> ColumnElement[bool]:
    """
    Vrai si [starts_at, ends_at] chevauche la période.
    Sans date de fin, l'élément est considéré ponctuel (ends_at = starts_at).
    Ex. une soirée 22h–04h apparaît dans « Ce soir ».
    """
    start, end = period
    return and_(starts_at < end, func.coalesce(ends_at, starts_at) >= start)


# ======================================================================
# Prix
# ======================================================================

class PriceFilter(str, Enum):
    FREE = "free"   # Gratuit
    PAID = "paid"   # Payant


# ======================================================================
# Texte (sans accents, tolérant aux fautes)
# ======================================================================

SIMILARITY_THRESHOLD = 0.3


def escape_like(value: str) -> str:
    return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")


def normalized(expr):  # noqa: ANN001,ANN201
    """Minuscules + sans accents : « Événement » et « evenement » se valent."""
    return func.unaccent(func.lower(expr))


def text_match(column, term: str) -> tuple[ColumnElement[bool], ColumnElement[float]]:  # noqa: ANN001
    """
    Retourne (condition, score de similarité) pour une recherche sur une colonne.
    La condition accepte une sous-chaîne OU une similarité suffisante (fautes de frappe).
    """
    column_normalized = normalized(column)
    similarity = func.similarity(column_normalized, normalized(term))
    condition = column_normalized.like(normalized(f"%{escape_like(term)}%"), escape="\\") | (
        similarity > SIMILARITY_THRESHOLD
    )
    return condition, similarity


# ======================================================================
# Distance (PostGIS, en mètres)
# ======================================================================

def user_point(lat: float, lng: float):  # noqa: ANN201
    return cast(func.ST_SetSRID(func.ST_MakePoint(lng, lat), 4326), Geography(srid=4326))


def distance_from(location_column, lat: float, lng: float):  # noqa: ANN001,ANN201
    return func.ST_Distance(cast(location_column, Geography(srid=4326)), user_point(lat, lng))


def within_radius(location_column, lat: float, lng: float, radius_km: float) -> ColumnElement[bool]:  # noqa: ANN001
    return func.ST_DWithin(
        cast(location_column, Geography(srid=4326)), user_point(lat, lng), radius_km * 1000
    )