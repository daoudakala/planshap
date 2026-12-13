import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('paiement admin : refus du prestataire, statut inconnu', () {
    final payment = PaymentAdmin.fromJson({
      'id': 'p-1',
      'order_id': 'o-1',
      'order_reference': 'PSH-ABC123',
      'provider': 'mock',
      'external_reference': 'MOCK-42',
      'amount': 15000,
      'fee_amount': 300,
      'currency': 'XOF',
      'method': 'mobile_money',
      'status': 'failed',
      'failure_reason': 'Solde insuffisant',
      'created_at': '2026-12-13T10:00:00Z',
      'completed_at': null,
    });
    expect(payment.status, PaymentStatus.failed);
    expect((payment.amount, payment.feeAmount, payment.failureReason), (15000, 300, 'Solde insuffisant'));
    expect(PaymentAdmin.fromJson({
      'id': 'p-2',
      'order_id': 'o-1',
      'order_reference': 'PSH-ABC123',
      'provider': 'mock',
      'amount': 15000,
      'status': 'chargeback',
      'created_at': '2026-12-13T10:00:00Z',
    }).status, PaymentStatus.unknown);
  });

  test('entrée du journal : action, chemin, résultat', () {
    final entry = AuditLogEntry.fromJson({
      'id': 'a-1',
      'actor_id': 'u-1',
      'actor_name': 'Admin',
      'actor_roles': ['user', 'admin'],
      'action': 'PUT /api/v1/admin/users/{user_id}/status',
      'resource': 'users',
      'target_id': 'u-2',
      'path_params': {'user_id': 'u-2'},
      'payload': {'status': 'suspended', 'reason': 'Fraude'},
      'outcome': 'success',
      'error_code': null,
      'ip_address': '127.0.0.1',
      'user_agent': 'Firefox',
      'created_at': '2026-12-13T10:00:00Z',
    });
    expect(entry.isSuccess, isTrue);
    expect(entry.method, 'PUT');
    expect(entry.path, '/admin/users/{user_id}/status');
    expect(entry.payload?['reason'], 'Fraude');
  });

  test('entrée refusée sans acteur ni contenu', () {
    final entry = AuditLogEntry.fromJson({
      'id': 'a-2',
      'actor_id': null,
      'actor_name': 'Anonyme',
      'actor_roles': <String>[],
      'action': 'POST /admin/spaces/{space_id}/publish',
      'resource': 'spaces',
      'target_id': null,
      'path_params': <String, dynamic>{},
      'payload': null,
      'outcome': 'failure',
      'error_code': 'insufficient_role',
      'created_at': '2026-12-13T10:00:00Z',
    });
    expect((entry.isSuccess, entry.errorCode, entry.payload), (false, 'insufficient_role', null));
    expect(entry.path, '/admin/spaces/{space_id}/publish');
  });

  test('jour envoyé au backend', () {
    expect(isoDay(DateTime(2026, 3, 7)), '2026-03-07');
  });
}