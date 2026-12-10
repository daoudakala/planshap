"""
Espace Business · Organisateurs : /business/organizers/...

Création (rôle organizer ajouté), liste, fiche, modification (infos légales réservées au
propriétaire, retour au niveau 2 d'un organisateur vérifié), équipe (ajout, rôles, retrait,
dernier propriétaire), journal d'audit.
Non-régression : un membre ajouté reçoit le rôle global « organizer » (dashboard, mode scan).
"""

import itertools
import uuid

from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import OrganizerMemberRole
from app.modules.audit.models import AuditLog
from app.modules.users.models import User
from tests import factories
from tests.helpers import bearer, error_code, register_user

_emails = itertools.count(1)


async def _account(client: AsyncClient, *, email: bool = False) -> tuple[dict[str, str], dict]:
    """Compte visiteur : (en-têtes, utilisateur renvoyé par l'inscription)."""
    tokens = await register_user(client, email=f"membre{next(_emails)}-{uuid.uuid4().hex[:6]}@example.com" if email else None)
    return bearer(tokens), tokens["user"]


async def _team(client: AsyncClient, db: AsyncSession, *, level: int = 4):
    """Organisateur avec propriétaire, gestionnaire et contrôleur."""
    owner, owner_user = await _account(client)
    manager, manager_user = await _account(client)
    controller, controller_user = await _account(client)
    organizer = await factories.create_organizer(db, verification_level=level, owner_id=owner_user["id"])
    await factories.add_organizer_member(db, organizer, manager_user["id"], role=OrganizerMemberRole.MANAGER)
    await factories.add_organizer_member(db, organizer, controller_user["id"], role=OrganizerMemberRole.CONTROLLER)
    return organizer, {
        "owner": (owner, owner_user),
        "manager": (manager, manager_user),
        "controller": (controller, controller_user),
    }


async def _roles(db: AsyncSession, user_id: str) -> list[str]:
    user = await db.get(User, uuid.UUID(user_id))
    await db.refresh(user)
    return list(user.role_values)


# ----------------------------------------------------------------------
# Création, liste, fiche
# ----------------------------------------------------------------------

async def test_create_organizer_makes_owner_and_adds_role(client: AsyncClient, db: AsyncSession) -> None:
    headers, user = await _account(client)

    response = await client.post("/business/organizers", json={"name": "Abidjan Live"}, headers=headers)
    assert response.status_code == 201, response.text
    body = response.json()
    assert body["my_role"] == "owner"
    assert body["verification_level"] == 1
    assert body["can_sell_tickets"] is False
    assert body["status"] == "active"
    assert "organizer" in await _roles(db, user["id"])

    mine = (await client.get("/business/organizers", headers=headers)).json()
    assert [o["id"] for o in mine] == [body["id"]]


async def test_list_shows_only_my_organizers_with_my_role(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    await factories.create_organizer(db)  # organisateur d'un autre compte
    controller, _ = team["controller"]

    mine = (await client.get("/business/organizers", headers=controller)).json()
    assert [(o["id"], o["my_role"]) for o in mine] == [(str(organizer.id), "controller")]


async def test_any_member_reads_strangers_are_refused(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    stranger, _ = await _account(client)

    for key in ("owner", "manager", "controller"):
        headers, _ = team[key]
        response = await client.get(f"/business/organizers/{organizer.id}", headers=headers)
        assert response.status_code == 200, (key, response.text)
        assert response.json()["my_role"] == key

    refused = await client.get(f"/business/organizers/{organizer.id}", headers=stranger)
    assert refused.status_code == 403
    assert error_code(refused) == "not_organizer_member"

    unknown = await client.get(f"/business/organizers/{uuid.uuid4()}", headers=stranger)
    assert unknown.status_code == 404


# ----------------------------------------------------------------------
# Modification
# ----------------------------------------------------------------------

async def test_manager_edits_profile_but_not_legal_information(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    manager, _ = team["manager"]
    url = f"/business/organizers/{organizer.id}"

    profile = await client.patch(url, json={"description": "Concerts et festivals."}, headers=manager)
    assert profile.status_code == 200, profile.text
    assert profile.json()["description"] == "Concerts et festivals."

    legal = await client.patch(url, json={"rccm": "CI-ABJ-2026-B-12345"}, headers=manager)
    assert legal.status_code == 403
    assert error_code(legal) == "owner_required"


async def test_controller_cannot_edit(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    controller, _ = team["controller"]

    response = await client.patch(
        f"/business/organizers/{organizer.id}", json={"description": "Piraté"}, headers=controller
    )
    assert response.status_code == 403
    assert error_code(response) == "insufficient_organizer_role"


async def test_legal_change_sends_verified_organizer_back_to_level_2(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db, level=4)
    owner, _ = team["owner"]

    response = await client.patch(
        f"/business/organizers/{organizer.id}", json={"legal_name": "Abidjan Live SARL"}, headers=owner
    )
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["legal_name"] == "Abidjan Live SARL"
    assert body["verification_level"] == 2
    assert body["verified_at"] is None
    assert body["verification_note"]
    # Plus de vente payante tant que la nouvelle identité n'est pas revérifiée
    assert body["can_sell_tickets"] is False


async def test_unchanged_legal_value_keeps_verification(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db, level=4)
    owner, _ = team["owner"]
    organizer.legal_name = "Abidjan Live SARL"
    await db.commit()

    response = await client.patch(
        f"/business/organizers/{organizer.id}",
        json={"legal_name": "Abidjan Live SARL", "description": "Mise à jour"},
        headers=owner,
    )
    assert response.status_code == 200, response.text
    assert response.json()["verification_level"] == 4
    assert response.json()["can_sell_tickets"] is True


# ----------------------------------------------------------------------
# Équipe
# ----------------------------------------------------------------------

async def test_owner_adds_members_by_phone_or_email(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    owner, _ = team["owner"]
    _, by_phone = await _account(client)
    _, by_email = await _account(client, email=True)
    url = f"/business/organizers/{organizer.id}/members"

    added = await client.post(url, json={"identifier": by_phone["phone"]}, headers=owner)
    assert added.status_code == 201, added.text
    roles = {m["user_id"]: m["role"] for m in added.json()}
    assert roles[by_phone["id"]] == "controller"  # rôle par défaut

    added = await client.post(url, json={"identifier": by_email["email"].upper(), "role": "manager"}, headers=owner)
    assert added.status_code == 201, added.text
    assert {m["user_id"]: m["role"] for m in added.json()}[by_email["id"]] == "manager"
    assert len(added.json()) == 5


async def test_added_member_receives_organizer_role(client: AsyncClient, db: AsyncSession) -> None:
    """Non-régression : un membre visiteur n'avait pas le rôle organizer (ni dashboard, ni mode scan)."""
    organizer, team = await _team(client, db)
    owner, _ = team["owner"]
    _, newcomer = await _account(client)
    assert "organizer" not in await _roles(db, newcomer["id"])

    response = await client.post(
        f"/business/organizers/{organizer.id}/members", json={"identifier": newcomer["phone"]}, headers=owner
    )
    assert response.status_code == 201, response.text
    assert "organizer" in await _roles(db, newcomer["id"])


async def test_add_member_refusals(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    owner, _ = team["owner"]
    manager, _ = team["manager"]
    _, controller_user = team["controller"]
    _, newcomer = await _account(client)
    url = f"/business/organizers/{organizer.id}/members"

    unknown = await client.post(url, json={"identifier": "+2250799999999"}, headers=owner)
    assert unknown.status_code == 404
    assert error_code(unknown) == "user_not_found"

    duplicate = await client.post(url, json={"identifier": controller_user["phone"]}, headers=owner)
    assert duplicate.status_code == 409
    assert error_code(duplicate) == "already_member"

    promoted = await client.post(url, json={"identifier": newcomer["phone"], "role": "manager"}, headers=manager)
    assert promoted.status_code == 403
    assert error_code(promoted) == "owner_required"

    as_controller = await client.post(url, json={"identifier": newcomer["phone"]}, headers=manager)
    assert as_controller.status_code == 201, as_controller.text


async def test_role_changes_and_last_owner(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    owner, owner_user = team["owner"]
    manager, _ = team["manager"]
    _, controller_user = team["controller"]
    base = f"/business/organizers/{organizer.id}/members"

    promoted = await client.patch(f"{base}/{controller_user['id']}", json={"role": "manager"}, headers=owner)
    assert promoted.status_code == 200, promoted.text
    assert {m["user_id"]: m["role"] for m in promoted.json()}[controller_user["id"]] == "manager"

    by_manager = await client.patch(f"{base}/{controller_user['id']}", json={"role": "owner"}, headers=manager)
    assert by_manager.status_code == 403
    assert error_code(by_manager) == "insufficient_organizer_role"

    demote_last = await client.patch(f"{base}/{owner_user['id']}", json={"role": "manager"}, headers=owner)
    assert error_code(demote_last) == "last_owner"

    # Avec un second propriétaire, le premier peut descendre
    await client.patch(f"{base}/{controller_user['id']}", json={"role": "owner"}, headers=owner)
    demoted = await client.patch(f"{base}/{owner_user['id']}", json={"role": "manager"}, headers=owner)
    assert demoted.status_code == 200, demoted.text


async def test_remove_member_and_leave_team(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    owner, owner_user = team["owner"]
    manager, manager_user = team["manager"]
    controller, controller_user = team["controller"]
    base = f"/business/organizers/{organizer.id}/members"

    by_manager = await client.delete(f"{base}/{controller_user['id']}", headers=manager)
    assert by_manager.status_code == 403
    assert error_code(by_manager) == "owner_required"

    left = await client.delete(f"{base}/{controller_user['id']}", headers=controller)
    assert left.status_code == 200, left.text
    assert left.json() == []

    removed = await client.delete(f"{base}/{manager_user['id']}", headers=owner)
    assert removed.status_code == 200, removed.text
    assert [m["user_id"] for m in removed.json()] == [owner_user["id"]]

    last = await client.delete(f"{base}/{owner_user['id']}", headers=owner)
    assert error_code(last) == "last_owner"

    gone = await client.get(f"/business/organizers/{organizer.id}", headers=controller)
    assert gone.status_code == 403


# ----------------------------------------------------------------------
# Journal d'audit (routes organisateurs auditées)
# ----------------------------------------------------------------------

async def test_writes_are_audited_with_outcome(client: AsyncClient, db: AsyncSession) -> None:
    organizer, team = await _team(client, db)
    owner, owner_user = team["owner"]
    manager, _ = team["manager"]
    url = f"/business/organizers/{organizer.id}"

    await client.patch(url, json={"description": "Nouvelle description"}, headers=owner)
    await client.patch(url, json={"tax_number": "CI-123"}, headers=manager)  # refusé
    await client.get(url, headers=owner)  # lecture : non journalisée

    logs = list(
        await db.scalars(
            select(AuditLog).where(AuditLog.target_id == organizer.id).order_by(AuditLog.created_at)
        )
    )
    assert [(log.resource, log.outcome, log.error_code) for log in logs] == [
        ("organizers", "success", None),
        ("organizers", "failure", "owner_required"),
    ]
    assert logs[0].actor_id == uuid.UUID(owner_user["id"])
    assert logs[0].action == "PATCH /business/organizers/{organizer_id}"
    assert logs[0].payload == {"description": "Nouvelle description"}