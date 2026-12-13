import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/admin/application/admin_supervision.dart';

AuditLogEntry _entry(String action) => AuditLogEntry.fromJson({
  'id': 'a',
  'actor_name': 'Admin',
  'action': action,
  'resource': 'spaces',
  'outcome': 'success',
  'created_at': '2026-12-13T10:00:00Z',
});

void main() {
  group('Commandes dans l’adresse', () {
    AdminOrdersQuery read(String location) => adminOrdersQueryFromUri(Uri.parse(location));

    test('sans filtre : toutes', () {
      expect(read('/admin/orders'), (status: null, eventId: null, reference: null, refundRequired: false, offset: 0));
      expect(adminOrdersLocation(read('/admin/orders')), '/admin/orders');
    });

    test('référence en majuscules, statut, événement, à rembourser, page', () {
      expect(
        read('/admin/orders?reference=%20psh-ab12%20&status=paid&event=e-1&refund=1&page=2'),
        (status: OrderStatus.paid, eventId: 'e-1', reference: 'PSH-AB12', refundRequired: true, offset: adminPageSize),
      );
      expect(read('/admin/orders?status=unknown&refund=oui'), (
        status: null,
        eventId: null,
        reference: null,
        refundRequired: false,
        offset: 0,
      ));
    });

    test('allers-retours', () {
      for (final query in <AdminOrdersQuery>[
        (status: OrderStatus.refunded, eventId: null, reference: null, refundRequired: false, offset: 0),
        (status: null, eventId: 'e-1', reference: 'PSH-1', refundRequired: true, offset: 0),
      ]) {
        expect(read(adminOrdersLocation(query)), query);
      }
    });
  });

  group('Paiements dans l’adresse', () {
    AdminPaymentsQuery read(String location) => adminPaymentsQueryFromUri(Uri.parse(location));

    test('filtres et valeurs inconnues', () {
      expect(read('/admin/payments'), (status: null, provider: null, orderReference: null, offset: 0));
      expect(
        read('/admin/payments?status=failed&provider=MOCK&reference=psh-1'),
        (status: PaymentStatus.failed, provider: 'mock', orderReference: 'PSH-1', offset: 0),
      );
      expect(read('/admin/payments?status=chargeback').status, isNull);
    });

    test('aller-retour', () {
      const query = (status: PaymentStatus.succeeded, provider: 'mock', orderReference: 'PSH-9', offset: 0);
      expect(read(adminPaymentsLocation(query)), query);
    });
  });

  group('Journal dans l’adresse', () {
    AdminAuditQuery read(String location) => adminAuditQueryFromUri(Uri.parse(location));

    test('sans filtre', () {
      expect(read('/admin/audit'), (
        actorId: null,
        resource: null,
        targetId: null,
        success: null,
        from: null,
        to: null,
        offset: 0,
      ));
    });

    test('domaine, résultat, période, acteur, cible', () {
      final query = read('/admin/audit?resource=finance&outcome=failure&from=2026-12-01&to=2026-12-13&actor=u&target=t');
      expect(query.resource, 'finance');
      expect(query.success, isFalse);
      expect((query.from, query.to), (DateTime(2026, 12, 1), DateTime(2026, 12, 13)));
      expect((query.actorId, query.targetId), ('u', 't'));
      expect(read(adminAuditLocation(query)), query);
    });

    test('valeurs invalides ignorées, période inversée remise dans l’ordre', () {
      final query = read('/admin/audit?resource=billing&outcome=peut-etre&from=2026-02-31&to=hier');
      expect((query.resource, query.success, query.from, query.to), (null, null, null, null));
      final swapped = read('/admin/audit?from=2026-12-13&to=2026-12-01');
      expect((swapped.from, swapped.to), (DateTime(2026, 12, 1), DateTime(2026, 12, 13)));
    });

    test('liens depuis une fiche', () {
      expect(auditOfTarget('t-1'), '/admin/audit?target=t-1');
      expect(auditOfActor('u-1'), '/admin/audit?actor=u-1');
    });
  });

  test('libellés des actions, repli sur le chemin brut', () {
    expect(auditActionLabel(_entry('POST /admin/spaces/{space_id}/publish')), 'Publication d’un lieu');
    expect(auditActionLabel(_entry('PUT /api/v1/admin/users/{user_id}/status')), 'Statut d’un compte');
    expect(auditActionLabel(_entry('POST /admin/inconnu')), isNull);
    expect(auditResourceLabel('finance'), 'Finance');
    expect(auditResourceLabel('autre'), 'autre');
  });
}