import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../providers.dart';
import '../stats/models.dart' show defaultStatsDays;
import 'models.dart';

/// Vue d'ensemble de l'administration : indicateurs de la plateforme et files de travail.
/// Réservé aux administrateurs (insufficient_role sinon).
class AdminOverviewRepository {
  AdminOverviewRepository(this._api);

  final ApiClient _api;

  /// `days` : 1 à 365 (validation_error sinon).
  Future<AdminOverview> overview({int days = defaultStatsDays, CancelToken? cancelToken}) => _api.get(
    '/admin/stats/overview',
    query: {'days': days},
    parse: (json) => AdminOverview.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );

  /// Totaux des six files de travail, lus en parallèle (une ligne demandée par file).
  /// Chaque liste admin a déjà le bon filtre par défaut, sauf événements, lieux et remboursements.
  Future<AdminQueues> queues({CancelToken? cancelToken}) async {
    Future<int> count(String path, [Map<String, Object> query = const {}]) => _api.get(
      path,
      query: {...query, 'limit': 1},
      parse: (json) => ((json! as Map<String, dynamic>)['total'] as num).toInt(),
      cancelToken: cancelToken,
    );

    final totals = await Future.wait([
      count('/admin/events', {'status_filter': 'pending_review'}),
      count('/admin/spaces', {'status_filter': 'pending_review'}),
      count('/admin/reviews/reports'),
      count('/admin/finance/payout-methods'),
      count('/admin/finance/withdrawals'),
      count('/admin/orders', {'refund_required': 'true'}),
    ]);
    return AdminQueues(
      eventsToReview: totals[0],
      spacesToReview: totals[1],
      openReports: totals[2],
      payoutMethodsToVerify: totals[3],
      pendingWithdrawals: totals[4],
      refundsRequired: totals[5],
    );
  }
}

final adminOverviewRepositoryProvider = Provider<AdminOverviewRepository>(
  (ref) => AdminOverviewRepository(ref.watch(apiClientProvider)),
);

/// Vue d'ensemble sur `days` jours.
final adminOverviewProvider = FutureProvider.autoDispose.family<AdminOverview, int>((ref, days) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminOverviewRepositoryProvider).overview(days: days, cancelToken: cancelToken);
});

/// Files de travail (à invalider après chaque traitement d'un élément).
final adminQueuesProvider = FutureProvider.autoDispose<AdminQueues>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminOverviewRepositoryProvider).queues(cancelToken: cancelToken);
});