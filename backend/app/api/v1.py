"""
Agrégation de toutes les routes de l'API v1.

Monté dans main.py sous settings.API_V1_PREFIX (/api/v1).

⚠ FastAPI copie les routes au moment de include_router :
chaque sous-router (business, admin, scan, webhooks) doit recevoir
TOUS ses routers AVANT d'être inclus dans api_router (en bas du fichier).

Préfixes (architecture) :
  /...          public + utilisateurs
  /business/... gestionnaires d'espace, organisateurs
  /admin/...    administrateurs
  /scan/...     contrôleurs
  /webhooks/... prestataires de paiement
"""

from fastapi import APIRouter, Depends
from app.core.audit import audit_trail
from app.modules.audit.router_admin import router as audit_admin_router

from app.modules.announcements.router import router as announcements_router
from app.modules.announcements.router_admin import router as announcements_admin_router
from app.modules.announcements.router_business import router as announcements_business_router
from app.modules.auth.router import router as auth_router
from app.modules.catalog.router import router as catalog_router
from app.modules.catalog.router_admin import router as catalog_admin_router
from app.modules.events.router import router as events_router
from app.modules.events.router_admin import router as events_admin_router
from app.modules.events.router_business import router as events_business_router

from app.modules.favorites.router import router as favorites_router
from app.modules.feed.router import router as feed_router
from app.modules.finance.router_admin import router as finance_admin_router
from app.modules.finance.router_business import router as finance_business_router
from app.modules.geo.router import router as geo_router
from app.modules.geo.router_admin import router as geo_admin_router
from app.modules.media.router import router as media_router
from app.modules.notifications.router import router as notifications_router
from app.modules.organizers.router import router as organizers_router
from app.modules.organizers.router_admin import router as organizers_admin_router
from app.modules.organizers.router_business import router as organizers_business_router
from app.modules.payments.router import router as payments_router
from app.modules.payments.router_admin import router as payments_admin_router
from app.modules.payments.webhooks import router as payments_webhooks_router
from app.modules.reviews.router import router as reviews_router
from app.modules.reviews.router_admin import router as reviews_admin_router
from app.modules.scanning.router import router as scanning_router
from app.modules.spaces.router import router as spaces_router
from app.modules.spaces.router_admin import router as spaces_admin_router
from app.modules.spaces.router_business import router as spaces_business_router
from app.modules.stats.router_admin import router as stats_admin_router
from app.modules.stats.router_business import router as stats_business_router
from app.modules.ticketing.router import router as ticketing_router
from app.modules.ticketing.router_admin import router as ticketing_admin_router
from app.modules.ticketing.router_business import router as ticketing_business_router
from app.modules.users.router import router as users_router
from app.modules.users.router_admin import router as users_admin_router

# ----------------------------------------------------------------------
# Public / utilisateurs
# ----------------------------------------------------------------------
public_router = APIRouter()
public_router.include_router(auth_router)
public_router.include_router(users_router)
public_router.include_router(favorites_router)
public_router.include_router(geo_router)
public_router.include_router(catalog_router)
public_router.include_router(spaces_router)
public_router.include_router(reviews_router)
public_router.include_router(announcements_router)
public_router.include_router(organizers_router)
public_router.include_router(events_router)
public_router.include_router(ticketing_router)
public_router.include_router(payments_router)
public_router.include_router(notifications_router)
public_router.include_router(feed_router)
public_router.include_router(media_router)
# ----------------------------------------------------------------------
# Business
# ----------------------------------------------------------------------
business_router = APIRouter(prefix="/business")
business_router.include_router(spaces_business_router)
business_router.include_router(announcements_business_router)
business_router.include_router(organizers_business_router, dependencies=[Depends(audit_trail)])
business_router.include_router(events_business_router)
business_router.include_router(ticketing_business_router)
business_router.include_router(finance_business_router, dependencies=[Depends(audit_trail)])
business_router.include_router(stats_business_router)
# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------
admin_router = APIRouter(prefix="/admin", dependencies=[Depends(audit_trail)])
admin_router.include_router(spaces_admin_router)
admin_router.include_router(reviews_admin_router)
admin_router.include_router(announcements_admin_router)
admin_router.include_router(organizers_admin_router)
admin_router.include_router(events_admin_router)
admin_router.include_router(ticketing_admin_router)
admin_router.include_router(payments_admin_router)
admin_router.include_router(finance_admin_router)
admin_router.include_router(stats_admin_router)
admin_router.include_router(audit_admin_router)
admin_router.include_router(users_admin_router)
admin_router.include_router(geo_admin_router)
admin_router.include_router(catalog_admin_router)
# ----------------------------------------------------------------------
# Scan
# ----------------------------------------------------------------------
scan_router = APIRouter(prefix="/scan")
scan_router.include_router(scanning_router)

# ----------------------------------------------------------------------
# Webhooks
# ----------------------------------------------------------------------
webhooks_router = APIRouter(prefix="/webhooks")
webhooks_router.include_router(payments_webhooks_router)

# ----------------------------------------------------------------------
# Assemblage final (toujours en dernier)
# ----------------------------------------------------------------------
api_router = APIRouter()
api_router.include_router(public_router)
api_router.include_router(business_router)
api_router.include_router(admin_router)
api_router.include_router(scan_router)
api_router.include_router(webhooks_router)