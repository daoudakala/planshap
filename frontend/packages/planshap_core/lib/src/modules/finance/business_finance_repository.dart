import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Finance d'un organisateur (/business/organizers/{id}/finance).
/// Consultation : propriétaire et gestionnaires ; moyens de retrait et retraits : propriétaire
/// (refus insufficient_organizer_role sinon).
class BusinessFinanceRepository {
  BusinessFinanceRepository(this._api);

  final ApiClient _api;

  static String _base(String organizerId) => '/business/organizers/${Uri.encodeComponent(organizerId)}/finance';

  static List<PayoutMethod> _parseMethods(Object? json) => [
    for (final item in json! as List) PayoutMethod.fromJson(item as Map<String, dynamic>),
  ];

  static Withdrawal _parseWithdrawal(Object? json) => Withdrawal.fromJson(json! as Map<String, dynamic>);

  Future<FinanceBalance> balance(String organizerId, {CancelToken? cancelToken}) => _api.get(
    '${_base(organizerId)}/balance',
    parse: (json) => FinanceBalance.fromJson(json! as Map<String, dynamic>),
    cancelToken: cancelToken,
  );

  /// Bilan par événement, les plus récents d'abord.
  Future<Paginated<EventFinance>> eventFinances(
    String organizerId, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '${_base(organizerId)}/events',
    item: EventFinance.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  /// Grand livre, les écritures les plus récentes d'abord.
  Future<Paginated<LedgerEntryItem>> ledger(
    String organizerId, {
    LedgerEntryType? type,
    String? eventId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '${_base(organizerId)}/ledger',
    item: LedgerEntryItem.fromJson,
    page: page,
    query: {'type_filter': type?.wire, 'event_id': eventId},
    cancelToken: cancelToken,
  );

  /// Moyens actifs (désactivés exclus), celui par défaut d'abord.
  Future<List<PayoutMethod>> payoutMethods(String organizerId, {CancelToken? cancelToken}) =>
      _api.get('${_base(organizerId)}/payout-methods', parse: _parseMethods, cancelToken: cancelToken);

  /// Ajout (à vérifier ensuite par PLAN SHAP). Refus : validation_error (numéro ou RIB manquant).
  Future<PayoutMethod> addPayoutMethod(String organizerId, PayoutMethodInput input) => _api.post(
    '${_base(organizerId)}/payout-methods',
    body: input.toJson(),
    parse: (json) => PayoutMethod.fromJson(json! as Map<String, dynamic>),
  );

  /// Refus : method_disabled. Renvoie la liste à jour.
  Future<List<PayoutMethod>> setDefaultPayoutMethod(String organizerId, String methodId) => _api.put(
    '${_base(organizerId)}/payout-methods/${Uri.encodeComponent(methodId)}/default',
    parse: _parseMethods,
  );

  /// Désactivation (les retraits passés gardent leur copie). Renvoie la liste à jour.
  Future<List<PayoutMethod>> disablePayoutMethod(String organizerId, String methodId) => _api.delete(
    '${_base(organizerId)}/payout-methods/${Uri.encodeComponent(methodId)}',
    parse: _parseMethods,
  );

  Future<Paginated<Withdrawal>> withdrawals(
    String organizerId, {
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '${_base(organizerId)}/withdrawals',
    item: Withdrawal.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  /// Montant bloqué tout de suite. Refus : method_not_verified, amount_too_low,
  /// insufficient_balance (details.available), organizer_suspended.
  Future<Withdrawal> requestWithdrawal(String organizerId, WithdrawalInput input) =>
      _api.post('${_base(organizerId)}/withdrawals', body: input.toJson(), parse: _parseWithdrawal);

  /// Demande en attente seulement (invalid_status sinon) ; montant restitué.
  Future<Withdrawal> cancelWithdrawal(String organizerId, String withdrawalId) => _api.post(
    '${_base(organizerId)}/withdrawals/${Uri.encodeComponent(withdrawalId)}/cancel',
    parse: _parseWithdrawal,
  );
}

final businessFinanceRepositoryProvider = Provider<BusinessFinanceRepository>(
  (ref) => BusinessFinanceRepository(ref.watch(apiClientProvider)),
);

/// Taille d'une page des tableaux de la finance.
const financePageSize = 20;

/// Soldes d'un organisateur.
final financeBalanceProvider = FutureProvider.autoDispose.family<FinanceBalance, String>((ref, organizerId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessFinanceRepositoryProvider).balance(organizerId, cancelToken: cancelToken);
});

/// Critères du bilan par événement (valeur : clé du provider).
typedef EventFinancesQuery = ({String organizerId, int offset});

final eventFinancesProvider = FutureProvider.autoDispose.family<Paginated<EventFinance>, EventFinancesQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessFinanceRepositoryProvider)
      .eventFinances(
        query.organizerId,
        page: PageRequest(limit: financePageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

/// Critères du grand livre (valeur : clé du provider).
typedef LedgerQuery = ({String organizerId, LedgerEntryType? type, String? eventId, int offset});

final ledgerProvider = FutureProvider.autoDispose.family<Paginated<LedgerEntryItem>, LedgerQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessFinanceRepositoryProvider)
      .ledger(
        query.organizerId,
        type: query.type,
        eventId: query.eventId,
        page: PageRequest(limit: financePageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

/// Moyens de retrait actifs d'un organisateur.
final payoutMethodsProvider = FutureProvider.autoDispose.family<List<PayoutMethod>, String>((ref, organizerId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessFinanceRepositoryProvider).payoutMethods(organizerId, cancelToken: cancelToken);
});

/// Critères de l'historique des retraits (valeur : clé du provider).
typedef WithdrawalsQuery = ({String organizerId, int offset});

final withdrawalsProvider = FutureProvider.autoDispose.family<Paginated<Withdrawal>, WithdrawalsQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessFinanceRepositoryProvider)
      .withdrawals(
        query.organizerId,
        page: PageRequest(limit: financePageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});