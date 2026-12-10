"""
Utilitaires transverses sans logique métier.
"""

import re
import secrets
import unicodedata
from datetime import UTC, datetime


def utcnow() -> datetime:
    return datetime.now(UTC)


def slugify(value: str, max_length: int = 140) -> str:
    """
    « Art & Culture » → « art-culture »
    « Port-Bouët »    → « port-bouet »
    « Le Jardin des Saveurs » → « le-jardin-des-saveurs »
    """
    normalized = unicodedata.normalize("NFKD", value)
    ascii_only = normalized.encode("ascii", "ignore").decode("ascii")
    slug = re.sub(r"[^a-zA-Z0-9]+", "-", ascii_only).strip("-").lower()
    return slug[:max_length].rstrip("-") or "item"


# Sans caractères ambigus (0/O, 1/I/L) : lisible et dictable au contrôle d'entrée
_CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"


def random_code(length: int = 6) -> str:
    return "".join(secrets.choice(_CODE_ALPHABET) for _ in range(length))


def generate_ticket_code(year: int | None = None) -> str:
    """Identifiant unique de billet, ex. PSH-2026-X7A93K (cahier des charges §20)."""
    return f"PSH-{year or utcnow().year}-{random_code(6)}"