import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../filters/search_filters.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Événements publics.
class EventsRepository {
  EventsRepository(this._api);

  final ApiClient _api;

  /// Recherche paginée (Explorer › Événements, page d'un organisateur ou d'un lieu via la portée).
  Future<Paginated<EventSummary>> search(
    SearchFilters filters, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    SearchTarget.events.path,
    item: EventSummary.fromJson,
    page: page,
    query: filters.toQuery(SearchTarget.events),
    cancelToken: cancelToken,
  );

  /// Fiche complète d'un événement publié (GET /events/{slug}).
  Future<EventDetail> detail(String slug, {CancelToken? cancelToken}) =>
      _api.get<EventDetail>(
        '${SearchTarget.events.path}/${Uri.encodeComponent(slug)}',
        parse: (data) => EventDetail.fromJson(data as Map<String, dynamic>),
        cancelToken: cancelToken,
      );
}

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => EventsRepository(ref.watch(apiClientProvider)),
);

/// Fiche événement, par slug. Requête annulée si l'écran est quitté avant la réponse.
final eventDetailProvider = FutureProvider.autoDispose
    .family<EventDetail, String>((ref, slug) {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(eventsRepositoryProvider)
          .detail(slug, cancelToken: cancelToken);
    });
