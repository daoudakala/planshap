import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../../shared/csv.dart';
import '../../../shared/paged_list.dart';

// ---------------------------------------------------------------------------
// Critères des tableaux, lus depuis l'URL (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// /o/:orgId/finance?page=… (bilan par événement).
EventFinancesQuery eventFinancesQueryFromUri(String organizerId, Uri uri) =>
    (organizerId: organizerId, offset: offsetOfPage(uri.queryParameters['page'], financePageSize));

/// /o/:orgId/finance/ledger?type=…&page=…
LedgerQuery ledgerQueryFromUri(String organizerId, Uri uri) {
  final params = uri.queryParameters;
  final type = LedgerEntryType.values.where((t) => t != LedgerEntryType.unknown && t.wire == params['type']).firstOrNull;
  return (
    organizerId: organizerId,
    type: type,
    eventId: null,
    offset: offsetOfPage(params['page'], financePageSize),
  );
}

/// /o/:orgId/finance/withdrawals?page=…
WithdrawalsQuery withdrawalsQueryFromUri(String organizerId, Uri uri) =>
    (organizerId: organizerId, offset: offsetOfPage(uri.queryParameters['page'], financePageSize));

// ---------------------------------------------------------------------------
// Saisie d'un numéro Mobile Money (fonction pure, testée)
// ---------------------------------------------------------------------------

/// « 07 01 02 03 04 », « 0701020304 », « +225 07… », « 00225 07… » → « +2250701020304 » ;
/// null si ce n'est pas un numéro ivoirien à 10 chiffres. Le backend reste juge.
String? normalizeCiMobile(String input) {
  var digits = input.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+225')) {
    digits = digits.substring(4);
  } else if (digits.startsWith('00225')) {
    digits = digits.substring(5);
  } else if (digits.startsWith('225') && digits.length == 13) {
    digits = digits.substring(3);
  }
  if (!RegExp(r'^\d{10}$').hasMatch(digits)) return null;
  return '+225$digits';
}

// ---------------------------------------------------------------------------
// Export CSV du grand livre (fonction pure, testée)
// ---------------------------------------------------------------------------

String ledgerCsv(List<LedgerEntryItem> entries) => toCsv([
  ['Date', 'Type', 'Libellé', 'Montant (FCFA)'],
  for (final entry in entries) [csvDate(entry.createdAt), entry.type.label, entry.description, '${entry.amount}'],
]);

/// Toutes les écritures du filtre en cours.
Future<List<LedgerEntryItem>> fetchAllLedger(BusinessFinanceRepository repository, LedgerQuery query) =>
    fetchAllPages((page) => repository.ledger(query.organizerId, type: query.type, eventId: query.eventId, page: page));

// ---------------------------------------------------------------------------
// Écritures : moyens de retrait et retraits (propriétaire)
// ---------------------------------------------------------------------------

class FinanceEditorState {
  const FinanceEditorState({this.busy = false, this.error, this.fieldErrors = const {}});

  final bool busy;
  final ApiException? error;
  final Map<String, String> fieldErrors;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

class FinanceEditorController extends Notifier<FinanceEditorState> {
  @override
  FinanceEditorState build() => const FinanceEditorState();

  BusinessFinanceRepository get _repository => ref.read(businessFinanceRepositoryProvider);

  /// Soldes, retraits et moyens relus après chaque écriture.
  void _refresh(String organizerId) {
    ref.invalidate(financeBalanceProvider(organizerId));
    ref.invalidate(payoutMethodsProvider(organizerId));
    ref.invalidate(withdrawalsProvider);
    ref.invalidate(ledgerProvider);
  }

  Future<T?> _run<T>(String organizerId, Future<T> Function() action) async {
    if (state.busy) return null;
    state = const FinanceEditorState(busy: true);
    try {
      final result = await action();
      _refresh(organizerId);
      if (ref.mounted) state = const FinanceEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) state = FinanceEditorState(error: error, fieldErrors: error.fieldErrors);
      return null;
    }
  }

  Future<PayoutMethod?> addPayoutMethod(String organizerId, PayoutMethodInput input) =>
      _run(organizerId, () => _repository.addPayoutMethod(organizerId, input));

  Future<List<PayoutMethod>?> setDefault(String organizerId, String methodId) =>
      _run(organizerId, () => _repository.setDefaultPayoutMethod(organizerId, methodId));

  Future<List<PayoutMethod>?> disable(String organizerId, String methodId) =>
      _run(organizerId, () => _repository.disablePayoutMethod(organizerId, methodId));

  Future<Withdrawal?> requestWithdrawal(String organizerId, WithdrawalInput input) =>
      _run(organizerId, () => _repository.requestWithdrawal(organizerId, input));

  Future<Withdrawal?> cancelWithdrawal(String organizerId, String withdrawalId) =>
      _run(organizerId, () => _repository.cancelWithdrawal(organizerId, withdrawalId));

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = FinanceEditorState(error: state.error, fieldErrors: {...state.fieldErrors}..remove(field));
  }

  void reset() => state = const FinanceEditorState();
}

final financeEditorProvider = NotifierProvider.autoDispose<FinanceEditorController, FinanceEditorState>(
  FinanceEditorController.new,
);