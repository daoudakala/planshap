"""
Logique du module reviews.

- Public : avis d'un lieu (résumé + liste), mon avis (créer, modifier, supprimer), signaler
- Admin  : file des signalements, décision, masquer / rétablir un avis

Règles (cahier des charges §16) :
- un avis par utilisateur et par lieu ;
- un gestionnaire ne note pas son propre lieu ;
- masquage automatique à AUTO_HIDE_THRESHOLD signalements ouverts ;
- la note du lieu est recalculée par spaces_service.refresh_rating().
"""

import uuid

from sqlalchemy import delete, func, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.enums import ReportStatus, ReviewStatus
from app.core.exceptions import BusinessRuleError, ConflictError, ForbiddenError, NotFoundError
from app.core.pagination import Page, PaginationParams, paginate
from app.core.utils import utcnow
from app.modules.reviews.models import Review, ReviewReport
from app.modules.reviews.schemas import (
    RatingBucket,
    RatingSummaryOut,
    ReportAdminOut,
    ReportDecision,
    ReportResolve,
    ReviewAdminOut,
    ReviewAuthorOut,
    ReviewOut,
    ReviewReportCreate,
    ReviewUpsert,
    SpaceReviewsOut,
)
from app.modules.spaces import service as spaces_service
from app.modules.spaces.models import Space, SpaceManager
from app.modules.users.models import User

AUTO_HIDE_THRESHOLD = 3
AUTO_HIDE_REASON = "Masqué automatiquement après plusieurs signalements"


# ======================================================================
# Mise en forme
# ======================================================================

def _initials(name: str) -> str:
    parts = [p for p in name.replace("-", " ").split() if p]
    if not parts:
        return "?"
    if len(parts) == 1:
        return parts[0][:2].upper()
    return (parts[0][0] + parts[-1][0]).upper()


async def _load_authors(db: AsyncSession, user_ids: set[uuid.UUID]) -> dict[uuid.UUID, ReviewAuthorOut]:
    if not user_ids:
        return {}
    rows = await db.execute(
        select(User.id, User.full_name, User.avatar_url).where(User.id.in_(user_ids))
    )
    return {
        row.id: ReviewAuthorOut(
            id=row.id,
            display_name=row.full_name,
            initials=_initials(row.full_name),
            avatar_url=row.avatar_url,
        )
        for row in rows
    }


def _review_out(review: Review, authors: dict, viewer_id: uuid.UUID | None) -> ReviewOut:
    return ReviewOut(
        id=review.id,
        rating=review.rating,
        comment=review.comment,
        author=authors[review.user_id],
        is_mine=viewer_id is not None and review.user_id == viewer_id,
        created_at=review.created_at,
        updated_at=review.updated_at,
    )


async def _admin_outs(db: AsyncSession, reviews: list[Review]) -> dict[uuid.UUID, ReviewAdminOut]:
    authors = await _load_authors(db, {r.user_id for r in reviews})
    spaces = {
        row.id: row
        for row in await db.execute(
            select(Space.id, Space.name, Space.slug).where(
                Space.id.in_({r.space_id for r in reviews})
            )
        )
    } if reviews else {}

    return {
        r.id: ReviewAdminOut(
            **_review_out(r, authors, None).model_dump(),
            space_id=r.space_id,
            space_name=spaces[r.space_id].name,
            space_slug=spaces[r.space_id].slug,
            status=r.status,
            open_report_count=r.open_report_count,
            hidden_reason=r.hidden_reason,
            hidden_at=r.hidden_at,
        )
        for r in reviews
    }


# ======================================================================
# Outils internes
# ======================================================================

async def _rating_summary(db: AsyncSession, space_id: uuid.UUID) -> RatingSummaryOut:
    rows = await db.execute(
        select(Review.rating, func.count(Review.id))
        .where(Review.space_id == space_id, Review.status == ReviewStatus.PUBLISHED)
        .group_by(Review.rating)
    )
    counts = {rating: count for rating, count in rows}
    total = sum(counts.values())
    average = sum(r * c for r, c in counts.items()) / total if total else 0.0

    return RatingSummaryOut(
        average=round(average, 1),
        count=total,
        distribution=[RatingBucket(stars=s, count=counts.get(s, 0)) for s in range(5, 0, -1)],
    )


async def _get_review(db: AsyncSession, review_id: uuid.UUID) -> Review:
    review = await db.get(Review, review_id)
    if review is None:
        raise NotFoundError("Avis introuvable")
    return review


async def _get_my_review(db: AsyncSession, user_id: uuid.UUID, space_id: uuid.UUID) -> Review | None:
    return await db.scalar(
        select(Review).where(Review.user_id == user_id, Review.space_id == space_id)
    )


def _hide(review: Review, reason: str) -> None:
    review.status = ReviewStatus.HIDDEN
    review.hidden_reason = reason
    review.hidden_at = utcnow()


def _restore(review: Review) -> None:
    review.status = ReviewStatus.PUBLISHED
    review.hidden_reason = None
    review.hidden_at = None


async def _close_open_reports(
    db: AsyncSession, review: Review, status: ReportStatus, admin_id: uuid.UUID
) -> None:
    await db.execute(
        update(ReviewReport)
        .where(ReviewReport.review_id == review.id, ReviewReport.status == ReportStatus.OPEN)
        .values(status=status, resolved_by=admin_id, resolved_at=utcnow())
    )
    review.open_report_count = 0


# ======================================================================
# Public
# ======================================================================

async def get_space_reviews(
    db: AsyncSession,
    space_id: uuid.UUID,
    pagination: PaginationParams,
    viewer: User | None,
) -> SpaceReviewsOut:
    await spaces_service.get_published_space(db, space_id)

    query = select(Review).where(
        Review.space_id == space_id, Review.status == ReviewStatus.PUBLISHED
    )
    my_review = None
    if viewer:
        my_review = await _get_my_review(db, viewer.id, space_id)
        # Mon avis est affiché à part (« Votre note ») : pas en double dans la liste
        query = query.where(Review.user_id != viewer.id)

    reviews, total = await paginate(
        db, query.order_by(Review.created_at.desc(), Review.id), pagination
    )

    user_ids = {r.user_id for r in reviews}
    if my_review:
        user_ids.add(my_review.user_id)
    authors = await _load_authors(db, user_ids)
    viewer_id = viewer.id if viewer else None

    return SpaceReviewsOut(
        summary=await _rating_summary(db, space_id),
        my_review=_review_out(my_review, authors, viewer_id) if my_review else None,
        reviews=Page.build(
            [_review_out(r, authors, viewer_id) for r in reviews], total, pagination
        ),
    )


async def upsert_my_review(
    db: AsyncSession, user: User, space_id: uuid.UUID, data: ReviewUpsert
) -> ReviewOut:
    await spaces_service.get_published_space(db, space_id)

    manages_space = await db.scalar(
        select(SpaceManager.id).where(
            SpaceManager.space_id == space_id, SpaceManager.user_id == user.id
        )
    )
    if manages_space:
        raise ForbiddenError("Vous ne pouvez pas noter un lieu que vous gérez", code="own_space")

    review = await _get_my_review(db, user.id, space_id)
    if review:
        review.rating = data.rating
        review.comment = data.comment
        review.updated_at = utcnow()
    else:
        review = Review(user_id=user.id, space_id=space_id, rating=data.rating, comment=data.comment)
        db.add(review)

    try:
        await db.flush()
    except IntegrityError as exc:  # double envoi simultané
        await db.rollback()
        raise ConflictError("Votre avis est déjà en cours d'enregistrement") from exc

    await spaces_service.refresh_rating(db, space_id)
    await db.commit()
    await db.refresh(review)

    authors = await _load_authors(db, {user.id})
    return _review_out(review, authors, user.id)


async def delete_my_review(db: AsyncSession, user: User, space_id: uuid.UUID) -> None:
    result = await db.execute(
        delete(Review).where(Review.user_id == user.id, Review.space_id == space_id)
    )
    if result.rowcount == 0:
        raise NotFoundError("Vous n'avez pas d'avis sur ce lieu")
    await spaces_service.refresh_rating(db, space_id)
    await db.commit()


async def report_review(
    db: AsyncSession, user: User, review_id: uuid.UUID, data: ReviewReportCreate
) -> None:
    review = await _get_review(db, review_id)
    if review.user_id == user.id:
        raise BusinessRuleError("Vous ne pouvez pas signaler votre propre avis", code="own_review")

    already = await db.scalar(
        select(ReviewReport.id).where(
            ReviewReport.review_id == review_id, ReviewReport.reporter_id == user.id
        )
    )
    if already:
        raise ConflictError("Vous avez déjà signalé cet avis", code="already_reported")

    db.add(ReviewReport(review_id=review_id, reporter_id=user.id, reason=data.reason, comment=data.comment))
    review.open_report_count += 1

    if review.status == ReviewStatus.PUBLISHED and review.open_report_count >= AUTO_HIDE_THRESHOLD:
        _hide(review, AUTO_HIDE_REASON)
        await db.flush()
        await spaces_service.refresh_rating(db, review.space_id)

    await db.commit()


# ======================================================================
# Administration
# ======================================================================

async def admin_list_reports(
    db: AsyncSession,
    pagination: PaginationParams,
    status: ReportStatus | None = ReportStatus.OPEN,
) -> Page[ReportAdminOut]:
    query = select(ReviewReport)
    if status:
        query = query.where(ReviewReport.status == status)
    reports, total = await paginate(
        db, query.order_by(ReviewReport.created_at.asc(), ReviewReport.id), pagination
    )

    reviews = list(
        await db.scalars(select(Review).where(Review.id.in_({r.review_id for r in reports})))
    ) if reports else []
    review_outs = await _admin_outs(db, reviews)

    items = [
        ReportAdminOut(
            id=r.id,
            reason=r.reason,
            comment=r.comment,
            status=r.status,
            reporter_id=r.reporter_id,
            created_at=r.created_at,
            resolved_at=r.resolved_at,
            review=review_outs[r.review_id],
        )
        for r in reports
    ]
    return Page.build(items, total, pagination)


async def admin_resolve_report(
    db: AsyncSession, admin: User, report_id: uuid.UUID, data: ReportResolve
) -> ReviewAdminOut:
    report = await db.get(ReviewReport, report_id)
    if report is None:
        raise NotFoundError("Signalement introuvable")
    if report.status != ReportStatus.OPEN:
        raise BusinessRuleError("Ce signalement est déjà traité", code="report_closed")

    review = await _get_review(db, report.review_id)

    if data.decision == ReportDecision.HIDE_REVIEW:
        # Signalement fondé : l'avis est masqué et TOUS ses signalements ouverts sont clos
        _hide(review, data.note or "Masqué par la modération")
        await _close_open_reports(db, review, ReportStatus.RESOLVED, admin.id)
    else:
        report.status = ReportStatus.DISMISSED
        report.resolved_by = admin.id
        report.resolved_at = utcnow()
        review.open_report_count = max(review.open_report_count - 1, 0)
        # Masquage automatique levé si le seuil n'est plus atteint
        if (
            review.status == ReviewStatus.HIDDEN
            and review.hidden_reason == AUTO_HIDE_REASON
            and review.open_report_count < AUTO_HIDE_THRESHOLD
        ):
            _restore(review)

    await db.flush()
    await spaces_service.refresh_rating(db, review.space_id)
    await db.commit()
    return (await _admin_outs(db, [review]))[review.id]


async def admin_list_reviews(
    db: AsyncSession,
    pagination: PaginationParams,
    *,
    status: ReviewStatus | None = None,
    space_id: uuid.UUID | None = None,
) -> Page[ReviewAdminOut]:
    query = select(Review)
    if status:
        query = query.where(Review.status == status)
    if space_id:
        query = query.where(Review.space_id == space_id)
    reviews, total = await paginate(
        db, query.order_by(Review.created_at.desc(), Review.id), pagination
    )
    outs = await _admin_outs(db, reviews)
    return Page.build([outs[r.id] for r in reviews], total, pagination)


async def admin_hide_review(
    db: AsyncSession, admin: User, review_id: uuid.UUID, reason: str
) -> ReviewAdminOut:
    review = await _get_review(db, review_id)
    _hide(review, reason)
    await _close_open_reports(db, review, ReportStatus.RESOLVED, admin.id)
    await db.flush()
    await spaces_service.refresh_rating(db, review.space_id)
    await db.commit()
    return (await _admin_outs(db, [review]))[review.id]


async def admin_restore_review(
    db: AsyncSession, admin: User, review_id: uuid.UUID
) -> ReviewAdminOut:
    review = await _get_review(db, review_id)
    if review.status != ReviewStatus.HIDDEN:
        raise BusinessRuleError("Cet avis n'est pas masqué", code="not_hidden")
    _restore(review)
    await _close_open_reports(db, review, ReportStatus.DISMISSED, admin.id)
    await db.flush()
    await spaces_service.refresh_rating(db, review.space_id)
    await db.commit()
    return (await _admin_outs(db, [review]))[review.id]