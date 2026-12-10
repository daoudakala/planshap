import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

/// Liste complète des avis d'un lieu (page « Tous les avis »).
class SpaceReviewList extends PagedNotifier<Review> {
  SpaceReviewList(this.spaceId);

  final String spaceId;

  @override
  PagedState<Review> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<Review>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(reviewsRepositoryProvider).reviewsPage(spaceId, page: request, cancelToken: cancelToken);
}

final spaceReviewListProvider = NotifierProvider.autoDispose.family<SpaceReviewList, PagedState<Review>, String>(
  SpaceReviewList.new,
);

/// Dépôt, suppression, signalement. Les erreurs (ApiException) remontent à la feuille qui les affiche.
class ReviewActions {
  ReviewActions(this._ref);

  final Ref _ref;

  ReviewsRepository get _repository => _ref.read(reviewsRepositoryProvider);

  Future<void> save({required String spaceId, required String slug, required int rating, String? comment}) async {
    final text = comment?.trim();
    await _repository.upsertMine(spaceId, rating: rating, comment: (text == null || text.isEmpty) ? null : text);
    _refresh(spaceId, slug);
  }

  Future<void> delete({required String spaceId, required String slug}) async {
    await _repository.deleteMine(spaceId);
    _refresh(spaceId, slug);
  }

  Future<void> report({required String reviewId, required ReportReason reason, String? comment}) {
    final text = comment?.trim();
    return _repository.report(reviewId, reason: reason, comment: (text == null || text.isEmpty) ? null : text);
  }

  /// Section, liste complète et fiche (note moyenne, nombre d'avis).
  void _refresh(String spaceId, String slug) {
    _ref
      ..invalidate(spaceReviewsProvider(spaceId))
      ..invalidate(spaceReviewListProvider(spaceId))
      ..invalidate(spaceDetailProvider(slug));
  }
}

final reviewActionsProvider = Provider<ReviewActions>(ReviewActions.new);
