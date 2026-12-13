import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../finance/models.dart';
import '../ticketing/models.dart';
import 'admin_moderation_repository.dart' show adminPageSize;
import 'models.dart';

/// Action sur un retrait (WithdrawalProcess.action).
enum WithdrawalAction {
  /// Le transfert est lancé.
  start('start'),

  /// Transfert fait : référence obligatoire.
  complete('complete'),

  /// Transfert impossible : motif obligatoire, montant restitué.
  fail('fail'),

  /// En attente seulement : motif obligatoire, montant restitué.
  cancel('cancel');

  const WithdrawalAction(this.wire);
  final String wire;
}

/// Finance de la plateforme (/admin/finance, /admin/orders) : retraits, moyens de retrait,
/// commissions, ajustements, remboursements. Le backend reste juge (invalid_status, method_disabled…).
class AdminFinanceRepository {
  AdminFinanceRepository(this._api);

  final ApiClient _api;

  static const _base = '/admin/finance';

  static WithdrawalAdmin _withdrawal(Object? json) => WithdrawalAdmin.fromJson(json! as Map<String, dynamic>);
  static PayoutMethod _method(Object? json) => PayoutMethod.fromJson(json! as Map<String, dynamic>);
  static CommissionRule _rule(Object? json) => CommissionRule.fromJson(json! as Map<String, dynamic>);

  // --- Retraits (les plus anciens d'abord ; un statut est toujours filtré) ---

  Future<Paginated<WithdrawalAdmin>> withdrawals({
    WithdrawalStatus status = WithdrawalStatus.pending,
    String? organizerId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/withdrawals',
    item: WithdrawalAdmin.fromJson,
    page: page,
    query: {'status_filter': status.wire, 'organizer_id': organizerId},
    cancelToken: cancelToken,
  );

  Future<WithdrawalAdmin> processWithdrawal(
    String id,
    WithdrawalAction action, {
    String? externalReference,
    String? reason,
  }) => _api.post(
    '$_base/withdrawals/${Uri.encodeComponent(id)}/process',
    body: {
      'action': action.wire,
      'external_reference': externalReference?.trim(),
      'reason': reason?.trim(),
    },
    parse: _withdrawal,
  );

  // --- Moyens de retrait (les plus anciens d'abord) ---

  Future<Paginated<PayoutMethodAdmin>> payoutMethods({
    PayoutMethodStatus status = PayoutMethodStatus.pendingVerification,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/payout-methods',
    item: PayoutMethodAdmin.fromJson,
    page: page,
    query: {'status_filter': status.wire},
    cancelToken: cancelToken,
  );

  /// Refus : method_disabled (un moyen désactivé ne redevient pas utilisable).
  Future<PayoutMethod> verifyPayoutMethod(String id) =>
      _api.post('$_base/payout-methods/${Uri.encodeComponent(id)}/verify', parse: _method);

  Future<PayoutMethod> disablePayoutMethod(String id) =>
      _api.post('$_base/payout-methods/${Uri.encodeComponent(id)}/disable', parse: _method);

  // --- Commissions ---

  Future<Paginated<CommissionRule>> commissionRules({
    bool activeOnly = true,
    String? organizerId,
    String? eventId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/commission-rules',
    item: CommissionRule.fromJson,
    page: page,
    query: {'active_only': '$activeOnly', 'organizer_id': organizerId, 'event_id': eventId},
    cancelToken: cancelToken,
  );

  /// Refus : validation_error (taux hors 0–50, organisateur ET événement), 404 cible inconnue.
  Future<CommissionRule> createCommissionRule(CommissionRuleInput input) =>
      _api.post('$_base/commission-rules', body: input.toJson(), parse: _rule);

  /// Les commandes déjà passées gardent leur commission.
  Future<CommissionRule> deactivateCommissionRule(String id) =>
      _api.post('$_base/commission-rules/${Uri.encodeComponent(id)}/deactivate', parse: _rule);

  // --- Organisateur : solde et ajustements ---

  Future<FinanceBalance> organizerBalance(String organizerId, {CancelToken? cancelToken}) => _api.get(
    '$_base/organizers/${Uri.encodeComponent(organizerId)}/balance',
    parse: (json) => FinanceBalance.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );

  /// Montant signé (positif = crédit, négatif = débit, jamais 0), motif ≥ 10 caractères.
  /// Refus : invalid_event (événement d'un autre organisateur).
  Future<LedgerEntryItem> createAdjustment({
    required String organizerId,
    required int amount,
    required String description,
    String? eventId,
  }) => _api.post(
    '$_base/adjustments',
    body: {'organizer_id': organizerId, 'amount': amount, 'description': description.trim(), 'event_id': eventId},
    parse: (json) => LedgerEntryItem.fromJson(json! as Map<String, dynamic>),
  );

  // --- Commandes et remboursements ---

  /// Commandes de la plateforme ; `reference` : exacte (majuscules non exigées) ;
  /// `refundRequired` : paiements reçus après expiration, sans place.
  Future<Paginated<TicketOrderBusiness>> orders({
    OrderStatus? status,
    String? eventId,
    String? reference,
    bool refundRequired = false,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/admin/orders',
    item: TicketOrderBusiness.fromJson,
    page: page,
    query: {
      'status_filter': status?.wire,
      'event_id': eventId,
      'reference': reference,
      if (refundRequired) 'refund_required': 'true',
    },
    cancelToken: cancelToken,
  );

  /// Refus : already_refunded, free_order, ticket_used, provider_refund_failed (rembourser à la main
  /// puis confirmer avec `manual`).
  Future<RefundResult> refundOrder(String orderId, String reason, {bool manual = false}) => _api.post(
    '$_base/orders/${Uri.encodeComponent(orderId)}/refund',
    body: {'reason': reason.trim(), 'manual': manual},
    parse: (json) => RefundResult.fromJson(json! as Map<String, dynamic>),
  );

  /// Événement annulé seulement (event_not_cancelled) : toutes ses commandes payées.
  Future<EventRefundResult> refundEvent(String eventId, String reason, {bool manual = false}) => _api.post(
    '$_base/events/${Uri.encodeComponent(eventId)}/refund',
    body: {'reason': reason.trim(), 'manual': manual},
    parse: (json) => EventRefundResult.fromJson(json! as Map<String, dynamic>),
  );
}

final adminFinanceRepositoryProvider = Provider<AdminFinanceRepository>(
  (ref) => AdminFinanceRepository(ref.watch(apiClientProvider)),
);

typedef AdminWithdrawalsQuery = ({WithdrawalStatus status, String? organizerId, int offset});
typedef AdminPayoutMethodsQuery = ({PayoutMethodStatus status, int offset});
typedef AdminCommissionRulesQuery = ({bool activeOnly, int offset});

final adminWithdrawalsProvider = FutureProvider.autoDispose
    .family<Paginated<WithdrawalAdmin>, AdminWithdrawalsQuery>((ref, query) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(adminFinanceRepositoryProvider)
          .withdrawals(
            status: query.status,
            organizerId: query.organizerId,
            page: PageRequest(limit: adminPageSize, offset: query.offset),
            cancelToken: cancelToken,
          );
    });

final adminPayoutMethodsProvider = FutureProvider.autoDispose
    .family<Paginated<PayoutMethodAdmin>, AdminPayoutMethodsQuery>((ref, query) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(adminFinanceRepositoryProvider)
          .payoutMethods(
            status: query.status,
            page: PageRequest(limit: adminPageSize, offset: query.offset),
            cancelToken: cancelToken,
          );
    });

final adminCommissionRulesProvider = FutureProvider.autoDispose
    .family<Paginated<CommissionRule>, AdminCommissionRulesQuery>((ref, query) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(adminFinanceRepositoryProvider)
          .commissionRules(
            activeOnly: query.activeOnly,
            page: PageRequest(limit: adminPageSize, offset: query.offset),
            cancelToken: cancelToken,
          );
    });

final adminOrganizerBalanceProvider = FutureProvider.autoDispose.family<FinanceBalance, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminFinanceRepositoryProvider).organizerBalance(id, cancelToken: cancelToken);
});

/// Paiements tardifs sans place (acheteurs à rembourser), page par page.
final adminRefundRequiredProvider = FutureProvider.autoDispose.family<Paginated<TicketOrderBusiness>, int>((
  ref,
  offset,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminFinanceRepositoryProvider)
      .orders(
        refundRequired: true,
        page: PageRequest(limit: adminPageSize, offset: offset),
        cancelToken: cancelToken,
      );
});