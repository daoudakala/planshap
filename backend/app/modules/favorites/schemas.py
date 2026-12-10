"""Schémas du module favorites."""

from pydantic import BaseModel


class FavoritesSummaryOut(BaseModel):
    """Compteurs pour l'écran Profil (« 6 Favoris ») et les onglets de l'écran Favoris."""
    spaces: int
    cities: int
    events: int = 0          # renseigné quand le module events existera
    announcements: int = 0   # renseigné quand le module announcements existera
    total: int