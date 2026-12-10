import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

const _event = {
  'id': 'e1',
  'slug': 'concert-demo',
  'title': 'Concert démo',
  'cover_url': null,
  'starts_at': '2026-12-20T20:00:00Z',
  'ends_at': '2026-12-20T23:59:00Z',
  'venue_name': 'Palais de la Culture',
};

void main() {
  test('OrderItemRequest : attendee_names seulement si fournis', () {
    expect(const OrderItemRequest(ticketTypeId: 't1', quantity: 2).toJson(), {
      'ticket_type_id': 't1',
      'quantity': 2,
    });
    expect(const OrderItemRequest(ticketTypeId: 't1', quantity: 1, attendeeNames: ['Awa']).toJson()['attendee_names'], [
      'Awa',
    ]);
  });

  test('lit OrderOut (en attente, payante)', () {
    final order = TicketOrder.fromJson({
      'id': 'o1',
      'reference': 'CMD-2026-0001',
      'status': 'pending',
      'event': _event,
      'items': [
        {
          'ticket_type_id': 't1',
          'ticket_type_name': 'Standard',
          'quantity': 2,
          'unit_price': 5000,
          'line_total': 10000,
          'attendee_names': null,
        },
      ],
      'subtotal': 10000,
      'currency': 'XOF',
      'is_free': false,
      'expires_at': '2026-12-09T23:20:00Z',
      'paid_at': null,
      'created_at': '2026-12-09T23:05:00Z',
    });
    expect(order.isPending, isTrue);
    expect(order.ticketCount, 2);
    expect(order.expiresAt, DateTime.utc(2026, 12, 9, 23, 20));
    expect(order.event.venueName, 'Palais de la Culture');
  });

  test('PaymentState : statut final ou remboursement', () {
    PaymentState state(String status, {bool refund = false}) => PaymentState.fromJson({
      'order_id': 'o1',
      'order_reference': 'CMD-1',
      'order_status': status,
      'payment_status': 'initiated',
      'failure_reason': null,
      'refund_required': refund,
    });
    expect(state('pending').isSettled, isFalse);
    expect(state('paid').isSettled, isTrue);
    expect(state('pending', refund: true).isSettled, isTrue);
    expect(state('nouveau').orderStatus, OrderStatus.unknown);
  });

  test('Ticket : QR seulement si valide, aller-retour JSON pour le cache', () {
    final json = {
      'id': 'k1',
      'code': 'PSH-2026-X7A93K',
      'status': 'valid',
      'ticket_type_name': 'VIP',
      'price': 15000,
      'attendee_name': 'Awa Koné',
      'event': {..._event, 'address': null, 'city_name': 'Abidjan', 'commune_name': 'Plateau'},
      'order_reference': 'CMD-1',
      'qr_token': 'signed.token',
      'used_at': null,
      'created_at': '2026-12-09T23:05:00Z',
    };
    final ticket = Ticket.fromJson(json);
    expect(ticket.canShowQr, isTrue);
    expect(ticket.event.locationLabel, 'Plateau, Abidjan');

    final cached = Ticket.fromJson(jsonDecode(jsonEncode(ticket.toJson())) as Map<String, dynamic>);
    expect(cached, ticket);

    expect(Ticket.fromJson({...json, 'status': 'used', 'qr_token': null}).canShowQr, isFalse);
  });

  test('maxSelectable : min(max_per_order, remaining, 50), 0 hors vente', () {
    TicketTypeSummary type({int max = 10, int? remaining, String availability = 'available'}) =>
        TicketTypeSummary.fromJson({
          'id': 't',
          'name': 'Std',
          'price': 1000,
          'availability': availability,
          'remaining': remaining,
          'max_per_order': max,
          'requires_attendee_name': false,
        });
    expect(type().maxSelectable, 10);
    expect(type(remaining: 3, availability: 'low').maxSelectable, 3);
    expect(type(max: 80).maxSelectable, 50);
    expect(type(availability: 'sold_out').maxSelectable, 0);
  });
}