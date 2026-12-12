"""
Administration — modération (/admin) : accès, audit, validation des événements et des lieux,
gestionnaires de lieux, annonces, avis signalés, vérification et suspension des organisateurs.
"""

import uuid
from datetime import timedelta

from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import EventStatus, OrganizerMemberRole, SpaceStatus, UserRole
from app.modules.audit.models import AuditLog
from tests import factories
from tests.helpers import bearer, error_code, register_user

REASON = "Informations insuffisantes pour publier"


async def _admin(client: AsyncClient, db: AsyncSession, role: UserRole = UserRole.ADMIN) -> tuple[dict, str]:
    tokens = await register_user(client, full_name="Admin Test")
    await factories.make_admin(db, tokens["user"]["id"], role=role)
    return bearer(tokens), tokens["user"]["id"]


async def _organizer_with_event(db: AsyncSession, owner_id: str, **event_kwargs):
    organizer = await factories.create_organizer(db, owner_id=owner_id)
    city = await factories.create_city(db)
    event = await factories.create_event(db, organizer=organizer, city=city, **event_kwargs)
    return organizer, event


# ----------------------------------------------------------------------
# Accès et audit
# ----------------------------------------------------------------------

async def test_admin_routes_require_admin_role(client: AsyncClient, db: AsyncSession) -> None:
    visitor = bearer(await register_user(client))
    organizer = bearer(await register_user(client, account_type="organizer"))
    manager = bearer(await register_user(client, account_type="establishment"))
    urls = [
        "/admin/events",
        "/admin/spaces",
        "/admin/announcements",
        "/admin/reviews/reports",
        "/admin/organizers",
    ]
    for headers in (visitor, organizer, manager):
        for url in urls:
            response = await client.get(url, headers=headers)
            assert response.status_code == 403, url
            assert error_code(response) == "insufficient_role", url

    admin, _ = await _admin(client, db)
    super_admin, _ = await _admin(client, db, role=UserRole.SUPER_ADMIN)
    for headers in (admin, super_admin):
        for url in urls:
            assert (await client.get(url, headers=headers)).status_code == 200, url

    assert (await client.get("/admin/events")).status_code == 401


async def test_admin_actions_are_audited(client: AsyncClient, db: AsyncSession) -> None:
    admin, admin_id = await _admin(client, db)
    owner = await register_user(client)
    category = await factories.create_event_category(db)
    _, event = await _organizer_with_event(
        db, owner["user"]["id"], status=EventStatus.PENDING_REVIEW, complete=True, category=category
    )

    response = await client.post(f"/admin/events/{event.id}/publish", headers=admin)
    assert response.status_code == 200, response.text

    logs = list(await db.scalars(select(AuditLog).where(AuditLog.action == "POST /admin/events/{event_id}/publish")))
    assert [(log.outcome, log.actor_id) for log in logs] == [("success", uuid.UUID(admin_id))]


# ----------------------------------------------------------------------
# Événements
# ----------------------------------------------------------------------

async def test_event_review_queue_and_publication(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    category = await factories.create_event_category(db)
    organizer, pending = await _organizer_with_event(
        db, owner["user"]["id"], status=EventStatus.PENDING_REVIEW, complete=True, category=category
    )
    city = await factories.create_city(db)
    incomplete = await factories.create_event(db, organizer=organizer, city=city, status=EventStatus.PENDING_REVIEW)
    await factories.create_event(db, organizer=organizer, city=city)  # publié : hors de la file

    queue = (await client.get("/admin/events", params={"status_filter": "pending_review"}, headers=admin)).json()
    assert {item["id"] for item in queue["items"]} == {str(pending.id), str(incomplete.id)}

    refused = await client.post(f"/admin/events/{incomplete.id}/publish", headers=admin)
    assert error_code(refused) == "event_incomplete"
    assert "affiche" in refused.json()["error"]["details"]["missing"]

    assert (await client.get(f"/events/{pending.slug}")).status_code == 404
    published = await client.post(f"/admin/events/{pending.id}/publish", headers=admin)
    assert published.status_code == 200, published.text
    assert published.json()["status"] == "published"
    assert (await client.get(f"/events/{pending.slug}")).status_code == 200


async def test_event_rejection_needs_a_reason_and_a_pending_event(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    organizer, pending = await _organizer_with_event(db, owner["user"]["id"], status=EventStatus.PENDING_REVIEW)
    city = await factories.create_city(db)
    published = await factories.create_event(db, organizer=organizer, city=city)

    no_reason = await client.post(f"/admin/events/{pending.id}/reject", json={"reason": ""}, headers=admin)
    assert no_reason.status_code == 422

    rejected = await client.post(f"/admin/events/{pending.id}/reject", json={"reason": REASON}, headers=admin)
    assert rejected.status_code == 200, rejected.text
    assert (rejected.json()["status"], rejected.json()["rejection_reason"]) == ("rejected", REASON)

    not_pending = await client.post(f"/admin/events/{published.id}/reject", json={"reason": REASON}, headers=admin)
    assert error_code(not_pending) == "invalid_status"


async def test_suspended_event_leaves_public_and_stops_sales(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    event, ticket_type = await factories.create_event_with_tickets(db, price=0)
    buyer = bearer(await register_user(client))
    order = {
        "event_id": str(event.id),
        "items": [{"ticket_type_id": str(ticket_type.id), "quantity": 1}],
    }

    suspended = await client.post(f"/admin/events/{event.id}/suspend", headers=admin)
    assert suspended.json()["status"] == "suspended"
    assert (await client.get(f"/events/{event.slug}")).status_code == 404
    blocked = await client.post("/orders", headers=buyer, json={**order, "idempotency_key": uuid.uuid4().hex})
    assert blocked.status_code == 404

    featured = await client.put(
        f"/admin/events/{event.id}/featured",
        json={"featured_until": (factories.now() + timedelta(days=3)).isoformat()},
        headers=admin,
    )
    assert error_code(featured) == "invalid_status"  # pas de mise à la une hors publication

    republished = await client.post(f"/admin/events/{event.id}/publish", headers=admin)
    assert republished.json()["status"] == "published"
    assert (await client.get(f"/events/{event.slug}")).status_code == 200
    bought = await client.post("/orders", headers=buyer, json={**order, "idempotency_key": uuid.uuid4().hex})
    assert bought.status_code == 201, bought.text

    featured = await client.put(
        f"/admin/events/{event.id}/featured",
        json={"featured_until": (factories.now() + timedelta(days=3)).isoformat()},
        headers=admin,
    )
    assert featured.status_code == 200, featured.text
    assert featured.json()["featured_until"] is not None


async def test_admin_cancellation_freezes_the_event(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    _, event = await _organizer_with_event(db, owner["user"]["id"])

    cancelled = await client.post(f"/admin/events/{event.id}/cancel", json={"reason": "Salle indisponible"}, headers=admin)
    assert cancelled.status_code == 200, cancelled.text
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["cancellation_reason"] == "Salle indisponible"

    again = await client.post(f"/admin/events/{event.id}/publish", headers=admin)
    assert error_code(again) == "invalid_status"
    closed = await client.post(f"/admin/events/{event.id}/close", headers=admin)
    assert error_code(closed) == "invalid_status"


# ----------------------------------------------------------------------
# Lieux
# ----------------------------------------------------------------------

async def test_space_publication_rules(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    draft = await factories.create_space(db, status=SpaceStatus.DRAFT)
    incomplete = await factories.create_space(db, status=SpaceStatus.PENDING_REVIEW)
    incomplete.cover_url = None
    await db.commit()

    refused = await client.post(f"/admin/spaces/{incomplete.id}/publish", headers=admin)
    assert error_code(refused) == "space_incomplete"

    published = await client.post(f"/admin/spaces/{draft.id}/publish", headers=admin)
    assert published.status_code == 200, published.text
    assert published.json()["status"] == "published"
    assert (await client.get(f"/spaces/{draft.slug}")).status_code == 200

    not_pending = await client.post(f"/admin/spaces/{draft.id}/reject", json={"reason": REASON}, headers=admin)
    assert error_code(not_pending) == "invalid_status"
    rejected = await client.post(f"/admin/spaces/{incomplete.id}/reject", json={"reason": REASON}, headers=admin)
    assert rejected.json()["status"] == "rejected"


async def test_space_suspension_and_archive(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    space = await factories.create_space(db)
    draft = await factories.create_space(db, status=SpaceStatus.DRAFT)

    assert error_code(await client.post(f"/admin/spaces/{draft.id}/suspend", headers=admin)) == "invalid_status"

    featured = await client.put(
        f"/admin/spaces/{space.id}/featured",
        json={"featured_until": (factories.now() + timedelta(days=7)).isoformat()},
        headers=admin,
    )
    assert featured.status_code == 200, featured.text

    suspended = await client.post(f"/admin/spaces/{space.id}/suspend", headers=admin)
    assert suspended.json()["status"] == "suspended"
    assert (await client.get(f"/spaces/{space.slug}")).status_code == 404

    archived = await client.post(f"/admin/spaces/{space.id}/archive", headers=admin)
    assert archived.json()["status"] == "archived"
    assert archived.json()["is_featured"] is False
    assert error_code(await client.post(f"/admin/spaces/{space.id}/publish", headers=admin)) == "invalid_status"


async def test_space_managers(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client, account_type="establishment", full_name="Awa Proprietaire")
    space = await factories.create_space(db, manager_id=owner["user"]["id"])
    establishment = await register_user(client, account_type="establishment", full_name="Bakary Editeur")
    visitor = await register_user(client)
    url = f"/admin/spaces/{space.id}/managers"

    refused = await client.post(url, json={"user_id": visitor["user"]["id"]}, headers=admin)
    assert error_code(refused) == "not_space_manager"
    assert (await client.post(url, json={"user_id": str(uuid.uuid4())}, headers=admin)).status_code == 404

    added = await client.post(url, json={"user_id": establishment["user"]["id"]}, headers=admin)
    assert added.status_code == 204, added.text
    mine = await client.get(f"/business/spaces/{space.id}", headers=bearer(establishment))
    assert mine.status_code == 200
    assert mine.json()["my_role"] == "editor"

    # Équipe : propriétaires d'abord, avec les coordonnées du compte
    team = await client.get(url, headers=admin)
    assert team.status_code == 200, team.text
    assert [(m["user_id"], m["role"]) for m in team.json()] == [
        (owner["user"]["id"], "owner"),
        (establishment["user"]["id"], "editor"),
    ]
    first = team.json()[0]
    assert (first["full_name"], first["phone"], first["user_status"]) == (
        "Awa Proprietaire",
        owner["user"]["phone"],
        "active",
    )
    assert (await client.get(f"/admin/spaces/{uuid.uuid4()}/managers", headers=admin)).status_code == 404

    promoted = await client.post(url, json={"user_id": establishment["user"]["id"], "role": "owner"}, headers=admin)
    assert promoted.status_code == 204
    assert (await client.get(f"/business/spaces/{space.id}", headers=bearer(establishment))).json()["my_role"] == "owner"

    removed = await client.delete(f"{url}/{establishment['user']['id']}", headers=admin)
    assert removed.status_code == 204
    assert (await client.get(f"/business/spaces/{space.id}", headers=bearer(establishment))).status_code == 403
    assert (await client.delete(f"{url}/{establishment['user']['id']}", headers=admin)).status_code == 404


async def test_space_keeps_at_least_one_owner(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    old_owner = await register_user(client, account_type="establishment")
    new_owner = await register_user(client, account_type="establishment")
    space = await factories.create_space(db, manager_id=old_owner["user"]["id"])
    url = f"/admin/spaces/{space.id}/managers"
    old_id, new_id = old_owner["user"]["id"], new_owner["user"]["id"]

    demoted = await client.post(url, json={"user_id": old_id, "role": "editor"}, headers=admin)
    assert error_code(demoted) == "last_owner"
    alone = await client.delete(f"{url}/{old_id}", headers=admin)
    assert error_code(alone) == "last_owner"
    # Refus avant écriture : l'équipe est inchangée
    assert [(m["user_id"], m["role"]) for m in (await client.get(url, headers=admin)).json()] == [(old_id, "owner")]

    # Changement de propriétaire : ajouter le nouveau, puis retirer l'ancien
    assert (await client.post(url, json={"user_id": new_id, "role": "owner"}, headers=admin)).status_code == 204
    assert (await client.delete(f"{url}/{old_id}", headers=admin)).status_code == 204
    assert [(m["user_id"], m["role"]) for m in (await client.get(url, headers=admin)).json()] == [(new_id, "owner")]


# ----------------------------------------------------------------------
# Annonces
# ----------------------------------------------------------------------

async def test_announcement_removal_and_restore(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client, account_type="establishment")
    space = await factories.create_space(db, manager_id=owner["user"]["id"])
    announcement = await factories.create_announcement(db, space)
    assert (await client.get(f"/announcements/{announcement.slug}")).status_code == 200

    not_removed = await client.post(f"/admin/announcements/{announcement.id}/restore", headers=admin)
    assert error_code(not_removed) == "invalid_status"

    removed = await client.post(
        f"/admin/announcements/{announcement.id}/remove", json={"reason": "Contenu trompeur"}, headers=admin
    )
    assert removed.status_code == 200, removed.text
    assert (removed.json()["status"], removed.json()["removed_reason"]) == ("removed", "Contenu trompeur")
    assert (await client.get(f"/announcements/{announcement.slug}")).status_code == 404

    locked = await client.patch(
        f"/business/announcements/{announcement.id}", json={"title": "Nouveau titre"}, headers=bearer(owner)
    )
    assert error_code(locked) == "announcement_removed"

    featured = await client.put(
        f"/admin/announcements/{announcement.id}/featured",
        json={"featured_until": (factories.now() + timedelta(days=1)).isoformat()},
        headers=admin,
    )
    assert error_code(featured) == "invalid_status"

    restored = await client.post(f"/admin/announcements/{announcement.id}/restore", headers=admin)
    assert restored.json()["status"] == "published"
    assert restored.json()["removed_reason"] is None
    assert (await client.get(f"/announcements/{announcement.slug}")).status_code == 200


# ----------------------------------------------------------------------
# Avis signalés
# ----------------------------------------------------------------------

async def test_report_resolved_by_hiding_closes_all_reports(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    space = await factories.create_space(db)
    good = await register_user(client)
    bad = await register_user(client)
    await factories.create_review(db, space, good["user"]["id"], rating=5)
    review = await factories.create_review(db, space, bad["user"]["id"], rating=1, comment="Arnaque")
    for _ in range(2):
        reporter = await register_user(client)
        await factories.report_review(db, review, reporter["user"]["id"])
    await db.refresh(space)
    assert space.rating_count == 2

    queue = (await client.get("/admin/reviews/reports", headers=admin)).json()
    assert queue["total"] == 2
    assert all(item["review"]["id"] == str(review.id) for item in queue["items"])

    first_report = queue["items"][0]["id"]
    resolved = await client.post(
        f"/admin/reviews/reports/{first_report}/resolve",
        json={"decision": "hide_review", "note": "Propos injurieux"},
        headers=admin,
    )
    assert resolved.status_code == 200, resolved.text
    assert (resolved.json()["status"], resolved.json()["open_report_count"]) == ("hidden", 0)
    assert (await client.get("/admin/reviews/reports", headers=admin)).json()["total"] == 0

    await db.refresh(space)
    assert (space.rating_count, float(space.rating_avg)) == (1, 5.0)  # avis masqué exclu de la note

    closed = await client.post(
        f"/admin/reviews/reports/{queue['items'][1]['id']}/resolve", json={"decision": "dismiss"}, headers=admin
    )
    assert error_code(closed) == "report_closed"


async def test_dismissed_report_lifts_automatic_hiding(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    space = await factories.create_space(db)
    author = await register_user(client)
    review = await factories.create_review(db, space, author["user"]["id"])
    for _ in range(3):
        reporter = await register_user(client)
        await factories.report_review(db, review, reporter["user"]["id"])
    await db.refresh(review)
    assert review.status.value == "hidden"  # masquage automatique au 3e signalement

    report_id = (await client.get("/admin/reviews/reports", headers=admin)).json()["items"][0]["id"]
    dismissed = await client.post(f"/admin/reviews/reports/{report_id}/resolve", json={"decision": "dismiss"}, headers=admin)
    assert dismissed.status_code == 200, dismissed.text
    assert (dismissed.json()["status"], dismissed.json()["open_report_count"]) == ("published", 2)


async def test_hide_and_restore_a_review(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    space = await factories.create_space(db)
    author = await register_user(client)
    review = await factories.create_review(db, space, author["user"]["id"])

    not_hidden = await client.post(f"/admin/reviews/{review.id}/restore", headers=admin)
    assert error_code(not_hidden) == "not_hidden"

    hidden = await client.post(f"/admin/reviews/{review.id}/hide", json={"reason": "Hors sujet"}, headers=admin)
    assert (hidden.json()["status"], hidden.json()["hidden_reason"]) == ("hidden", "Hors sujet")
    listed = await client.get("/admin/reviews", params={"status_filter": "hidden", "space_id": str(space.id)}, headers=admin)
    assert [item["id"] for item in listed.json()["items"]] == [str(review.id)]

    restored = await client.post(f"/admin/reviews/{review.id}/restore", headers=admin)
    assert (restored.json()["status"], restored.json()["hidden_reason"]) == ("published", None)
    await db.refresh(space)
    assert space.rating_count == 1


# ----------------------------------------------------------------------
# Organisateurs
# ----------------------------------------------------------------------

async def test_organizer_list_filters(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    target = await factories.create_organizer(db, owner_id=owner["user"]["id"], name="Zouglou Prod Événements")
    target.verification_level = 3
    await db.commit()

    by_name = (await client.get("/admin/organizers", params={"q": "zouglou prod evenements"}, headers=admin)).json()
    assert [item["id"] for item in by_name["items"]] == [str(target.id)]

    by_level = (await client.get("/admin/organizers", params={"level": 3}, headers=admin)).json()
    assert str(target.id) in {item["id"] for item in by_level["items"]}
    assert all(item["verification_level"] == 3 for item in by_level["items"])

    suspended = (await client.get("/admin/organizers", params={"status_filter": "suspended"}, headers=admin)).json()
    assert str(target.id) not in {item["id"] for item in suspended["items"]}


async def test_verification_level_controls_paid_sales(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    organizer.verification_level = 2
    await db.commit()
    url = f"/admin/organizers/{organizer.id}/verification"

    up = await client.put(url, json={"level": 4, "note": "RCCM et pièce d'identité vérifiés"}, headers=admin)
    assert up.status_code == 200, up.text
    assert (up.json()["verification_level"], up.json()["can_sell_tickets"]) == (4, True)
    assert up.json()["verified_at"] is not None
    assert up.json()["is_verified"] is True

    down = await client.put(url, json={"level": 2, "note": "Documents expirés"}, headers=admin)
    assert (down.json()["verification_level"], down.json()["can_sell_tickets"]) == (2, False)
    assert down.json()["verified_at"] is None

    invalid = await client.put(url, json={"level": 5}, headers=admin)
    assert invalid.status_code == 422


async def test_suspended_organizer_events_leave_public(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    organizer, event = await _organizer_with_event(db, owner["user"]["id"])
    url = f"/admin/organizers/{organizer.id}"

    short = await client.post(f"{url}/suspend", json={"reason": "abc"}, headers=admin)
    assert short.status_code == 422

    suspended = await client.post(f"{url}/suspend", json={"reason": "Plaintes répétées d'acheteurs"}, headers=admin)
    assert suspended.status_code == 200, suspended.text
    assert (suspended.json()["status"], suspended.json()["can_sell_tickets"]) == ("suspended", False)
    assert (await client.get(f"/events/{event.slug}")).status_code == 404

    # L'équipe ne peut plus créer d'événement
    created = await client.post(
        "/business/events",
        json={
            "organizer_id": str(organizer.id),
            "title": "Nouvelle soirée",
            "starts_at": (factories.now() + timedelta(days=10)).isoformat(),
            "ends_at": (factories.now() + timedelta(days=10, hours=4)).isoformat(),
            "venue_name": "Salle",
            "city_id": str(event.city_id),
        },
        headers=bearer(owner),
    )
    assert error_code(created) == "organizer_suspended"

    reactivated = await client.post(f"{url}/reactivate", headers=admin)
    assert (reactivated.json()["status"], reactivated.json()["suspension_reason"]) == ("active", None)
    assert (await client.get(f"/events/{event.slug}")).status_code == 200


async def test_admin_reads_any_organizer_and_unknown_is_404(client: AsyncClient, db: AsyncSession) -> None:
    admin, _ = await _admin(client, db)
    owner = await register_user(client)
    organizer = await factories.create_organizer(db, owner_id=owner["user"]["id"])
    await factories.add_organizer_member(
        db, organizer, (await register_user(client))["user"]["id"], role=OrganizerMemberRole.MANAGER
    )

    detail = await client.get(f"/admin/organizers/{organizer.id}", headers=admin)
    assert detail.status_code == 200
    assert detail.json()["my_role"] is None  # l'admin n'est pas membre
    assert (await client.get(f"/admin/organizers/{uuid.uuid4()}", headers=admin)).status_code == 404