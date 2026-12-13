import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic> point(String day, {int views = 0, int visitors = 0, int tickets = 0, int revenue = 0}) => {
  'day': day,
  'views': views,
  'visitors': visitors,
  'tickets_sold': tickets,
  'revenue': revenue,
};

void main() {
  test('EventStats : période, totaux, catégories, série', () {
    final stats = EventStats.fromJson({
      'event_id': 'evt-1',
      'title': 'Nuit du Zouglou',
      'status': 'published',
      'period_days': 7,
      'views': 30,
      'visitors': 20,
      'paid_orders': 4,
      'tickets_sold': 6,
      'revenue': 30000,
      'conversion_rate': 20.0,
      'total_tickets_sold': 10,
      'total_revenue': 50000,
      'capacity': 800,
      'by_ticket_type': [
        {
          'ticket_type_id': 'tt-1',
          'name': 'VIP',
          'price': 5000,
          'quantity': 100,
          'sold': 10,
          'revenue': 50000,
          'fill_rate': 10.0,
        },
      ],
      'daily': [point('2026-12-10'), point('2026-12-11', views: 30, visitors: 20, tickets: 6, revenue: 30000)],
    });
    expect(stats.status, EventStatus.published);
    expect(stats.conversionRate, 20.0);
    expect(stats.byTicketType.single.fillRate, 10.0);
    expect(stats.daily, hasLength(2));
    final last = stats.daily.last;
    expect((last.day.year, last.day.month, last.day.day), (2026, 12, 11));
    expect(last.ticketsSold, 6);
  });

  test('EventStats : conversion absente sans visiteur', () {
    final stats = EventStats.fromJson({
      'event_id': 'evt-1',
      'title': 'Nuit',
      'status': 'draft',
      'period_days': 30,
      'views': 0,
      'visitors': 0,
      'paid_orders': 0,
      'tickets_sold': 0,
      'revenue': 0,
      'conversion_rate': null,
      'total_tickets_sold': 0,
      'total_revenue': 0,
      'capacity': null,
      'by_ticket_type': <Object>[],
      'daily': <Object>[],
    });
    expect(stats.conversionRate, isNull);
    expect(stats.capacity, isNull);
  });

  test('SpaceStats : lecture', () {
    final stats = SpaceStats.fromJson({
      'space_id': 'space-1',
      'name': 'Maquis du Port',
      'period_days': 30,
      'views': 12,
      'visitors': 9,
      'favorites': 3,
      'rating_avg': 4.3,
      'rating_count': 18,
      'new_reviews': 2,
      'announcement_views': 40,
      'daily': [point('2026-12-11', views: 12, visitors: 9)],
    });
    expect(stats.ratingAvg, 4.3);
    expect(stats.announcementViews, 40);
  });

  test('OrganizerDashboard : solde imbriqué et remplissage des prochains événements', () {
    final dashboard = OrganizerDashboard.fromJson({
      'organizer_id': 'org-1',
      'period_days': 30,
      'active_events': 2,
      'upcoming_events': [
        {
          'id': 'evt-1',
          'title': 'Nuit',
          'starts_at': '2026-12-20T20:00:00Z',
          'status': 'published',
          'tickets_sold': 200,
          'capacity': 800,
        },
        {
          'id': 'evt-2',
          'title': 'Brouillon',
          'starts_at': '2026-12-27T20:00:00Z',
          'status': 'draft',
          'tickets_sold': 0,
          'capacity': null,
        },
      ],
      'total_tickets_sold': 250,
      'views': 100,
      'visitors': 70,
      'paid_orders': 7,
      'tickets_sold': 12,
      'revenue': 60000,
      'conversion_rate': 10.0,
      'balance': {
        'gross_sales': 60000,
        'commission': 3000,
        'payment_fees': 1200,
        'refunds': 0,
        'adjustments': 0,
        'net_earned': 55800,
        'pending': 55800,
        'available': 0,
        'withdrawn': 0,
        'withdrawals_in_progress': 0,
        'currency': 'XOF',
        'funds_hold_hours': 48,
      },
      'daily': <Object>[],
    });
    expect(dashboard.balance.pending, 55800);
    expect(dashboard.upcomingEvents.first.fillRatio, 0.25);
    expect(dashboard.upcomingEvents.last.fillRatio, isNull);
    expect(dashboard.upcomingEvents.last.status, EventStatus.draft);
  });

  test('périodes proposées dans les limites du backend', () {
    expect(statsPeriods, contains(defaultStatsDays));
    expect(statsPeriods.every((days) => days >= 1 && days <= 365), isTrue);
  });
}