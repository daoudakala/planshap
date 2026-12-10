"""
Horaires d'ouverture : « Ouvert maintenant » (Python et SQL) et résumé lisible.

Conventions (voir SpaceOpeningHours) :
- opens_at <  closes_at : créneau dans la journée
- opens_at >  closes_at : créneau qui se termine le lendemain (« 22h – 04h », « 9h – 00h »)
- opens_at == closes_at : ouvert 24h/24 ce jour-là
- jour sans créneau     : fermé
"""

from collections.abc import Sequence
from datetime import datetime, time
from typing import Protocol
from zoneinfo import ZoneInfo

from sqlalchemy import ColumnElement, and_, exists, or_, select

from app.core.config import settings
from app.modules.spaces.models import Space, SpaceOpeningHours
from app.modules.spaces.schemas import OpeningSlot

DAY_NAMES = ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"]


class SlotLike(Protocol):
    day_of_week: int
    opens_at: time
    closes_at: time


def local_now() -> datetime:
    """Heure locale de la plateforme (Africa/Abidjan)."""
    return datetime.now(ZoneInfo(settings.DEFAULT_TIMEZONE))


# ----------------------------------------------------------------------
# Ouvert maintenant ?
# ----------------------------------------------------------------------

def _slot_covers(slot: SlotLike, day: int, t: time) -> bool:
    opens, closes = slot.opens_at, slot.closes_at

    if opens == closes:                       # 24h/24
        return slot.day_of_week == day
    if opens < closes:                        # créneau dans la journée
        return slot.day_of_week == day and opens <= t < closes
    # créneau de nuit : partie du jour même, puis partie du lendemain
    if slot.day_of_week == day and t >= opens:
        return True
    return slot.day_of_week == (day - 1) % 7 and t < closes


def is_open_at(slots: Sequence[SlotLike], moment: datetime) -> bool | None:
    """None si aucun horaire n'est renseigné (on ne sait pas)."""
    if not slots:
        return None
    day = moment.weekday()
    t = moment.time().replace(microsecond=0, tzinfo=None)
    return any(_slot_covers(slot, day, t) for slot in slots)


def open_now_condition(moment: datetime) -> ColumnElement[bool]:
    """Même règle que is_open_at, en SQL (filtre « Ouvert maintenant » paginé)."""
    day = moment.weekday()
    previous_day = (day - 1) % 7
    t = moment.time().replace(microsecond=0, tzinfo=None)
    h = SpaceOpeningHours

    condition = or_(
        and_(
            h.day_of_week == day,
            or_(
                h.opens_at == h.closes_at,
                and_(h.opens_at < h.closes_at, h.opens_at <= t, h.closes_at > t),
                and_(h.opens_at > h.closes_at, h.opens_at <= t),
            ),
        ),
        and_(h.day_of_week == previous_day, h.opens_at > h.closes_at, h.closes_at > t),
    )
    return exists(select(h.id).where(h.space_id == Space.id, condition))


# ----------------------------------------------------------------------
# Normalisation et résumé
# ----------------------------------------------------------------------

def normalize_slots(slots: Sequence[OpeningSlot]) -> list[OpeningSlot]:
    """Supprime les doublons exacts et trie par jour puis heure d'ouverture."""
    unique = {(s.day_of_week, s.opens_at, s.closes_at) for s in slots}
    return [
        OpeningSlot(day_of_week=d, opens_at=o, closes_at=c)
        for d, o, c in sorted(unique)
    ]


def _format_time(t: time) -> str:
    """09:00 → 9h ; 09:30 → 9h30 ; 00:00 → 00h."""
    hour = "00" if t.hour == 0 else str(t.hour)
    return f"{hour}h" if t.minute == 0 else f"{hour}h{t.minute:02d}"


def _format_slot(opens: time, closes: time) -> str:
    if opens == closes:
        return "24h/24"
    return f"{_format_time(opens)} – {_format_time(closes)}"


def _format_days(first: int, last: int) -> str:
    if first == last:
        return DAY_NAMES[first]
    return f"du {DAY_NAMES[first]} au {DAY_NAMES[last]}"


def summarize(slots: Sequence[SlotLike]) -> str | None:
    """
    Résumé affiché sur la fiche :
    - « Du lundi au dimanche, 9h – 00h »
    - « Du lundi au vendredi, 8h – 15h / 18h – 23h · Samedi, 10h – 02h »
    """
    if not slots:
        return None

    per_day: list[tuple[tuple[time, time], ...]] = []
    for day in range(7):
        day_slots = sorted((s.opens_at, s.closes_at) for s in slots if s.day_of_week == day)
        per_day.append(tuple(day_slots))

    # Regroupe les jours consécutifs ayant exactement les mêmes créneaux
    groups: list[tuple[int, int, tuple[tuple[time, time], ...]]] = []
    for day, signature in enumerate(per_day):
        if not signature:
            continue
        if groups and groups[-1][1] == day - 1 and groups[-1][2] == signature:
            first, _, sig = groups[-1]
            groups[-1] = (first, day, sig)
        else:
            groups.append((day, day, signature))

    parts = [
        f"{_format_days(first, last)}, " + " / ".join(_format_slot(o, c) for o, c in signature)
        for first, last, signature in groups
    ]
    text = " · ".join(parts)
    return text[:1].upper() + text[1:]