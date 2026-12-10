"""
Journal d'audit (cahier des charges §37 : journalisation, contrôle des accès administrateurs).

Une ligne par action d'administration ou action financière sensible,
réussie OU refusée. Écrit dans sa propre transaction (conservé même si
l'action est annulée). Jamais modifié ni supprimé par l'API.
"""

import uuid
from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, Index, String, Uuid, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.models_base import Base, UUIDMixin


class AuditLog(UUIDMixin, Base):
    __tablename__ = "audit_logs"
    __table_args__ = (
        Index("ix_audit_logs_created", "created_at"),
        Index("ix_audit_logs_actor_created", "actor_id", "created_at"),
        Index("ix_audit_logs_resource_target", "resource", "target_id"),
    )

    # --- Qui (copie au moment de l'action) ---
    actor_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="SET NULL")
    )
    actor_name: Mapped[str] = mapped_column(String(150))
    actor_roles: Mapped[list[str]] = mapped_column(JSONB)

    # --- Quoi / sur quoi ---
    action: Mapped[str] = mapped_column(String(200))        # « POST /admin/spaces/{space_id}/publish »
    resource: Mapped[str] = mapped_column(String(50))       # spaces, events, finance…
    target_id: Mapped[uuid.UUID | None] = mapped_column(Uuid)
    path_params: Mapped[dict] = mapped_column(JSONB, default=dict, server_default="{}")
    payload: Mapped[dict | None] = mapped_column(JSONB)     # contenu envoyé, nettoyé

    # --- Résultat ---
    outcome: Mapped[str] = mapped_column(String(10))        # success / failure
    error_code: Mapped[str | None] = mapped_column(String(60))

    # --- Contexte ---
    ip_address: Mapped[str | None] = mapped_column(String(45))
    user_agent: Mapped[str | None] = mapped_column(String(300))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )