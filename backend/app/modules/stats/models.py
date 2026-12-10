"""
Tables du module stats (cahier des charges §22, §33, §45).

Agrégats JOURNALIERS (jour = date locale Africa/Abidjan) — une ligne par
élément et par jour, jamais une ligne par vue :
- space_daily_views         : vues / visiteurs uniques d'une fiche lieu
- event_daily_views         : vues / visiteurs uniques d'une fiche événement
- announcement_daily_views  : vues / visiteurs uniques d'une annonce
- search_terms_daily        : termes recherchés (normalisés)

Aucune donnée personnelle : le dédoublonnage des visiteurs se fait dans Redis
(empreinte anonyme, expirée après 2 jours).
"""

import uuid
from datetime import date

from sqlalchemy import Date, ForeignKey, Integer, String, Uuid
from sqlalchemy.orm import Mapped, mapped_column

from app.core.models_base import Base


class SpaceDailyView(Base):
    __tablename__ = "space_daily_views"

    space_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("spaces.id", ondelete="CASCADE"), primary_key=True
    )
    day: Mapped[date] = mapped_column(Date, primary_key=True, index=True)
    views: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    visitors: Mapped[int] = mapped_column(Integer, default=0, server_default="0")


class EventDailyView(Base):
    __tablename__ = "event_daily_views"

    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="CASCADE"), primary_key=True
    )
    day: Mapped[date] = mapped_column(Date, primary_key=True, index=True)
    views: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    visitors: Mapped[int] = mapped_column(Integer, default=0, server_default="0")


class AnnouncementDailyView(Base):
    __tablename__ = "announcement_daily_views"

    announcement_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("announcements.id", ondelete="CASCADE"), primary_key=True
    )
    day: Mapped[date] = mapped_column(Date, primary_key=True, index=True)
    views: Mapped[int] = mapped_column(Integer, default=0, server_default="0")
    visitors: Mapped[int] = mapped_column(Integer, default=0, server_default="0")


class SearchTermDaily(Base):
    __tablename__ = "search_terms_daily"

    term: Mapped[str] = mapped_column(String(100), primary_key=True)   # normalisé (minuscules, sans accents)
    day: Mapped[date] = mapped_column(Date, primary_key=True, index=True)
    count: Mapped[int] = mapped_column(Integer, default=0, server_default="0")