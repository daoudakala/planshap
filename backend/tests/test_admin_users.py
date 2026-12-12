"""
Administration des comptes (/admin/users) : recherche et filtres, suspension (effet immédiat :
jeton, renouvellement, connexion), réactivation, garde-fous, rôles (effet immédiat,
rôles d'administration réservés au super-administrateur).
"""

import uuid

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import UserRole
from tests import factories
from tests.helpers import DEFAULT_PASSWORD, bearer, error_code, refresh, register_user


async def _staff(client: AsyncClient, db: AsyncSession, role: UserRole = UserRole.ADMIN) -> tuple[dict, str]:
    tokens = await register_user(client, full_name=f"Équipe {role.value}")
    await factories.make_admin(db, tokens["user"]["id"], role=role)
    return bearer(tokens), tokens["user"]["id"]


async def _login(client: AsyncClient, phone: str):  # noqa: ANN202
    return await client.post("/auth/login", json={"identifier": phone, "password": DEFAULT_PASSWORD})


def _status(user_id: str) -> str:
    return f"/admin/users/{user_id}/status"


def _roles(user_id: str) -> str:
    return f"/admin/users/{user_id}/roles"


# ----------------------------------------------------------------------
# Liste et fiche
# ----------------------------------------------------------------------

async def test_user_search_and_filters(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _staff(client, db)
    sfx = uuid.uuid4().hex[:6]
    awa = await register_user(client, full_name=f"Awa Koné {sfx}", email=f"awa.{sfx}@example.com")
    manager = await register_user(client, full_name=f"Moussa Traoré {sfx}", account_type="establishment")
    awa_id, manager_id = awa["user"]["id"], manager["user"]["id"]

    def ids(response) -> list[str]:  # noqa: ANN001
        assert response.status_code == 200, response.text
        return [item["id"] for item in response.json()["items"]]

    assert ids(await client.get("/admin/users", params={"q": f"koné {sfx}"}, headers=admin)) == [awa_id]
    assert ids(await client.get("/admin/users", params={"q": f"AWA.{sfx}@EXAMPLE.COM"}, headers=admin)) == [awa_id]
    assert ids(await client.get("/admin/users", params={"q": awa["user"]["phone"]}, headers=admin)) == [awa_id]
    both = ids(await client.get("/admin/users", params={"q": sfx}, headers=admin))
    assert set(both) == {awa_id, manager_id}
    assert ids(await client.get("/admin/users", params={"q": sfx, "role": "space_manager"}, headers=admin)) == [manager_id]

    await client.put(_status(awa_id), json={"status": "suspended", "reason": "Fraude"}, headers=admin)
    suspended = ids(await client.get("/admin/users", params={"q": sfx, "status_filter": "suspended"}, headers=admin))
    assert suspended == [awa_id]

    detail = await client.get(f"/admin/users/{manager_id}", headers=admin)
    assert detail.status_code == 200
    body = detail.json()
    assert set(body["roles"]) == {"user", "space_manager"}
    assert body["has_password"] is True
    assert body["google_linked"] is False
    assert (await client.get(f"/admin/users/{uuid.uuid4()}", headers=admin)).status_code == 404


# ----------------------------------------------------------------------
# Suspension
# ----------------------------------------------------------------------

async def test_suspension_takes_effect_immediately(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _staff(client, db)
    target = await register_user(client)
    target_id, phone = target["user"]["id"], target["user"]["phone"]
    assert (await client.get("/me", headers=bearer(target))).status_code == 200

    suspended = await client.put(_status(target_id), json={"status": "suspended", "reason": "Revente de billets"}, headers=admin)
    assert suspended.status_code == 200, suspended.text
    assert suspended.json()["status"] == "suspended"

    # Jeton encore valide : refusé tout de suite (statut relu à chaque requête)
    me = await client.get("/me", headers=bearer(target))
    assert (me.status_code, error_code(me)) == (403, "account_suspended")
    # Sessions coupées, connexion refusée
    assert error_code(await refresh(client, target["refresh_token"])) == "invalid_refresh_token"
    login = await _login(client, phone)
    assert (login.status_code, error_code(login)) == (403, "account_suspended")

    reactivated = await client.put(_status(target_id), json={"status": "active"}, headers=admin)
    assert reactivated.json()["status"] == "active"
    login = await _login(client, phone)
    assert login.status_code == 200, login.text
    assert (await client.get("/me", headers=bearer(login.json()))).status_code == 200


async def test_status_guards(client: AsyncClient, db: AsyncSession) -> None:
    admin, admin_id = await _staff(client, db)
    other_admin, other_admin_id = await _staff(client, db)
    super_admin, _ = await _staff(client, db, UserRole.SUPER_ADMIN)
    visitor = await register_user(client)

    myself = await client.put(_status(admin_id), json={"status": "suspended"}, headers=admin)
    assert error_code(myself) == "self_action"
    deleted = await client.put(_status(visitor["user"]["id"]), json={"status": "deactivated"}, headers=admin)
    assert error_code(deleted) == "use_suspension"

    peer = await client.put(_status(other_admin_id), json={"status": "suspended"}, headers=admin)
    assert (peer.status_code, error_code(peer)) == (403, "super_admin_required")
    by_super = await client.put(_status(other_admin_id), json={"status": "suspended"}, headers=super_admin)
    assert by_super.status_code == 200, by_super.text
    assert (await client.get("/admin/users", headers=other_admin)).status_code == 403

    unknown = await client.put(_status(str(uuid.uuid4())), json={"status": "suspended"}, headers=admin)
    assert unknown.status_code == 404


# ----------------------------------------------------------------------
# Rôles
# ----------------------------------------------------------------------

async def test_admin_grants_business_roles(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _staff(client, db)
    visitor = await register_user(client)
    user_id = visitor["user"]["id"]
    assert (await client.get("/business/spaces", headers=bearer(visitor))).status_code == 403

    granted = await client.put(_roles(user_id), json={"roles": ["space_manager"]}, headers=admin)
    assert granted.status_code == 200, granted.text
    assert set(granted.json()["roles"]) == {"user", "space_manager"}  # « user » toujours conservé
    assert (await client.get("/business/spaces", headers=bearer(visitor))).status_code == 200  # effet immédiat

    removed = await client.put(_roles(user_id), json={"roles": ["user"]}, headers=admin)
    assert removed.json()["roles"] == ["user"]
    assert (await client.get("/business/spaces", headers=bearer(visitor))).status_code == 403

    assert (await client.put(_roles(user_id), json={"roles": []}, headers=admin)).status_code == 422


async def test_admin_roles_require_a_super_admin(client: AsyncClient, db: AsyncSession) -> None:
    admin, admin_id = await _staff(client, db)
    super_admin, super_id = await _staff(client, db, UserRole.SUPER_ADMIN)
    candidate = await register_user(client)
    candidate_id = candidate["user"]["id"]

    refused = await client.put(_roles(candidate_id), json={"roles": ["admin"]}, headers=admin)
    assert (refused.status_code, error_code(refused)) == (403, "super_admin_required")
    self_promotion = await client.put(_roles(admin_id), json={"roles": ["admin", "super_admin"]}, headers=admin)
    assert error_code(self_promotion) == "super_admin_required"

    promoted = await client.put(_roles(candidate_id), json={"roles": ["admin"]}, headers=super_admin)
    assert promoted.status_code == 200, promoted.text
    assert (await client.get("/admin/users", headers=bearer(candidate))).status_code == 200

    # Un admin ne retire pas le rôle d'un autre admin
    demote = await client.put(_roles(candidate_id), json={"roles": ["user"]}, headers=admin)
    assert error_code(demote) == "super_admin_required"

    # Le super-administrateur ne peut pas se retirer son propre rôle (il en reste toujours un)
    own = await client.put(_roles(super_id), json={"roles": ["admin"]}, headers=super_admin)
    assert error_code(own) == "self_action"

    demoted = await client.put(_roles(candidate_id), json={"roles": ["user"]}, headers=super_admin)
    assert demoted.json()["roles"] == ["user"]
    assert (await client.get("/admin/users", headers=bearer(candidate))).status_code == 403