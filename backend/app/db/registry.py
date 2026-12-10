"""
Registre central des models.

Importer ce module garantit que toutes les tables sont déclarées dans
Base.metadata, ce qui est nécessaire pour :
- résoudre les clés étrangères entre modules (ex. user_profiles → cities) ;
- l'autogénération des migrations Alembic (alembic/env.py importe ce fichier).

À compléter à chaque nouveau module, dans l'ordre des dépendances.
"""

from app.core.models_base import Base

# --- Référentiels ---
from app.modules.geo import models as geo_models  # noqa: F401
from app.modules.catalog import models as catalog_models  # noqa: F401

# --- Utilisateurs ---
from app.modules.users import models as users_models  # noqa: F401
# --- Espaces ---
from app.modules.spaces import models as spaces_models  # noqa: F401
# --- Reviews ---
from app.modules.reviews import models as reviews_models
# --- Annonces ---
from app.modules.announcements import models as announcements_models  # noqa: F401
# --- Événements ---
from app.modules.events import models as events_models  # noqa: F401
# --- Billetterie et paiements ---
from app.modules.ticketing import models as ticketing_models  # noqa: F401
from app.modules.payments import models as payments_models  # noqa: F401
# --- Contrôle des billets ---
from app.modules.scanning import models as scanning_models  # noqa: F401
# --- Finance ---
from app.modules.finance import models as finance_models  # noqa: F401
# --- Notifications ---
from app.modules.notifications import models as notifications_models  # noqa: F401
# --- Statistiques ---
from app.modules.stats import models as stats_models  # noqa: F401
# --- Audit ---
from app.modules.audit import models as audit_models  # noqa: F401
# --- Favoris ---
from app.modules.favorites import models as favorites_models  # noqa: F401

# --- Organisateurs ---
from app.modules.organizers import models as organizers_models  # noqa: F401

# --- À venir : spaces, ticketing,
#     payments, finance, scanning, notifications, stats, audit

__all__ = ["Base"]