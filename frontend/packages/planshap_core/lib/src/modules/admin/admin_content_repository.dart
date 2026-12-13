import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../announcements/models.dart';
import 'admin_moderation_repository.dart' show adminPageSize;
import 'models.dart';

/// Modération du contenu des utilisateurs et des établissements : signalements, avis, annonces.
/// Le backend reste juge (report_closed, not_hidden, invalid_status…).
class AdminContentRepository {
  AdminContentRepository(this._api);

  final ApiClient _api;

  static ReviewAdmin _review(Object? json) => ReviewAdmin.fromJson(json! as Map<String, dynamic>);
  static AnnouncementBusiness _announcement(Object? json) =>
      AnnouncementBusiness.fromJson(json! as Map<String, dynamic>);

  // --- Signalements (les plus anciens d'abord) ---

  /// Ouverts seulement, ou tous (`all`).
  Future<Paginated<ReviewReportAdmin>> reports({
    bool all = false,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/reviews/reports',
    item: ReviewReportAdmin.fromJson,
    page: page,
    query: {if (all) 'all_statuses': 'true'},
    cancelToken: cancelToken,
  );

  /// Refus : report_closed (déjà traité).
  Future<ReviewAdmin> resolveReport(String id, ReportDecision decision, {String? note}) {
    final text = note?.trim();
    return _api.post(
      '/admin/reviews/reports/${Uri.encodeComponent(id)}/resolve',
      body: {'decision': decision.wire, 'note': text == null || text.isEmpty ? null : text},
      parse: _review,
    );
  }

  // --- Avis ---

  Future<Paginated<ReviewAdmin>> reviews({
    ReviewModerationStatus? status,
    String? spaceId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/reviews',
    item: ReviewAdmin.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'space_id': spaceId},
    cancelToken: cancelToken,
  );

  /// Motif ≥ 3 caractères.
  Future<ReviewAdmin> hideReview(String id, String reason) =>
      _api.post('/admin/reviews/${Uri.encodeComponent(id)}/hide', body: {'reason': reason.trim()}, parse: _review);

  /// Refus : not_hidden.
  Future<ReviewAdmin> restoreReview(String id) =>
      _api.post('/admin/reviews/${Uri.encodeComponent(id)}/restore', parse: _review);

  // --- Annonces ---

  Future<Paginated<AnnouncementBusiness>> announcements({
    AnnouncementStatus? status,
    String? q,
    String? spaceId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/announcements',
    item: AnnouncementBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'q': q, 'space_id': spaceId},
    cancelToken: cancelToken,
  );

  /// Motif ≥ 5 caractères ; l'établissement ne peut plus la modifier (announcement_removed).
  Future<AnnouncementBusiness> removeAnnouncement(String id, String reason) => _api.post(
    '/admin/announcements/${Uri.encodeComponent(id)}/remove',
    body: {'reason': reason.trim()},
    parse: _announcement,
  );

  /// Retirée par la modération seulement (invalid_status sinon) ; republiée telle quelle.
  Future<AnnouncementBusiness> restoreAnnouncement(String id) =>
      _api.post('/admin/announcements/${Uri.encodeComponent(id)}/restore', parse: _announcement);

  /// Publiée seulement (sauf pour retirer : `until` null).
  Future<AnnouncementBusiness> setAnnouncementFeatured(String id, DateTime? until) => _api.put(
    '/admin/announcements/${Uri.encodeComponent(id)}/featured',
    body: {'featured_until': until?.toUtc().toIso8601String()},
    parse: _announcement,
  );
}

final adminContentRepositoryProvider = Provider<AdminContentRepository>(
  (ref) => AdminContentRepository(ref.watch(apiClientProvider)),
);

typedef AdminReportsQuery = ({bool all, int offset});
typedef AdminReviewsQuery = ({ReviewModerationStatus? status, String? spaceId, int offset});
typedef AdminAnnouncementsQuery = ({AnnouncementStatus? status, String? q, String? spaceId, int offset});

final adminReportsProvider = FutureProvider.autoDispose.family<Paginated<ReviewReportAdmin>, AdminReportsQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminContentRepositoryProvider)
      .reports(all: query.all, page: PageRequest(limit: adminPageSize, offset: query.offset), cancelToken: cancelToken);
});

final adminReviewsProvider = FutureProvider.autoDispose.family<Paginated<ReviewAdmin>, AdminReviewsQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminContentRepositoryProvider)
      .reviews(
        status: query.status,
        spaceId: query.spaceId,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

final adminAnnouncementsProvider = FutureProvider.autoDispose
    .family<Paginated<AnnouncementBusiness>, AdminAnnouncementsQuery>((ref, query) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(adminContentRepositoryProvider)
          .announcements(
            status: query.status,
            q: query.q,
            spaceId: query.spaceId,
            page: PageRequest(limit: adminPageSize, offset: query.offset),
            cancelToken: cancelToken,
          );
    });