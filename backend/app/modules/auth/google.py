"""
Vérification des jetons Google Sign-In (id_token envoyé par l'app Flutter).

La vérification est synchrone dans google-auth (téléchargement + cache des
certificats Google) : on l'exécute dans un thread pour ne pas bloquer l'API.
"""

import asyncio
from dataclasses import dataclass

from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token

from app.core.config import settings
from app.core.exceptions import BadRequestError, UnauthorizedError

# Session réutilisée : les certificats Google sont mis en cache entre deux appels
_transport_request = google_requests.Request()


@dataclass(frozen=True)
class GoogleIdentity:
    sub: str
    email: str | None
    email_verified: bool
    name: str | None
    picture: str | None


def _verify_sync(token: str) -> dict:
    # audience=None : on contrôle nous-mêmes l'audience (plusieurs client IDs : Android, iOS, Web)
    return google_id_token.verify_oauth2_token(token, _transport_request, audience=None)


async def verify_google_id_token(token: str) -> GoogleIdentity:
    allowed_audiences = settings.google_client_ids_list
    if not allowed_audiences:
        raise BadRequestError("Connexion Google non configurée", code="google_not_configured")

    try:
        claims = await asyncio.to_thread(_verify_sync, token)
    except ValueError as exc:
        raise UnauthorizedError("Jeton Google invalide", code="invalid_google_token") from exc

    if claims.get("aud") not in allowed_audiences:
        raise UnauthorizedError("Jeton Google invalide", code="invalid_google_token")

    email = claims.get("email")
    return GoogleIdentity(
        sub=claims["sub"],
        email=email.strip().lower() if email else None,
        email_verified=bool(claims.get("email_verified")),
        name=claims.get("name"),
        picture=claims.get("picture"),
    )