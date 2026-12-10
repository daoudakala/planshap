import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Avis sur les lieux. Lecture publique ; dépôt, suppression et signalement : compte requis.
class ReviewsRepository {
  ReviewsRepository(this._api);

  final ApiClient _api;

  String _spacePath(String spaceId) =>
      '/spaces/${Uri.encodeComponent(spaceId)}/reviews';

  /// GET /spaces/{space_id}/reviews : résumé + mon avis + page d'avis.
  Future<SpaceReviews> spaceReviews(
    String spaceId, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.get(
    _spacePath(spaceId),
    query: page.toQuery(),
    cancelToken: cancelToken,
    parse: (json) =>
        SpaceReviews.fromJson(Map<String, dynamic>.from(json! as Map)),
  );

  /// Page d'avis seule (liste « Voir tous les avis », PagedNotifier).
  Future<Paginated<Review>> reviewsPage(
    String spaceId, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) async => (await spaceReviews(
    spaceId,
    page: page,
    cancelToken: cancelToken,
  )).reviews;

  /// PUT /spaces/{space_id}/reviews/me : crée ou modifie mon avis.
  Future<Review> upsertMine(
    String spaceId, {
    required int rating,
    String? comment,
  }) => _api.put(
    '${_spacePath(spaceId)}/me',
    body: {'rating': rating, 'comment': comment},
    parse: (json) => Review.fromJson(Map<String, dynamic>.from(json! as Map)),
  );

  /// DELETE /spaces/{space_id}/reviews/me.
  Future<void> deleteMine(String spaceId) => _api.delete<void>(
    '${_spacePath(spaceId)}/me',
    parse: ApiClient.noContent,
  );

  /// POST /reviews/{review_id}/report.
  Future<void> report(
    String reviewId, {
    required ReportReason reason,
    String? comment,
  }) => _api.post<void>(
    '/reviews/${Uri.encodeComponent(reviewId)}/report',
    body: {'reason': reason.wire, 'comment': comment},
    parse: ApiClient.noContent,
  );
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepository(ref.watch(apiClientProvider)),
);

/// Section « Avis des visiteurs » d'une fiche lieu : résumé, mon avis, 3 avis.
/// Rechargée à la connexion / déconnexion (my_review, is_mine).
final spaceReviewsProvider = FutureProvider.autoDispose
    .family<SpaceReviews, String>((ref, spaceId) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(reviewsRepositoryProvider)
          .spaceReviews(
            spaceId,
            page: const PageRequest(limit: 3),
            cancelToken: cancelToken,
          );
    });
