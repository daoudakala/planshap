import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../filters/search_filters.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// /home et /feed.
class FeedRepository {
  FeedRepository(this._api);

  final ApiClient _api;

  /// Accueil. Zone facultative : position (lat + lng ensemble) OU ville / commune.
  Future<HomeData> home({
    double? lat,
    double? lng,
    String? cityId,
    String? communeId,
    CancelToken? cancelToken,
  }) => _api.get(
    '/home',
    query: {
      if (lat != null && lng != null) 'lat': lat,
      if (lat != null && lng != null) 'lng': lng,
      // Comme le backend : une commune prime sur sa ville
      if (communeId == null) 'city_id': cityId,
      'commune_id': communeId,
    },
    cancelToken: cancelToken,
    parse: (json) => HomeData.fromJson(Map<String, dynamic>.from(json! as Map)),
  );

  /// Flux unifié (onglet « Annonces » d'Explorer) : événements + annonces.
  Future<Paginated<FeedCard>> feed(
    SearchFilters filters, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    SearchTarget.feed.path,
    item: FeedCard.fromJson,
    page: page,
    query: filters.toQuery(SearchTarget.feed),
    cancelToken: cancelToken,
  );
}

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(ref.watch(apiClientProvider)),
);
