"""Schémas du module ticketing."""

import uuid
from datetime import datetime
from enum import Enum

from pydantic import AwareDatetime, BaseModel, Field, model_validator

from app.core.enums import OrderStatus, TicketStatus


class Availability(str, Enum):
    AVAILABLE = "available"     # en vente
    LOW = "low"                 # « Dernières places »
    SOLD_OUT = "sold_out"       # « Complet »
    NOT_STARTED = "not_started" # vente pas encore ouverte
    ENDED = "ended"             # vente terminée


# ----------------------------------------------------------------------
# Catégories de billets
# ----------------------------------------------------------------------

class TicketTypeCreate(BaseModel):
    name: str = Field(min_length=2, max_length=80)
    description: str | None = Field(None, max_length=500)
    price: int = Field(ge=0, le=10_000_000, description="FCFA ; 0 = gratuit sur inscription")
    quantity: int = Field(gt=0, le=1_000_000)
    sales_start_at: AwareDatetime | None = None
    sales_end_at: AwareDatetime | None = None
    max_per_order: int = Field(10, ge=1, le=50)
    requires_attendee_name: bool = False
    sort_order: int = 0

    @model_validator(mode="after")
    def check(self) -> "TicketTypeCreate":
        if self.sales_start_at and self.sales_end_at and self.sales_end_at <= self.sales_start_at:
            raise ValueError("La fin de vente doit être postérieure au début de vente")
        return self


class TicketTypeUpdate(BaseModel):
    """Le prix ne change plus dès qu'un billet a été vendu (voir service)."""
    name: str | None = Field(None, min_length=2, max_length=80)
    description: str | None = Field(None, max_length=500)
    price: int | None = Field(None, ge=0, le=10_000_000)
    quantity: int | None = Field(None, gt=0, le=1_000_000)
    sales_start_at: AwareDatetime | None = None
    sales_end_at: AwareDatetime | None = None
    max_per_order: int | None = Field(None, ge=1, le=50)
    requires_attendee_name: bool | None = None
    sort_order: int | None = None
    is_active: bool | None = None


class TicketTypePublicOut(BaseModel):
    """Écran « Choisir les billets »."""
    id: uuid.UUID
    name: str
    description: str | None
    price: int
    availability: Availability
    remaining: int | None          # affiché seulement quand il reste peu de places
    max_per_order: int
    requires_attendee_name: bool
    sales_start_at: datetime | None
    sales_end_at: datetime | None


class TicketTypeBusinessOut(BaseModel):
    id: uuid.UUID
    event_id: uuid.UUID
    name: str
    description: str | None
    price: int
    quantity: int
    sold_count: int
    reserved_count: int
    available: int
    availability: Availability
    sales_start_at: datetime | None
    sales_end_at: datetime | None
    max_per_order: int
    requires_attendee_name: bool
    sort_order: int
    is_active: bool
    created_at: datetime


# ----------------------------------------------------------------------
# Commandes
# ----------------------------------------------------------------------

class OrderItemIn(BaseModel):
    ticket_type_id: uuid.UUID
    quantity: int = Field(ge=1, le=50)
    # Un nom par billet, obligatoire si la catégorie l'exige
    attendee_names: list[str] | None = Field(None, max_length=50)

    @model_validator(mode="after")
    def check(self) -> "OrderItemIn":
        if self.attendee_names is not None:
            self.attendee_names = [n.strip() for n in self.attendee_names]
            if len(self.attendee_names) != self.quantity or any(len(n) < 2 for n in self.attendee_names):
                raise ValueError("Indiquez un nom de participant valide pour chaque billet")
        return self


class OrderCreate(BaseModel):
    event_id: uuid.UUID
    items: list[OrderItemIn] = Field(min_length=1, max_length=10)
    # Générée par l'app avant l'envoi : un double appui ne crée pas deux commandes
    idempotency_key: str = Field(min_length=8, max_length=64)

    @model_validator(mode="after")
    def check(self) -> "OrderCreate":
        ids = [i.ticket_type_id for i in self.items]
        if len(ids) != len(set(ids)):
            raise ValueError("Chaque catégorie de billets ne doit apparaître qu'une fois")
        return self


class OrderEventOut(BaseModel):
    id: uuid.UUID
    slug: str
    title: str
    cover_url: str | None
    starts_at: datetime
    ends_at: datetime
    venue_name: str


class OrderItemOut(BaseModel):
    ticket_type_id: uuid.UUID
    ticket_type_name: str
    quantity: int
    unit_price: int
    line_total: int
    attendee_names: list[str] | None


class OrderOut(BaseModel):
    """Récapitulatif (avant paiement) et confirmation (après)."""
    id: uuid.UUID
    reference: str
    status: OrderStatus
    event: OrderEventOut
    items: list[OrderItemOut]
    subtotal: int                    # montant à payer
    currency: str
    is_free: bool                    # aucun paiement nécessaire
    expires_at: datetime | None      # compte à rebours du paiement
    paid_at: datetime | None
    created_at: datetime


class OrderBusinessOut(OrderOut):
    """Vue organisateur / admin : décomposition financière et acheteur."""
    buyer_name: str
    buyer_phone: str
    buyer_email: str | None
    commission_amount: int
    payment_fee_amount: int
    net_amount: int


# ----------------------------------------------------------------------
# Billets
# ----------------------------------------------------------------------

class TicketEventOut(OrderEventOut):
    address: str | None
    city_name: str
    commune_name: str | None


class TicketOut(BaseModel):
    """Écran « Mes billets » : billet numérique (§20)."""
    id: uuid.UUID
    code: str                        # PSH-2026-X7A93K
    status: TicketStatus
    ticket_type_name: str
    price: int
    attendee_name: str | None
    event: TicketEventOut
    order_reference: str
    qr_token: str | None             # présent uniquement si le billet est valide
    used_at: datetime | None
    created_at: datetime


class TicketBusinessOut(BaseModel):
    """Liste des billets côté organisateur."""
    id: uuid.UUID
    code: str
    status: TicketStatus
    ticket_type_name: str
    price: int
    attendee_name: str | None
    buyer_name: str
    order_reference: str
    used_at: datetime | None
    created_at: datetime