import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  Map<String, dynamic> json({
    String availability = 'available',
    int price = 5000,
  }) =>
      {
        'id': 'a1',
        'name': 'Standard',
        'description': null,
        'price': price,
        'availability': availability,
        'remaining': null,
        'max_per_order': 10,
        'requires_attendee_name': false,
        'sales_start_at': '2026-12-01T00:00:00Z',
        'sales_end_at': null,
      };

  test('lit TicketTypePublicOut', () {
    final t = TicketTypeSummary.fromJson(json());
    expect(t.name, 'Standard');
    expect(t.price, 5000);
    expect(t.availability, TicketAvailability.available);
    expect(t.maxPerOrder, 10);
    expect(t.salesStartAt, DateTime.utc(2026, 12, 1));
    expect(t.isFree, isFalse);
  });

  test('valeurs de disponibilité', () {
    expect(TicketTypeSummary.fromJson(json(availability: 'sold_out')).availability,
        TicketAvailability.soldOut);
    expect(TicketTypeSummary.fromJson(json(availability: 'not_started')).availability,
        TicketAvailability.notStarted);
    expect(TicketTypeSummary.fromJson(json(availability: 'nouvelle')).availability,
        TicketAvailability.unknown);
  });

  test('isOnSale', () {
    expect(TicketAvailability.available.isOnSale, isTrue);
    expect(TicketAvailability.low.isOnSale, isTrue);
    expect(TicketAvailability.soldOut.isOnSale, isFalse);
    expect(TicketAvailability.ended.isOnSale, isFalse);
  });

  test('lowestOnSalePrice ignore les billets hors vente', () {
    final types = [
      TicketTypeSummary.fromJson(json(price: 2000, availability: 'sold_out')),
      TicketTypeSummary.fromJson(json(price: 5000)),
      TicketTypeSummary.fromJson(json(price: 3000, availability: 'low')),
    ];
    expect(lowestOnSalePrice(types), 3000);
    expect(lowestOnSalePrice(const []), isNull);
  });
}