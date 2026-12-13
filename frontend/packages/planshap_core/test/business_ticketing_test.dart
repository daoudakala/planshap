import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic> typeJson({int sold = 0, int reserved = 0, int price = 5000, bool active = true, int quantity = 100}) => {
  'id': 'tt-1',
  'event_id': 'evt-1',
  'name': 'VIP',
  'description': null,
  'price': price,
  'quantity': quantity,
  'sold_count': sold,
  'reserved_count': reserved,
  'available': quantity - sold - reserved,
  'availability': 'available',
  'sales_start_at': null,
  'sales_end_at': '2026-12-20T18:00:00Z',
  'max_per_order': 4,
  'requires_attendee_name': true,
  'sort_order': 1,
  'is_active': active,
  'created_at': '2026-12-11T10:00:00Z',
};

void main() {
  group('TicketTypeBusiness', () {
    test('lecture et indices', () {
      final type = TicketTypeBusiness.fromJson(typeJson(sold: 3, reserved: 2));
      expect(type.name, 'VIP');
      expect(type.available, 95);
      expect(type.availability, TicketAvailability.available);
      expect(type.isPriceLocked, isTrue);
      expect(type.minQuantity, 5);
      expect(type.isFree, isFalse);
      expect(TicketTypeBusiness.fromJson(typeJson()).isPriceLocked, isFalse);
      expect(TicketTypeBusiness.fromJson(typeJson(price: 0)).isFree, isTrue);
    });

    test('disponibilité inconnue : valeur de repli', () {
      final json = typeJson()..['availability'] = 'paused';
      expect(TicketTypeBusiness.fromJson(json).availability, TicketAvailability.unknown);
    });

    test('places attribuées : catégories actives seulement', () {
      final types = [
        TicketTypeBusiness.fromJson(typeJson(quantity: 100)),
        TicketTypeBusiness.fromJson(typeJson(quantity: 50, active: false)),
        TicketTypeBusiness.fromJson(typeJson(quantity: 30)),
      ];
      expect(allocatedQuantity(types), 130);
    });
  });

  group('TicketTypeInput', () {
    test('aller-retour depuis la catégorie', () {
      final json = TicketTypeInput.fromBusiness(TicketTypeBusiness.fromJson(typeJson())).toJson();
      expect(json['name'], 'VIP');
      expect(json['price'], 5000);
      expect(json['quantity'], 100);
      expect(json['sales_start_at'], isNull);
      expect(json['sales_end_at'], '2026-12-20T18:00:00.000Z');
      expect(json['max_per_order'], 4);
      expect(json['requires_attendee_name'], isTrue);
    });

    test('textes nettoyés, fenêtre vide envoyée à null', () {
      final json = const TicketTypeInput(name: '  Standard ', price: 0, quantity: 10, description: '  ').toJson();
      expect(json['name'], 'Standard');
      expect(json['description'], isNull);
      expect(json.containsKey('sales_end_at'), isTrue);
      expect(json['sales_end_at'], isNull);
    });
  });

  test('TicketOrderBusiness : commande, acheteur et décomposition', () {
    final order = TicketOrderBusiness.fromJson({
      'id': 'ord-1',
      'reference': 'CMD-2026-ABC123',
      'status': 'paid',
      'event': {
        'id': 'evt-1',
        'slug': 'nuit',
        'title': 'Nuit',
        'cover_url': null,
        'starts_at': '2026-12-20T20:00:00Z',
        'ends_at': '2026-12-21T01:00:00Z',
        'venue_name': 'Espace Ficgayo',
      },
      'items': [
        {
          'ticket_type_id': 'tt-1',
          'ticket_type_name': 'VIP',
          'quantity': 2,
          'unit_price': 5000,
          'line_total': 10000,
          'attendee_names': ['Awa', 'Koffi'],
        },
      ],
      'subtotal': 10000,
      'currency': 'XOF',
      'is_free': false,
      'expires_at': null,
      'paid_at': '2026-12-11T12:00:00Z',
      'created_at': '2026-12-11T11:55:00Z',
      'buyer_name': 'Awa Koné',
      'buyer_phone': '+2250700001111',
      'buyer_email': null,
      'commission_amount': 500,
      'payment_fee_amount': 200,
      'net_amount': 9300,
    });
    expect(order.id, 'ord-1');
    expect(order.order.status, OrderStatus.paid);
    expect(order.order.ticketCount, 2);
    expect(order.order.items.single.attendeeNames, ['Awa', 'Koffi']);
    expect(order.buyerName, 'Awa Koné');
    expect(order.commissionAmount + order.paymentFeeAmount + order.netAmount, order.order.subtotal);
  });

  test('TicketBusiness : billet émis', () {
    final ticket = TicketBusiness.fromJson({
      'id': 't-1',
      'code': 'PSH-2026-X7A93K',
      'status': 'used',
      'ticket_type_name': 'VIP',
      'price': 5000,
      'attendee_name': 'Awa',
      'buyer_name': 'Awa Koné',
      'order_reference': 'CMD-2026-ABC123',
      'used_at': '2026-12-20T21:10:00Z',
      'created_at': '2026-12-11T12:00:00Z',
    });
    expect(ticket.status, TicketStatus.used);
    expect(ticket.usedAt, DateTime.utc(2026, 12, 20, 21, 10));
  });
}