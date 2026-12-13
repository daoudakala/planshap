import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

/// Statistiques des professionnels (/business/…/dashboard, /stats). `days` : 1 à 365
/// (validation_error sinon). Organisateur et événement : propriétaires et gestionnaires ;
/// lieu : gestionnaires du lieu (not_space_manager sinon).
class BusinessStatsRepository {
  BusinessStatsRepository(this._api);

  final ApiClient _api;

  Future<OrganizerDashboard> organizerDashboard(String organizerId, {int days = defaultStatsDays, CancelToken? cancelToken}) =>
      _api.get(
        '/business/organizers/${Uri.encodeComponent(organizerId)}/dashboard',
        query: {'days': days},
        parse: (json) => OrganizerDashboard.fromJson(json! as Map<String, dynamic>),
        cancelToken: cancelToken,
      );

  Future<EventStats> eventStats(String eventId, {int days = defaultStatsDays, CancelToken? cancelToken}) => _api.get(
    '/business/events/${Uri.encodeComponent(eventId)}/stats',
    query: {'days': days},
    parse: (json) => EventStats.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );

  Future<SpaceStats> spaceStats(String spaceId, {int days = defaultStatsDays, CancelToken? cancelToken}) => _api.get(
    '/business/spaces/${Uri.encodeComponent(spaceId)}/stats',
    query: {'days': days},
    parse: (json) => SpaceStats.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );
}

final businessStatsRepositoryProvider = Provider<BusinessStatsRepository>(
  (ref) => BusinessStatsRepository(ref.watch(apiClientProvider)),
);

/// Critère commun : ressource + période (valeur : clé des providers).
typedef StatsQuery = ({String id, int days});

final organizerDashboardProvider = FutureProvider.autoDispose.family<OrganizerDashboard, StatsQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessStatsRepositoryProvider)
      .organizerDashboard(query.id, days: query.days, cancelToken: cancelToken);
});

final eventStatsProvider = FutureProvider.autoDispose.family<EventStats, StatsQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessStatsRepositoryProvider).eventStats(query.id, days: query.days, cancelToken: cancelToken);
});

final spaceStatsProvider = FutureProvider.autoDispose.family<SpaceStats, StatsQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessStatsRepositoryProvider).spaceStats(query.id, days: query.days, cancelToken: cancelToken);
});