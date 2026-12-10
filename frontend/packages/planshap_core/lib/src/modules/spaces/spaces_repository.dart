import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../filters/search_filters.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Lieux publics.
class SpacesRepository {
  SpacesRepository(this._api);

  final ApiClient _api;

  /// Recherche paginée (Explorer › Lieux).
  Future<Paginated<SpaceSummary>> search(
    SearchFilters filters, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    SearchTarget.spaces.path,
    item: SpaceSummary.fromJson,
    page: page,
    query: filters.toQuery(SearchTarget.spaces),
    cancelToken: cancelToken,
  );

  /// Fiche complète d'un lieu publié (GET /spaces/{slug}).
  Future<SpaceDetail> detail(String slug, {CancelToken? cancelToken}) =>
      _api.get<SpaceDetail>(
        '${SearchTarget.spaces.path}/${Uri.encodeComponent(slug)}',
        parse: (data) => SpaceDetail.fromJson(data as Map<String, dynamic>),
        cancelToken: cancelToken,
      );
}

final spacesRepositoryProvider = Provider<SpacesRepository>(
  (ref) => SpacesRepository(ref.watch(apiClientProvider)),
);

/// Fiche lieu, par slug. Requête annulée si l'écran est quitté avant la réponse.
final spaceDetailProvider = FutureProvider.autoDispose
    .family<SpaceDetail, String>((ref, slug) {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(spacesRepositoryProvider)
          .detail(slug, cancelToken: cancelToken);
    });
