"""
Contrôle des billets (cahier des charges §21).

Garanties :
- Un billet n'est accepté qu'UNE fois : ligne verrouillée (FOR UPDATE) puis
  passage atomique valid → used (UPDATE … WHERE status = 'valid').
- Chaque tentative est journalisée (ticket_scans), accordée ou refusée.
- Hors-ligne : manifeste téléchargé avant l'événement ; à la synchronisation,
  les scans sont rejoués dans l'ordre chronologique et les doublons signalés
  (is_conflict = accordé sur place alors que le billet était déjà utilisé).

Fenêtre de contrôle : de SCAN_OPENS_BEFORE avant le début à SCAN_CLOSES_AFTER après la fin.
"""

import hashlib
import uuid
from datetime import datetime, timedelta

from sqlalchemy import case, func, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import (
    EventStatus,
    OrganizerMemberRole,
    ScanResult,
    TicketStatus,
)
from app.core.exceptions import ConflictError
from app.core.filters import local_tz
from app.core.permissions import ORGANIZER_ALL_MEMBERS, ensure_organizer_access
from app.core.utils import utcnow
from app.modules.events import service as events_service
from app.modules.events.models import Event
from app.modules.organizers.models import Organizer, OrganizerMember
from app.modules.scanning.models import TicketScan
from app.modules.scanning.schemas import (
    ManifestOut,
    ManifestTicketOut,
    RecentScanOut,
    ScannableEventOut,
    ScannedTicketOut,
    ScanOut,
    ScanStatsOut,
    ScanVerifyIn,
    SyncIn,
    SyncItemOut,
    SyncOut,
    TicketTypeEntryStats,
)
from app.modules.ticketing import qr
from app.modules.ticketing.models import Order, OrderItem, Ticket, TicketType
from app.modules.users.models import User

SCAN_OPENS_BEFORE = timedelta(hours=6)
SCAN_CLOSES_AFTER = timedelta(hours=2)
RECENT_SCANS = 20


# ======================================================================
# Outils
# ======================================================================

def _window(event: Event) -> tuple[datetime, datetime]:
    return event.starts_at - SCAN_OPENS_BEFORE, event.ends_at + SCAN_CLOSES_AFTER


def _token_hash(token: str) -> str:
    return hashlib.sha256(token.strip().encode()).hexdigest()


def _hm(moment: datetime) -> str:
    local = moment.astimezone(local_tz())
    return f"{local.hour}h{local.minute:02d}"


async def _get_controllable_event(
    db: AsyncSession, user: User, event_id: uuid.UUID
) -> tuple[Event, OrganizerMemberRole | None]:
    event = await events_service.get_event(db, event_id)
    role = await ensure_organizer_access(db, user, event.organizer_id, allowed=ORGANIZER_ALL_MEMBERS)
    return event, role


async def _decide(
    db: AsyncSession, event: Event, token: str, moment: datetime
) -> tuple[ScanResult, Ticket | None]:
    """Décision (sans écriture). Le billet trouvé est verrouillé jusqu'au commit."""
    try:
        payload = qr.verify(token)
    except qr.InvalidQRError:
        return ScanResult.INVALID, None

    ticket = await db.scalar(select(Ticket).where(Ticket.id == payload.ticket_id).with_for_update())
    if ticket is None:
        return ScanResult.INVALID, None
    if payload.event_id != event.id or ticket.event_id != event.id:
        return ScanResult.WRONG_EVENT, ticket
    if payload.version != ticket.qr_version:
        return ScanResult.INVALID, ticket            # QR obsolète (billet réémis)

    if event.status == EventStatus.CANCELLED or ticket.status == TicketStatus.CANCELLED:
        return ScanResult.CANCELLED, ticket
    if ticket.status == TicketStatus.REFUNDED:
        return ScanResult.REFUNDED, ticket
    if ticket.status == TicketStatus.USED:
        return ScanResult.ALREADY_USED, ticket
    if ticket.status != TicketStatus.VALID:
        return ScanResult.INVALID, ticket

    opens, closes = _window(event)
    if moment < opens:
        return ScanResult.EVENT_NOT_STARTED, ticket
    if moment > closes:
        return ScanResult.EVENT_ENDED, ticket
    return ScanResult.GRANTED, ticket


async def _mark_used(db: AsyncSession, ticket: Ticket, controller: User, moment: datetime) -> bool:
    """Passage atomique valid → used. False si un autre scan l'a devancé."""
    updated = await db.scalar(
        update(Ticket)
        .where(Ticket.id == ticket.id, Ticket.status == TicketStatus.VALID)
        .values(status=TicketStatus.USED, used_at=moment, used_by=controller.id, updated_at=utcnow())
        .returning(Ticket.id)
    )
    if updated:
        ticket.status = TicketStatus.USED
        ticket.used_at = moment
        ticket.used_by = controller.id
        return True
    return False


async def _ticket_details(db: AsyncSession, ticket: Ticket) -> ScannedTicketOut:
    type_name, buyer_name = (
        await db.execute(
            select(OrderItem.ticket_type_name, Order.buyer_name)
            .join(Order, Order.id == OrderItem.order_id)
            .where(OrderItem.id == ticket.order_item_id)
        )
    ).one()
    return ScannedTicketOut(
        code=ticket.code,
        ticket_type_name=type_name,
        attendee_name=ticket.attendee_name,
        buyer_name=buyer_name,
    )


async def _first_use(db: AsyncSession, ticket: Ticket) -> tuple[str | None, str | None]:
    """Nom du contrôleur et porte du premier passage accordé."""
    row = (
        await db.execute(
            select(User.full_name, TicketScan.gate)
            .join(User, User.id == TicketScan.controller_id)
            .where(TicketScan.ticket_id == ticket.id, TicketScan.result == ScanResult.GRANTED)
            .order_by(TicketScan.scanned_at)
            .limit(1)
        )
    ).first()
    return (row[0], row[1]) if row else (None, None)


def _message(result: ScanResult, ticket_type: str | None, ticket: Ticket | None, event: Event) -> str:
    if result == ScanResult.GRANTED:
        return f"Accès autorisé — {ticket_type}"
    if result == ScanResult.ALREADY_USED and ticket and ticket.used_at:
        return f"Déjà utilisé à {_hm(ticket.used_at)}"
    if result == ScanResult.EVENT_NOT_STARTED:
        return f"Contrôle ouvert à partir de {_hm(_window(event)[0])}"
    return {
        ScanResult.ALREADY_USED: "Billet déjà utilisé",
        ScanResult.INVALID: "Billet invalide",
        ScanResult.WRONG_EVENT: "Billet d'un autre événement",
        ScanResult.CANCELLED: "Billet annulé",
        ScanResult.REFUNDED: "Billet remboursé",
        ScanResult.EVENT_ENDED: "Événement terminé",
    }[result]


# ======================================================================
# Événements à contrôler
# ======================================================================

async def list_scannable_events(db: AsyncSession, user: User) -> list[ScannableEventOut]:
    """Événements publiés de mes organisateurs, dont le contrôle n'est pas encore fermé."""
    now = utcnow()
    rows = (
        await db.execute(
            select(Event, OrganizerMember.role, Organizer.name)
            .join(OrganizerMember, OrganizerMember.organizer_id == Event.organizer_id)
            .join(Organizer, Organizer.id == Event.organizer_id)
            .where(
                OrganizerMember.user_id == user.id,
                Event.status == EventStatus.PUBLISHED,
                Event.ends_at + SCAN_CLOSES_AFTER > now,
            )
            .order_by(Event.starts_at)
        )
    ).all()
    if not rows:
        return []

    counts = {
        event_id: (sold, entered)
        for event_id, sold, entered in await db.execute(
            select(
                Ticket.event_id,
                func.count(Ticket.id),
                func.count(case((Ticket.status == TicketStatus.USED, 1))),
            )
            .where(
                Ticket.event_id.in_([r[0].id for r in rows]),
                Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)),
            )
            .group_by(Ticket.event_id)
        )
    }

    outs = []
    for event, role, organizer_name in rows:
        opens, closes = _window(event)
        sold, entered = counts.get(event.id, (0, 0))
        outs.append(
            ScannableEventOut(
                id=event.id,
                title=event.title,
                cover_url=event.cover_url,
                starts_at=event.starts_at,
                ends_at=event.ends_at,
                venue_name=event.venue_name,
                organizer_name=organizer_name,
                my_role=role,
                tickets_sold=sold,
                entered=entered,
                scan_open=opens <= now <= closes,
                scan_opens_at=opens,
                scan_closes_at=closes,
            )
        )
    return outs


# ======================================================================
# Scan en ligne
# ======================================================================

async def verify_online(db: AsyncSession, user: User, data: ScanVerifyIn) -> ScanOut:
    event, _ = await _get_controllable_event(db, user, data.event_id)
    now = utcnow()

    result, ticket = await _decide(db, event, data.token, now)
    if result == ScanResult.GRANTED and not await _mark_used(db, ticket, user, now):
        await db.refresh(ticket)
        result = ScanResult.ALREADY_USED

    db.add(
        TicketScan(
            event_id=event.id,
            ticket_id=ticket.id if ticket else None,
            controller_id=user.id,
            result=result,
            token_hash=_token_hash(data.token),
            scanned_at=now,
            is_offline=False,
            device_id=data.device_id,
            gate=data.gate,
        )
    )
    await db.commit()

    details = await _ticket_details(db, ticket) if ticket and result != ScanResult.WRONG_EVENT else None
    first_by, first_gate = (None, None)
    if result == ScanResult.ALREADY_USED and ticket:
        first_by, first_gate = await _first_use(db, ticket)

    return ScanOut(
        result=result,
        granted=result == ScanResult.GRANTED,
        message=_message(result, details.ticket_type_name if details else None, ticket, event),
        ticket=details,
        first_used_at=ticket.used_at if result == ScanResult.ALREADY_USED and ticket else None,
        first_used_by=first_by,
        first_used_gate=first_gate,
        scanned_at=now,
    )


# ======================================================================
# Hors-ligne : manifeste et synchronisation
# ======================================================================

async def get_manifest(db: AsyncSession, user: User, event_id: uuid.UUID) -> ManifestOut:
    event, _ = await _get_controllable_event(db, user, event_id)
    opens, closes = _window(event)

    rows = await db.execute(
        select(Ticket, OrderItem.ticket_type_name)
        .join(OrderItem, OrderItem.id == Ticket.order_item_id)
        .where(Ticket.event_id == event.id)
        .order_by(Ticket.code)
    )
    return ManifestOut(
        event_id=event.id,
        event_title=event.title,
        generated_at=utcnow(),
        public_key=qr.public_key_base64(),
        scan_opens_at=opens,
        scan_closes_at=closes,
        tickets=[
            ManifestTicketOut(
                id=t.id,
                v=t.qr_version,
                code=t.code,
                status=t.status,
                ticket_type_name=type_name,
                attendee_name=t.attendee_name,
                used_at=t.used_at,
            )
            for t, type_name in rows
        ],
    )


async def sync_offline(db: AsyncSession, user: User, event_id: uuid.UUID, data: SyncIn) -> SyncOut:
    event, _ = await _get_controllable_event(db, user, event_id)

    # Scans déjà reçus (renvoi du même lot) : ignorés
    client_ids = {s.client_scan_id for s in data.scans}
    known = dict(
        (
            await db.execute(
                select(TicketScan.client_scan_id, TicketScan.result).where(
                    TicketScan.controller_id == user.id,
                    TicketScan.client_scan_id.in_(client_ids),
                )
            )
        ).all()
    )

    items: list[SyncItemOut] = []
    granted = conflicts = already_synced = 0
    seen: set[str] = set()

    # Rejoués dans l'ordre chronologique réel (heure de l'appareil)
    for scan in sorted(data.scans, key=lambda s: s.scanned_at):
        if scan.client_scan_id in known or scan.client_scan_id in seen:
            already_synced += 1
            if scan.client_scan_id in known:
                items.append(
                    SyncItemOut(
                        client_scan_id=scan.client_scan_id,
                        result=known[scan.client_scan_id],
                        conflict=False,
                        message="Déjà synchronisé",
                    )
                )
            continue
        seen.add(scan.client_scan_id)

        result, ticket = await _decide(db, event, scan.token, scan.scanned_at)
        if result == ScanResult.GRANTED and not await _mark_used(db, ticket, user, scan.scanned_at):
            result = ScanResult.ALREADY_USED

        conflict = result == ScanResult.ALREADY_USED and scan.local_result == ScanResult.GRANTED
        granted += result == ScanResult.GRANTED
        conflicts += conflict

        db.add(
            TicketScan(
                event_id=event.id,
                ticket_id=ticket.id if ticket else None,
                controller_id=user.id,
                result=result,
                token_hash=_token_hash(scan.token),
                scanned_at=scan.scanned_at,
                is_offline=True,
                is_conflict=conflict,
                client_scan_id=scan.client_scan_id,
                device_id=scan.device_id,
                gate=scan.gate,
            )
        )
        items.append(
            SyncItemOut(
                client_scan_id=scan.client_scan_id,
                result=result,
                conflict=conflict,
                message=(
                    "Doublon : billet déjà utilisé ailleurs"
                    if conflict
                    else _message(result, None, ticket, event) if result != ScanResult.GRANTED
                    else "Entrée enregistrée"
                ),
            )
        )

    try:
        await db.commit()
    except IntegrityError as exc:
        await db.rollback()
        raise ConflictError(
            "Une synchronisation de cet appareil est déjà en cours, réessayez", code="sync_in_progress"
        ) from exc

    return SyncOut(
        processed=len(seen),
        granted=granted,
        conflicts=conflicts,
        already_synced=already_synced,
        items=items,
    )


# ======================================================================
# Tableau de bord du contrôle
# ======================================================================

async def get_stats(db: AsyncSession, user: User, event_id: uuid.UUID) -> ScanStatsOut:
    event, _ = await _get_controllable_event(db, user, event_id)

    by_type_rows = (
        await db.execute(
            select(
                TicketType.name,
                func.count(Ticket.id),
                func.count(case((Ticket.status == TicketStatus.USED, 1))),
            )
            .join(TicketType, TicketType.id == Ticket.ticket_type_id)
            .where(
                Ticket.event_id == event.id,
                Ticket.status.in_((TicketStatus.VALID, TicketStatus.USED)),
            )
            .group_by(TicketType.name, TicketType.sort_order)
            .order_by(TicketType.sort_order, TicketType.name)
        )
    ).all()
    by_type = [TicketTypeEntryStats(ticket_type_name=n, sold=s, entered=e) for n, s, e in by_type_rows]
    sold = sum(t.sold for t in by_type)
    entered = sum(t.entered for t in by_type)

    refused, conflicts = (
        await db.execute(
            select(
                func.count(case((TicketScan.result != ScanResult.GRANTED, 1))),
                func.count(case((TicketScan.is_conflict.is_(True), 1))),
            ).where(TicketScan.event_id == event.id)
        )
    ).one()

    recent_rows = (
        await db.execute(
            select(TicketScan, Ticket.code, TicketType.name, User.full_name)
            .join(User, User.id == TicketScan.controller_id)
            .outerjoin(Ticket, Ticket.id == TicketScan.ticket_id)
            .outerjoin(TicketType, TicketType.id == Ticket.ticket_type_id)
            .where(TicketScan.event_id == event.id)
            .order_by(TicketScan.scanned_at.desc())
            .limit(RECENT_SCANS)
        )
    ).all()

    return ScanStatsOut(
        event_id=event.id,
        sold=sold,
        entered=entered,
        remaining=sold - entered,
        refused_scans=refused,
        conflicts=conflicts,
        by_ticket_type=by_type,
        recent=[
            RecentScanOut(
                result=scan.result,
                code=code,
                ticket_type_name=type_name,
                controller_name=controller_name,
                gate=scan.gate,
                scanned_at=scan.scanned_at,
                is_offline=scan.is_offline,
                is_conflict=scan.is_conflict,
            )
            for scan, code, type_name, controller_name in recent_rows
        ],
    )