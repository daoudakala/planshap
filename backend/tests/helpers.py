"""Fabriques et raccourcis partagés par les tests."""

import itertools
from typing import Any

from httpx import AsyncClient, Response

DEFAULT_PASSWORD = "Test2026!"

_phone_seq = itertools.count(1)


def new_phone() -> str:
    """Numéro ivoirien valide et unique dans la session : +22507XXXXXXXX."""
    return f"+22507{10_000_000 + next(_phone_seq):08d}"


def error_code(response: Response) -> str | None:
    """Code métier d'une réponse d'erreur {"error": {"code": …}}."""
    try:
        return response.json().get("error", {}).get("code")
    except ValueError:
        return None


def bearer(tokens: dict[str, Any]) -> dict[str, str]:
    return {"Authorization": f"Bearer {tokens['access_token']}"}


async def register_user(
    client: AsyncClient,
    *,
    account_type: str = "visitor",
    full_name: str = "Awa Test",
    phone: str | None = None,
    email: str | None = None,
    password: str = DEFAULT_PASSWORD,
) -> dict[str, Any]:
    """Inscription via l'API ; renvoie le TokenPair (access_token, refresh_token, user…)."""
    response = await client.post(
        "/auth/register",
        json={
            "account_type": account_type,
            "full_name": full_name,
            "phone": phone or new_phone(),
            "email": email,
            "password": password,
        },
    )
    assert response.status_code == 201, response.text
    return response.json()


async def refresh(client: AsyncClient, refresh_token: str) -> Response:
    return await client.post("/auth/refresh", json={"refresh_token": refresh_token})