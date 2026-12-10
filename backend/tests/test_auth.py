"""Authentification : inscription, connexion, /me, rotation des refresh tokens, déconnexion."""

from httpx import AsyncClient

from helpers import DEFAULT_PASSWORD, bearer, error_code, new_phone, refresh, register_user


async def test_health(client: AsyncClient) -> None:
    response = await client.get("http://test/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "database": "ok", "env": "test"}


async def test_register_then_me(client: AsyncClient) -> None:
    tokens = await register_user(client, full_name="Koffi Test")
    assert tokens["refresh_token"]
    assert tokens["user"]["full_name"] == "Koffi Test"

    me = await client.get("/me", headers=bearer(tokens))
    assert me.status_code == 200, me.text
    body = me.json()
    assert body["phone"] == tokens["user"]["phone"]
    assert body["has_password"] is True
    assert body["google_linked"] is False


async def test_register_duplicate_phone_refused(client: AsyncClient) -> None:
    phone = new_phone()
    await register_user(client, phone=phone)
    response = await client.post(
        "/auth/register",
        json={"account_type": "visitor", "full_name": "Autre", "phone": phone, "password": DEFAULT_PASSWORD},
    )
    assert response.status_code == 409, response.text


async def test_login_with_phone_and_wrong_password(client: AsyncClient) -> None:
    phone = new_phone()
    await register_user(client, phone=phone)

    ok = await client.post("/auth/login", json={"identifier": phone, "password": DEFAULT_PASSWORD})
    assert ok.status_code == 200, ok.text

    ko = await client.post("/auth/login", json={"identifier": phone, "password": "Mauvais123"})
    assert ko.status_code == 401, ko.text


async def test_refresh_rotation_twice(client: AsyncClient) -> None:
    """Régression du 2026-12-10 : la rotation insérait le nouveau jeton après l'UPDATE (FK)."""
    tokens = await register_user(client)

    first = await refresh(client, tokens["refresh_token"])
    assert first.status_code == 200, first.text
    r2 = first.json()["refresh_token"]
    assert r2 != tokens["refresh_token"]

    second = await refresh(client, r2)
    assert second.status_code == 200, second.text
    assert second.json()["refresh_token"] != r2


async def test_reused_refresh_token_revokes_all_sessions(client: AsyncClient) -> None:
    """Un jeton déjà remplacé qui revient = vol probable → toutes les sessions coupées."""
    tokens = await register_user(client)
    r1 = tokens["refresh_token"]

    r2 = (await refresh(client, r1)).json()["refresh_token"]

    replay = await refresh(client, r1)
    assert replay.status_code == 401
    assert error_code(replay) == "invalid_refresh_token"

    # Le jeton légitime le plus récent est lui aussi révoqué
    after = await refresh(client, r2)
    assert after.status_code == 401


async def test_logout_revokes_refresh_token(client: AsyncClient) -> None:
    tokens = await register_user(client)
    response = await client.post("/auth/logout", json={"refresh_token": tokens["refresh_token"]})
    assert response.status_code == 204

    assert (await refresh(client, tokens["refresh_token"])).status_code == 401


async def test_logout_all(client: AsyncClient) -> None:
    phone = new_phone()
    session_a = await register_user(client, phone=phone)
    session_b = (
        await client.post("/auth/login", json={"identifier": phone, "password": DEFAULT_PASSWORD})
    ).json()

    response = await client.post("/auth/logout-all", headers=bearer(session_a))
    assert response.status_code == 204

    assert (await refresh(client, session_a["refresh_token"])).status_code == 401
    assert (await refresh(client, session_b["refresh_token"])).status_code == 401


async def test_change_password(client: AsyncClient) -> None:
    phone = new_phone()
    tokens = await register_user(client, phone=phone)

    wrong = await client.post(
        "/auth/change-password",
        headers=bearer(tokens),
        json={"current_password": "PasLeBon1", "new_password": "Nouveau2026"},
    )
    assert wrong.status_code != 204, wrong.text
    assert error_code(wrong) == "wrong_password"

    ok = await client.post(
        "/auth/change-password",
        headers=bearer(tokens),
        json={"current_password": DEFAULT_PASSWORD, "new_password": "Nouveau2026"},
    )
    assert ok.status_code == 204, ok.text

    login = await client.post("/auth/login", json={"identifier": phone, "password": "Nouveau2026"})
    assert login.status_code == 200, login.text