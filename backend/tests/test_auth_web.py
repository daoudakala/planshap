"""
Session du dashboard Web : refresh token en cookie HttpOnly (en-tête X-PlanShap-Client: web,
origine autorisée), rotation par cookie, déconnexion qui efface le cookie, mobile inchangé.
"""

import pytest
from httpx import AsyncClient, Response

from app.core.config import settings
from helpers import DEFAULT_PASSWORD, bearer, error_code, refresh, register_user

ORIGIN = "https://app.planshap.test"
WEB = {"X-PlanShap-Client": "web", "Origin": ORIGIN}
COOKIE = settings.REFRESH_COOKIE_NAME


@pytest.fixture(autouse=True)
def _allowed_origin(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(settings, "CORS_ORIGINS", f"http://localhost:5200,{ORIGIN}")


def _set_cookie(response: Response) -> str:
    """En-tête Set-Cookie du refresh token (une seule occurrence attendue)."""
    headers = [h for h in response.headers.get_list("set-cookie") if h.startswith(f"{COOKIE}=")]
    assert len(headers) == 1, response.headers.get_list("set-cookie")
    return headers[0]


def _cookie_value(response: Response) -> str:
    return _set_cookie(response).split(";", 1)[0].split("=", 1)[1]


def _with_cookie(value: str) -> dict[str, str]:
    return {**WEB, "Cookie": f"{COOKIE}={value}"}


async def _web_login(client: AsyncClient) -> tuple[dict, Response]:
    user = await register_user(client)
    response = await client.post(
        "/auth/login",
        json={"identifier": user["user"]["phone"], "password": DEFAULT_PASSWORD},
        headers=WEB,
    )
    assert response.status_code == 200, response.text
    return user, response


async def test_web_login_sets_http_only_cookie(client: AsyncClient) -> None:
    _, response = await _web_login(client)
    body = response.json()
    assert body["refresh_token"] is None
    assert body["access_token"]

    header = _set_cookie(response).lower()
    assert "httponly" in header
    assert "secure" in header
    assert "samesite=lax" in header
    assert f"path={settings.API_V1_PREFIX}/auth".lower() in header
    assert f"max-age={settings.REFRESH_TOKEN_EXPIRE_DAYS * 24 * 3600}" in header

    # Le jeton d'accès fonctionne comme avant
    assert (await client.get("/me", headers=bearer(body))).status_code == 200


async def test_web_refresh_rotates_cookie(client: AsyncClient) -> None:
    _, login = await _web_login(client)
    first = _cookie_value(login)

    renewed = await client.post("/auth/refresh", headers=_with_cookie(first))
    assert renewed.status_code == 200, renewed.text
    assert renewed.json()["refresh_token"] is None
    second = _cookie_value(renewed)
    assert second != first

    # Ancien cookie rejoué : refusé, et toutes les sessions coupées (même règle que le mobile)
    replay = await client.post("/auth/refresh", headers=_with_cookie(first))
    assert replay.status_code == 401 and error_code(replay) == "invalid_refresh_token"
    after = await client.post("/auth/refresh", headers=_with_cookie(second))
    assert after.status_code == 401


async def test_web_refresh_without_cookie(client: AsyncClient) -> None:
    response = await client.post("/auth/refresh", headers=WEB)
    assert response.status_code == 401 and error_code(response) == "invalid_refresh_token"


async def test_web_requests_need_an_allowed_origin(client: AsyncClient) -> None:
    _, login = await _web_login(client)
    value = _cookie_value(login)

    foreign = await client.post(
        "/auth/refresh",
        headers={"X-PlanShap-Client": "web", "Origin": "https://evil.example", "Cookie": f"{COOKIE}={value}"},
    )
    assert foreign.status_code == 403 and error_code(foreign) == "invalid_origin"
    no_origin = await client.post("/auth/refresh", headers={"X-PlanShap-Client": "web", "Cookie": f"{COOKIE}={value}"})
    assert no_origin.status_code == 403

    # Sans l'en-tête Web, le cookie seul ne sert à rien (pas de requête « simple » exploitable)
    cookie_only = await client.post("/auth/refresh", headers={"Cookie": f"{COOKIE}={value}"})
    assert cookie_only.status_code == 400 and error_code(cookie_only) == "refresh_token_required"

    # Le jeton n'a pas été consommé par les tentatives refusées
    assert (await client.post("/auth/refresh", headers=_with_cookie(value))).status_code == 200


async def test_web_login_from_foreign_origin_issues_nothing(client: AsyncClient) -> None:
    user = await register_user(client)
    response = await client.post(
        "/auth/login",
        json={"identifier": user["user"]["phone"], "password": DEFAULT_PASSWORD},
        headers={"X-PlanShap-Client": "web", "Origin": "https://evil.example"},
    )
    assert response.status_code == 403
    assert not [h for h in response.headers.get_list("set-cookie") if h.startswith(f"{COOKIE}=")]


async def test_web_logout_clears_cookie_and_revokes(client: AsyncClient) -> None:
    _, login = await _web_login(client)
    value = _cookie_value(login)

    response = await client.post("/auth/logout", headers=_with_cookie(value))
    assert response.status_code == 204
    cleared = _set_cookie(response).lower()
    assert 'max-age=0' in cleared or "expires=thu, 01 jan 1970" in cleared

    assert (await client.post("/auth/refresh", headers=_with_cookie(value))).status_code == 401

    # Déconnexion sans cookie : rien à révoquer, cookie effacé quand même
    again = await client.post("/auth/logout", headers=WEB)
    assert again.status_code == 204


async def test_web_logout_all_clears_cookie(client: AsyncClient) -> None:
    _, login = await _web_login(client)
    value = _cookie_value(login)
    response = await client.post("/auth/logout-all", headers={**_with_cookie(value), **bearer(login.json())})
    assert response.status_code == 204
    assert _set_cookie(response)
    assert (await client.post("/auth/refresh", headers=_with_cookie(value))).status_code == 401


async def test_mobile_flow_is_unchanged(client: AsyncClient) -> None:
    tokens = await register_user(client)
    assert tokens["refresh_token"]
    renewed = await refresh(client, tokens["refresh_token"])
    assert renewed.status_code == 200
    assert renewed.json()["refresh_token"]
    assert not renewed.headers.get_list("set-cookie")

    missing = await client.post("/auth/refresh")
    assert missing.status_code == 400 and error_code(missing) == "refresh_token_required"
