import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../ticketing/models.dart';
import 'admin_finance_repository.dart';
import 'admin_moderation_repository.dart' show adminPageSize;
import 'supervision_models.dart';

/// Jour civil envoyé au backend (« 2026-12-13 »).
String isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// Supervision (/admin/orders, /admin/payments, /admin/audit-logs) : lecture seule.
class AdminSupervisionRepository {
  AdminSupervisionRepository(this._api);

  final ApiClient _api;

  /// Fiche d'une commande (acheteur, lignes, décomposition).
  Future<TicketOrderBusiness> order(String id, {CancelToken? cancelToken}) => _api.get(
    '/admin/orders/${Uri.encodeComponent(id)}',
    parse: (json) => TicketOrderBusiness.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );

  /// Plus récents d'abord ; `orderReference` exacte (majuscules non exigées).
  Future<Paginated<PaymentAdmin>> payments({
    PaymentStatus? status,
    String? provider,
    String? orderReference,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/payments',
    item: PaymentAdmin.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'provider': provider, 'order_reference': orderReference},
    cancelToken: cancelToken,
  );

  /// Journal, plus récent d'abord ; période en jours (bornes incluses).
  Future<Paginated<AuditLogEntry>> auditLogs({
    String? actorId,
    String? resource,
    String? targetId,
    bool? success,
    DateTime? from,
    DateTime? to,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/audit-logs',
    item: AuditLogEntry.fromJson,
    page: page,
    query: {
      'actor_id': actorId,
      'resource': resource,
      'target_id': targetId,
      'outcome': success == null ? null : (success ? 'success' : 'failure'),
      'date_from': from == null ? null : isoDay(from),
      'date_to': to == null ? null : isoDay(to),
    },
    cancelToken: cancelToken,
  );
}

final adminSupervisionRepositoryProvider = Provider<AdminSupervisionRepository>(
  (ref) => AdminSupervisionRepository(ref.watch(apiClientProvider)),
);

/// Commandes : status / eventId / reference null = tous.
typedef AdminOrdersQuery = ({OrderStatus? status, String? eventId, String? reference, bool refundRequired, int offset});

typedef AdminPaymentsQuery = ({PaymentStatus? status, String? provider, String? orderReference, int offset});

typedef AdminAuditQuery = ({
  String? actorId,
  String? resource,
  String? targetId,
  bool? success,
  DateTime? from,
  DateTime? to,
  int offset,
});

final adminOrdersProvider = FutureProvider.autoDispose.family<Paginated<TicketOrderBusiness>, AdminOrdersQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminFinanceRepositoryProvider)
      .orders(
        status: query.status,
        eventId: query.eventId,
        reference: query.reference,
        refundRequired: query.refundRequired,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

final adminOrderProvider = FutureProvider.autoDispose.family<TicketOrderBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminSupervisionRepositoryProvider).order(id, cancelToken: cancelToken);
});

final adminPaymentsProvider = FutureProvider.autoDispose.family<Paginated<PaymentAdmin>, AdminPaymentsQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminSupervisionRepositoryProvider)
      .payments(
        status: query.status,
        provider: query.provider,
        orderReference: query.orderReference,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

/// Paiements d'une commande (par sa référence), 50 au plus.
final adminOrderPaymentsProvider = FutureProvider.autoDispose.family<List<PaymentAdmin>, String>((ref, reference) async {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  final page = await ref
      .watch(adminSupervisionRepositoryProvider)
      .payments(orderReference: reference, page: const PageRequest(limit: 50), cancelToken: cancelToken);
  return page.items;
});

final adminAuditLogsProvider = FutureProvider.autoDispose.family<Paginated<AuditLogEntry>, AdminAuditQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminSupervisionRepositoryProvider)
      .auditLogs(
        actorId: query.actorId,
        resource: query.resource,
        targetId: query.targetId,
        success: query.success,
        from: query.from,
        to: query.to,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});