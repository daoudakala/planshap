import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('FinanceBalance : lecture des soldes', () {
    final balance = FinanceBalance.fromJson({
      'gross_sales': 100000,
      'commission': 5000,
      'payment_fees': 2000,
      'refunds': 0,
      'adjustments': 0,
      'net_earned': 93000,
      'pending': 0,
      'available': 88000,
      'withdrawn': 0,
      'withdrawals_in_progress': 5000,
      'currency': 'XOF',
      'funds_hold_hours': 48,
    });
    expect(balance.netEarned, 93000);
    expect(balance.available, 88000);
    expect(balance.withdrawalsInProgress, 5000);
    expect(balance.fundsHoldHours, 48);
  });

  test('EventFinance : bilan d’un événement', () {
    final finance = EventFinance.fromJson({
      'event_id': 'evt-1',
      'title': 'Nuit du Zouglou',
      'starts_at': '2026-12-20T20:00:00Z',
      'ends_at': '2026-12-21T01:00:00Z',
      'tickets_sold': 12,
      'gross_sales': 60000,
      'commission': 3000,
      'payment_fees': 1200,
      'refunds': 0,
      'net': 55800,
      'funds_available_at': '2026-12-23T01:00:00Z',
      'is_available': false,
    });
    expect(finance.ticketsSold, 12);
    expect(finance.fundsAvailableAt, DateTime.utc(2026, 12, 23, 1));
    expect(finance.isAvailable, isFalse);
  });

  test('LedgerEntryItem : sens du montant et type inconnu', () {
    Map<String, dynamic> entry(String type, int amount) => {
      'id': 'l-1',
      'type': type,
      'amount': amount,
      'description': 'Vente — commande CMD-2026-ABC123',
      'event_id': 'evt-1',
      'order_id': 'ord-1',
      'withdrawal_id': null,
      'created_at': '2026-12-11T12:00:00Z',
    };
    final sale = LedgerEntryItem.fromJson(entry('sale', 10000));
    expect(sale.type, LedgerEntryType.sale);
    expect(sale.isCredit, isTrue);
    final fee = LedgerEntryItem.fromJson(entry('payment_fee', -200));
    expect(fee.type, LedgerEntryType.paymentFee);
    expect(fee.isCredit, isFalse);
    expect(LedgerEntryItem.fromJson(entry('bonus', 1)).type, LedgerEntryType.unknown);
  });

  test('PayoutMethod : masqué, utilisable seulement vérifié', () {
    Map<String, dynamic> method(String status) => {
      'id': 'pm-1',
      'type': 'mobile_money',
      'provider_name': 'Wave',
      'account_holder': 'Awa Koné',
      'masked_details': '+22507 •• •• 03 04',
      'status': status,
      'is_default': true,
      'verified_at': null,
      'created_at': '2026-12-11T12:00:00Z',
    };
    final pending = PayoutMethod.fromJson(method('pending_verification'));
    expect(pending.type, PayoutMethodType.mobileMoney);
    expect(pending.status, PayoutMethodStatus.pendingVerification);
    expect(pending.isUsable, isFalse);
    expect(pending.label, 'Wave · +22507 •• •• 03 04');
    expect(PayoutMethod.fromJson(method('verified')).isUsable, isTrue);
  });

  test('PayoutMethodInput : seules les coordonnées du type choisi', () {
    final mobile = const PayoutMethodInput(
      type: PayoutMethodType.mobileMoney,
      providerName: ' Wave ',
      accountHolder: 'Awa Koné',
      phone: '+2250701020304',
      accountNumber: 'CI93123',
      isDefault: true,
    ).toJson();
    expect(mobile['type'], 'mobile_money');
    expect(mobile['provider_name'], 'Wave');
    expect(mobile['phone'], '+2250701020304');
    expect(mobile['account_number'], isNull);

    final bank = const PayoutMethodInput(
      type: PayoutMethodType.bankTransfer,
      providerName: 'SGCI',
      accountHolder: 'Awa Koné',
      phone: '+2250701020304',
      accountNumber: 'CI93 1234 5678 9012',
    ).toJson();
    expect(bank['phone'], isNull);
    expect(bank['account_number'], 'CI93 1234 5678 9012');
  });

  test('Withdrawal : copie masquée, statuts', () {
    final withdrawal = Withdrawal.fromJson({
      'id': 'w-1',
      'reference': 'RET-2026-ABC123',
      'amount': 5000,
      'status': 'pending',
      'payout_method': {
        'type': 'mobile_money',
        'provider_name': 'Wave',
        'account_holder': 'Awa Koné',
        'masked_details': '+22507 •• •• 03 04',
      },
      'external_reference': null,
      'failure_reason': null,
      'note': null,
      'created_at': '2026-12-11T12:00:00Z',
      'processing_at': null,
      'completed_at': null,
      'closed_at': null,
    });
    expect(withdrawal.status.canCancel, isTrue);
    expect(withdrawal.status.isOpen, isTrue);
    expect(withdrawal.payoutMethod.label, 'Wave · +22507 •• •• 03 04');
    expect(WithdrawalStatus.processing.canCancel, isFalse);
    expect(WithdrawalStatus.completed.isOpen, isFalse);
  });

  test('WithdrawalInput : note vide envoyée à null', () {
    final json = const WithdrawalInput(amount: 5000, payoutMethodId: 'pm-1', note: '  ').toJson();
    expect(json, {'amount': 5000, 'payout_method_id': 'pm-1', 'note': null});
  });
}