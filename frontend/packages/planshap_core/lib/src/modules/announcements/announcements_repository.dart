import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../filters/search_filters.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Annonces publiques (fiche publique par slug ; l'id n'existe qu'en business/admin).
class AnnouncementsRepository {
  AnnouncementsRepository(this._api);

  final ApiClient _api;

  /// Recherche paginée (annonces d'un lieu, recherche dédiée).
  Future<Paginated<AnnouncementSummary>> search(
    SearchFilters filters, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    SearchTarget.announcements.path,
    item: AnnouncementSummary.fromJson,
    page: page,
    query: filters.toQuery(SearchTarget.announcements),
    cancelToken: cancelToken,
  );

  /// Fiche complète d'une annonce publiée (GET /announcements/{slug}).
  Future<AnnouncementDetail> detail(String slug, {CancelToken? cancelToken}) =>
      _api.get<AnnouncementDetail>(
        '${SearchTarget.announcements.path}/${Uri.encodeComponent(slug)}',
        parse: (data) =>
            AnnouncementDetail.fromJson(data as Map<String, dynamic>),
        cancelToken: cancelToken,
      );
}

final announcementsRepositoryProvider = Provider<AnnouncementsRepository>(
  (ref) => AnnouncementsRepository(ref.watch(apiClientProvider)),
);

/// Fiche annonce, par slug. Requête annulée si l'écran est quitté avant la réponse.
final announcementDetailProvider = FutureProvider.autoDispose
    .family<AnnouncementDetail, String>((ref, slug) {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(announcementsRepositoryProvider)
          .detail(slug, cancelToken: cancelToken);
    });
