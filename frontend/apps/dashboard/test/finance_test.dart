import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/finance/application/finance_editor.dart';
import 'package:planshap_dashboard/router/access.dart';

void main() {
  group('Adresses et critères', () {
    test('vue d’ensemble : page', () {
      expect(Routes.organizerFinanceWith('o'), '/o/o/finance');
      expect(Routes.organizerFinanceWith('o', page: 2), '/o/o/finance?page=2');
      final query = eventFinancesQueryFromUri('o', Uri.parse('/o/o/finance?page=3'));
      expect(query.organizerId, 'o');
      expect(query.offset, 2 * financePageSize);
    });

    test('historique : type et page, valeurs invalides ignorées', () {
      final location = Routes.organizerFinanceLedger('o', type: LedgerEntryType.paymentFee.wire, page: 2);
      expect(location, '/o/o/finance/ledger?type=payment_fee&page=2');
      final query = ledgerQueryFromUri('o', Uri.parse(location));
      expect(query.type, LedgerEntryType.paymentFee);
      expect(query.offset, financePageSize);
      expect(query.eventId, isNull);

      final invalid = ledgerQueryFromUri('o', Uri.parse('/o/o/finance/ledger?type=unknown&page=0'));
      expect(invalid.type, isNull);
      expect(invalid.offset, 0);
    });

    test('retraits et moyens de retrait', () {
      expect(Routes.organizerFinanceWithdrawals('o', page: 2), '/o/o/finance/withdrawals?page=2');
      expect(withdrawalsQueryFromUri('o', Uri.parse('/o/o/finance/withdrawals?page=2')).offset, financePageSize);
      expect(Routes.organizerFinancePayoutMethods('o'), '/o/o/finance/payout-methods');
    });
  });

  group('Numéro Mobile Money', () {
    test('formes acceptées', () {
      for (final input in ['07 01 02 03 04', '0701020304', '+225 07 01 02 03 04', '00225 0701020304', '2250701020304']) {
        expect(normalizeCiMobile(input), '+2250701020304', reason: input);
      }
    });

    test('formes refusées', () {
      for (final input in ['', '0701', '07010203045', '+33 6 12 34 56 78', 'abc']) {
        expect(normalizeCiMobile(input), isNull, reason: input);
      }
    });
  });

  test('export CSV du grand livre', () {
    LedgerEntryItem entry(LedgerEntryType type, int amount, String description) => LedgerEntryItem(
      id: 'l',
      type: type,
      amount: amount,
      description: description,
      createdAt: DateTime.utc(2026, 12, 11, 12, 5),
    );
    final lines = ledgerCsv([
      entry(LedgerEntryType.sale, 10000, 'Vente — commande CMD-2026-ABC123'),
      entry(LedgerEntryType.commission, -500, 'Commission; PLAN SHAP'),
    ]).split('\r\n');
    expect(lines, [
      'Date;Type;Libellé;Montant (FCFA)',
      '11/12/2026 12:05;Vente;Vente — commande CMD-2026-ABC123;10000',
      '11/12/2026 12:05;Commission PLAN SHAP;"Commission; PLAN SHAP";-500',
    ]);
  });
}