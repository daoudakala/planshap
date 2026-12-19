"""
Session du dashboard Web : refresh token dans un cookie HttpOnly au lieu du corps de la réponse.

Une requête « Web » porte l'en-tête `X-PlanShap-Client: web` et vient d'une origine de CORS_ORIGINS.
L'en-tête personnalisé déclenche une requête préalable CORS (un site tiers ne peut pas l'envoyer)
et l'origine est vérifiée en plus : double protection contre la falsification de requête (CSRF).
Le cookie : HttpOnly (illisible en JavaScript), Secure, SameSite=Lax, limité à /api/v1/auth.
Les apps mobiles n'envoient pas l'en-tête : refresh token dans le corps, comme avant.
"""

from fastapi import Request, Response

from app.core.config import settings
from app.core.exceptions import ForbiddenError, UnauthorizedError
from app.modules.auth.schemas import TokenPair

WEB_CLIENT_HEADER = "x-planshap-client"
WEB_CLIENT_VALUE = "web"


def is_web_request(request: Request) -> bool:
    """Requête du dashboard Web ; refusée (403 `invalid_origin`) si son origine n'est pas autorisée."""
    if request.headers.get(WEB_CLIENT_HEADER) != WEB_CLIENT_VALUE:
        return False
    origin = (request.headers.get("origin") or "").rstrip("/")
    if not origin or origin not in settings.cors_origins_list:
        raise ForbiddenError("Origine non autorisée", code="invalid_origin")
    return True


def cookie_token(request: Request) -> str | None:
    return request.cookies.get(settings.REFRESH_COOKIE_NAME) or None


def require_cookie_token(request: Request) -> str:
    token = cookie_token(request)
    if token is None:
        raise UnauthorizedError("Session expirée, reconnectez-vous", code="invalid_refresh_token")
    return token


def _cookie_options() -> dict:
    return {
        "path": settings.refresh_cookie_path,
        "domain": settings.REFRESH_COOKIE_DOMAIN or None,
        "secure": settings.REFRESH_COOKIE_SECURE,
        "httponly": True,
        "samesite": "lax",
    }


def deliver(response: Response, pair: TokenPair, *, web: bool) -> TokenPair:
    """Web : refresh token posé en cookie et retiré du corps ; mobile : réponse inchangée."""
    if not web:
        return pair
    response.set_cookie(
        settings.REFRESH_COOKIE_NAME,
        pair.refresh_token or "",
        max_age=settings.REFRESH_TOKEN_EXPIRE_DAYS * 24 * 3600,
        **_cookie_options(),
    )
    return pair.model_copy(update={"refresh_token": None})


def clear_cookie(response: Response) -> None:
    response.delete_cookie(settings.REFRESH_COOKIE_NAME, **_cookie_options())
