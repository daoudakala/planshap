"""Schémas du module stats."""

import uuid
from datetime import date, datetime

from pydantic import BaseModel

from app.core.enums import EventStatus
from app.modules.finance.schemas import BalanceOut


# ----------------------------------------------------------------------
# Séries journalières (tous les jours de la période, même vides)
# ----------------------------------------------------------------------

class DailyPoint(BaseModel):
    day: date
    views: int = 0
    visitors: int = 0
    tickets_sold: int = 0
    revenue: int = 0          # ventes brutes (FCFA)


class AdminDailyPoint(BaseModel):
    day: date
    signups: int = 0
    tickets_sold: int = 0
    revenue: int = 0


# ----------------------------------------------------------------------
# Événement
# ----------------------------------------------------------------------

class TicketTypeSales(BaseModel):
    ticket_type_id: uuid.UUID
    name: str
    price: int
    quantity: int
    sold: int
    revenue: int
    fill_rate: float          # % de la jauge de la catégorie


class EventStatsOut(BaseModel):
    event_id: uuid.UUID
    title: str
    status: EventStatus
    period_days: int
    # Sur la période
    views: int
    visitors: int
    paid_orders: int
    tickets_sold: int
    revenue: int
    conversion_rate: float | None     # commandes payées / visiteurs, en %
    # Depuis le début
    total_tickets_sold: int
    total_revenue: int
    capacity: int | None
    by_ticket_type: list[TicketTypeSales]
    daily: list[DailyPoint]


# ----------------------------------------------------------------------
# Lieu
# ----------------------------------------------------------------------

class SpaceStatsOut(BaseModel):
    space_id: uuid.UUID
    name: str
    period_days: int
    views: int
    visitors: int
    favorites: int                    # total actuel
    rating_avg: float
    rating_count: int
    new_reviews: int                  # sur la période
    announcement_views: int           # vues de ses annonces sur la période
    daily: list[DailyPoint]


# ----------------------------------------------------------------------
# Organisateur (§22 « Vue principale » + « Statistiques »)
# ----------------------------------------------------------------------

class UpcomingEventStat(BaseModel):
    id: uuid.UUID
    title: str
    starts_at: datetime
    status: EventStatus
    tickets_sold: int
    capacity: int | None


class OrganizerDashboardOut(BaseModel):
    organizer_id: uuid.UUID
    period_days: int
    active_events: int
    upcoming_events: list[UpcomingEventStat]
    total_tickets_sold: int           # depuis le début
    # Sur la période
    views: int
    visitors: int
    paid_orders: int
    tickets_sold: int
    revenue: int
    conversion_rate: float | None
    balance: BalanceOut               # ventes brutes, commission, frais, disponible, retraits…
    daily: list[DailyPoint]


# ----------------------------------------------------------------------
# Administration (§33)
# ----------------------------------------------------------------------

class RankedItem(BaseModel):
    id: uuid.UUID | None
    label: str
    value: int                        # métrique principale (vues, billets, recherches…)
    secondary: int | None = None      # ex. chiffre d'affaires pour un événement


class AdminOverviewOut(BaseModel):
    period_days: int
    users_total: int
    users_new: int
    users_active: int
    organizers_total: int
    organizers_selling: int           # niveau 4, actifs
    spaces_published: int
    events_upcoming: int
    cities_covered: int
    tickets_sold: int
    gross_sales: int
    commissions: int
    successful_payments: int
    withdrawals_completed: int        # montant
    withdrawals_pending: int          # nombre de demandes à traiter
    top_categories: list[RankedItem]  # vues des lieux par catégorie
    top_spaces: list[RankedItem]
    top_events: list[RankedItem]      # billets vendus (secondary = CA)
    popular_searches: list[RankedItem]
    daily: list[AdminDailyPoint]