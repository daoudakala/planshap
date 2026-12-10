"""Schémas du module scanning."""

import uuid
from datetime import datetime

from pydantic import AwareDatetime, BaseModel, Field

from app.core.enums import OrganizerMemberRole, ScanResult, TicketStatus


# ----------------------------------------------------------------------
# Événements à contrôler
# ----------------------------------------------------------------------

class ScannableEventOut(BaseModel):
    id: uuid.UUID
    title: str
    cover_url: str | None
    starts_at: datetime
    ends_at: datetime
    venue_name: str
    organizer_name: str
    my_role: OrganizerMemberRole | None     # None pour un admin
    tickets_sold: int
    entered: int
    scan_open: bool                          # contrôle ouvert maintenant
    scan_opens_at: datetime
    scan_closes_at: datetime


# ----------------------------------------------------------------------
# Scan en ligne
# ----------------------------------------------------------------------

class ScanVerifyIn(BaseModel):
    event_id: uuid.UUID                      # événement contrôlé par l'appareil
    token: str = Field(min_length=10, max_length=300)
    device_id: str | None = Field(None, max_length=100)
    gate: str | None = Field(None, max_length=50)


class ScannedTicketOut(BaseModel):
    code: str
    ticket_type_name: str
    attendee_name: str | None
    buyer_name: str


class ScanOut(BaseModel):
    """Réponse affichée en plein écran (vert / rouge)."""
    result: ScanResult
    granted: bool
    message: str                              # ex. « Accès autorisé — VIP »
    ticket: ScannedTicketOut | None = None
    first_used_at: datetime | None = None     # pour ALREADY_USED
    first_used_by: str | None = None          # nom du contrôleur du premier passage
    first_used_gate: str | None = None
    scanned_at: datetime


# ----------------------------------------------------------------------
# Hors-ligne
# ----------------------------------------------------------------------

class ManifestTicketOut(BaseModel):
    id: uuid.UUID
    v: int                                    # version du QR attendue
    code: str
    status: TicketStatus
    ticket_type_name: str
    attendee_name: str | None
    used_at: datetime | None


class ManifestOut(BaseModel):
    """Téléchargé avant l'événement, conservé sur l'appareil de contrôle."""
    event_id: uuid.UUID
    event_title: str
    generated_at: datetime
    public_key: str                           # clé Ed25519 (base64) pour vérifier les QR
    scan_opens_at: datetime
    scan_closes_at: datetime
    tickets: list[ManifestTicketOut]


class OfflineScanIn(BaseModel):
    client_scan_id: str = Field(min_length=8, max_length=64)
    token: str = Field(min_length=10, max_length=300)
    scanned_at: AwareDatetime
    local_result: ScanResult                  # ce que l'appareil a décidé sur place
    device_id: str | None = Field(None, max_length=100)
    gate: str | None = Field(None, max_length=50)


class SyncIn(BaseModel):
    scans: list[OfflineScanIn] = Field(min_length=1, max_length=500)


class SyncItemOut(BaseModel):
    client_scan_id: str
    result: ScanResult                        # décision du serveur
    conflict: bool                            # accordé hors-ligne mais déjà utilisé ailleurs
    message: str


class SyncOut(BaseModel):
    processed: int
    granted: int
    conflicts: int
    already_synced: int                       # renvoyés une seconde fois (ignorés)
    items: list[SyncItemOut]


# ----------------------------------------------------------------------
# Tableau de bord du contrôle
# ----------------------------------------------------------------------

class TicketTypeEntryStats(BaseModel):
    ticket_type_name: str
    sold: int
    entered: int


class RecentScanOut(BaseModel):
    result: ScanResult
    code: str | None
    ticket_type_name: str | None
    controller_name: str
    gate: str | None
    scanned_at: datetime
    is_offline: bool
    is_conflict: bool


class ScanStatsOut(BaseModel):
    event_id: uuid.UUID
    sold: int                                 # billets valides + utilisés
    entered: int                              # billets utilisés
    remaining: int
    refused_scans: int                        # tentatives refusées
    conflicts: int                            # doublons détectés à la synchronisation
    by_ticket_type: list[TicketTypeEntryStats]
    recent: list[RecentScanOut]