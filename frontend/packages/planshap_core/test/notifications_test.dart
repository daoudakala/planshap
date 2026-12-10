import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

UserNotification _notification(Map<String, dynamic> data, {String type = 'ticket_purchased'}) =>
    UserNotification.fromJson({
      'id': 'n1',
      'type': type,
      'title': 'Vos billets sont prêts',
      'body': 'Concert démo · 2 billets',
      'image_url': null,
      'data': data,
      'is_read': false,
      'created_at': '2026-12-10T17:00:00Z',
    });

void main() {
  test('lit NotificationOut', () {
    final n = _notification({'screen': 'tickets', 'order_id': 'o1', 'event_id': 'e1'});
    expect(n.type, NotificationType.ticketPurchased);
    expect(n.type.group, NotificationGroup.transactional);
    expect(n.isRead, isFalse);
    expect(n.createdAt, DateTime.utc(2026, 12, 10, 17));
    expect(n.target, isA<TicketsTarget>());
  });

  test('type inconnu toléré', () {
    expect(_notification({}, type: 'withdrawal_paid').type, NotificationType.unknown);
  });

  group('NotificationTarget.fromData', () {
    test('événement et lieu (slug requis)', () {
      expect((NotificationTarget.fromData({'screen': 'event', 'slug': 'concert'}) as EventTarget).slug, 'concert');
      expect((NotificationTarget.fromData({'screen': 'space', 'slug': 'maquis'}) as SpaceTarget).slug, 'maquis');
      expect(NotificationTarget.fromData({'screen': 'event'}), isA<NoTarget>());
    });

    test('commandes', () {
      expect((NotificationTarget.fromData({'screen': 'orders', 'order_id': 'o9'}) as OrderTarget).orderId, 'o9');
      expect(NotificationTarget.fromData({'screen': 'orders'}), isA<OrdersTarget>());
    });

    test('espace pro et inconnu', () {
      expect(NotificationTarget.fromData({'screen': 'business_event', 'event_id': 'e1'}), isA<BusinessTarget>());
      expect(NotificationTarget.fromData({'screen': 'ailleurs'}), isA<NoTarget>());
      expect(NotificationTarget.fromData({}), isA<NoTarget>());
    });
  });

  test('préférences : PATCH partiel', () {
    expect(const NotificationPreferencesChange(promotions: false).toJson(), {'promotions': false});
    expect(const NotificationPreferencesChange().toJson(), isEmpty);
    final prefs = NotificationPreferences.fromJson({
      'push_enabled': true,
      'new_events': false,
      'nearby_events': true,
      'event_reminders': true,
      'event_updates': true,
      'promotions': false,
      'new_spaces': true,
    });
    expect(prefs.newEvents, isFalse);
    expect(prefs.promotions, isFalse);
  });
}