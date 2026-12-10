"""
Table du module scanning (cahier des charges §21 et §40).

- ticket_scans : journal de CHAQUE tentative de scan (accordée ou refusée),
  en ligne ou synchronisée après un contrôle hors-ligne.

Sert à :
- afficher « Déjà utilisé à 21h42 par Awa (porte B) » ;
- détecter les fraudes (billet présenté plusieurs fois, faux QR répétés) ;
- les statistiques d'entrée en temps réel.

Idempotence de la synchronisation : (controller_id, client_scan_id) est unique,
une app qui renvoie le même lot de scans ne crée pas de doublons.
"""

import uuid
from datetime import datetime

from sqlalchemy import (
    Boolean,
    DateTime,
    ForeignKey,
    Index,
    String,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.enums import ScanResult, pg_enum
from app.core.models_base import Base, UUIDMixin


class TicketScan(UUIDMixin, Base):
    __tablename__ = "ticket_scans"
    __table_args__ = (
        UniqueConstraint("controller_id", "client_scan_id", name="uq_ticket_scans_controller_client"),
        Index("ix_ticket_scans_event_scanned", "event_id", "scanned_at"),
        Index("ix_ticket_scans_ticket", "ticket_id"),
    )

    event_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("events.id", ondelete="RESTRICT")
    )
    # NULL si le QR est illisible ou falsifié (aucun billet identifiable)
    ticket_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("tickets.id", ondelete="RESTRICT")
    )
    controller_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="RESTRICT"), index=True
    )

    result: Mapped[ScanResult] = mapped_column(pg_enum(ScanResult, "scan_result"))

    # Empreinte SHA-256 du QR présenté : repère les faux QR présentés plusieurs fois
    token_hash: Mapped[str] = mapped_column(String(64), index=True)

    # Heure du scan sur l'appareil (hors-ligne : antérieure à la réception)
    scanned_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    received_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    is_offline: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")
    # Conflit détecté à la synchronisation : billet accepté hors-ligne alors qu'il était déjà utilisé
    is_conflict: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")

    client_scan_id: Mapped[str | None] = mapped_column(String(64))   # généré par l'app (hors-ligne)
    device_id: Mapped[str | None] = mapped_column(String(100))
    gate: Mapped[str | None] = mapped_column(String(50))             # porte / point de contrôle