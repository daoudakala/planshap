import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('WithdrawalAdmin : retrait + coordonnées complètes', () {
    final item = WithdrawalAdmin.fromJson({
      'id': 'w-1',
      'reference': 'RET-2026-ABC123',
      'amount': 50000,
      'status': 'pending',
      'payout_method': {'type': 'mobile_money', 'provider_name': 'Wave', 'account_holder': 'Awa', 'masked_details': '+22507 •• 04'},
      'external_reference': null,
      'failure_reason': null,
      'note': 'Avance artistes',
      'created_at': '2026-12-12T10:00:00Z',
      'organizer_id': 'org-1',
      'organizer_name': 'Zouglou Prod',
      'payout_details': {
        'payout_method_id': 'pm-1',
        'type': 'mobile_money',
        'provider_name': 'Wave',
        'account_holder': 'Awa',
        'phone': '+2250701020304',
        'account_number': null,
        'masked': '+22507 •• 04',
      },
      'requested_by_name': 'Awa Kone',
    });
    expect(item.id, 'w-1');
    expect(item.withdrawal.status, WithdrawalStatus.pending);
    expect(item.payoutDetails.destination, '+2250701020304');
    expect((item.organizerName, item.requestedByName), ('Zouglou Prod', 'Awa Kone'));
  });

  test('PayoutMethodAdmin : moyen + numéro complet', () {
    final method = PayoutMethodAdmin.fromJson({
      'id': 'pm-1',
      'type': 'bank_transfer',
      'provider_name': 'SGCI',
      'account_holder': 'Zouglou Prod SARL',
      'masked_details': '•••• 9012',
      'status': 'pending_verification',
      'is_default': true,
      'verified_at': null,
      'created_at': '2026-12-12T10:00:00Z',
      'organizer_id': 'org-1',
      'organizer_name': 'Zouglou Prod',
      'phone': null,
      'account_number': 'CI93CI0080111301134291200589012',
    });
    expect(method.method.status, PayoutMethodStatus.pendingVerification);
    expect(method.destination, 'CI93CI0080111301134291200589012');
  });

  test('CommissionRule : taux en texte, portée, noms des cibles', () {
    final rule = CommissionRule.fromJson({
      'id': 'r-1',
      'scope': 'event',
      'organizer_id': null,
      'event_id': 'evt-1',
      'percent': '7.50',
      'fixed_per_ticket': 100,
      'valid_from': null,
      'valid_until': null,
      'is_active': true,
      'label': null,
      'created_at': '2026-12-12T10:00:00Z',
      'organizer_name': 'Zouglou Prod',
      'event_title': 'Nuit du Zouglou',
    });
    expect(rule.scope, CommissionScope.event);
    expect(rule.percentLabel, '7,5 %');
    expect(rule.eventTitle, 'Nuit du Zouglou');
    expect(CommissionRule.fromJson({...rule.toJson(), 'percent': 5, 'scope': 'global'}).percentLabel, '5 %');
    expect(CommissionRule.fromJson({...rule.toJson(), 'scope': 'region'}).scope, CommissionScope.unknown);
  });

  test('CommissionRuleInput : virgule, libellé vide, cible', () {
    final json = const CommissionRuleInput(percent: ' 7,5 ', organizerId: 'org-1', label: '  ').toJson();
    expect(json['percent'], '7.5');
    expect(json['organizer_id'], 'org-1');
    expect(json['event_id'], isNull);
    expect(json['label'], isNull);
  });

  test('Remboursements', () {
    final one = RefundResult.fromJson({
      'order_id': 'o-1',
      'order_reference': 'CMD-2026-XYZ',
      'refunded_amount': 10000,
      'tickets_refunded': 2,
      'provider_reference': 'MANUEL',
    });
    expect((one.refundedAmount, one.ticketsRefunded, one.providerReference), (10000, 2, 'MANUEL'));
    final all = EventRefundResult.fromJson({
      'event_id': 'evt-1',
      'orders_refunded': 3,
      'total_refunded': 150000,
      'failures': ['CMD-2026-AAA'],
    });
    expect(all.failures, ['CMD-2026-AAA']);
  });
}