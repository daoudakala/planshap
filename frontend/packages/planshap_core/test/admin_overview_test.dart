import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('AdminOverview : indicateurs, classements, série', () {
    final overview = AdminOverview.fromJson({
      'period_days': 7,
      'users_total': 1200,
      'users_new': 40,
      'users_active': 300,
      'organizers_total': 25,
      'organizers_selling': 9,
      'spaces_published': 180,
      'events_upcoming': 14,
      'cities_covered': 6,
      'tickets_sold': 520,
      'gross_sales': 2600000,
      'commissions': 130000,
      'successful_payments': 210,
      'withdrawals_completed': 900000,
      'withdrawals_pending': 3,
      'top_categories': [
        {'id': 'cat-1', 'label': 'Maquis', 'value': 800, 'secondary': 42},
      ],
      'top_spaces': [
        {'id': 'sp-1', 'label': 'Chez Ambroise', 'value': 120, 'secondary': null},
      ],
      'top_events': [
        {'id': 'evt-1', 'label': 'Nuit du Zouglou', 'value': 60, 'secondary': 750000},
      ],
      'popular_searches': [
        {'id': null, 'label': 'garba', 'value': 35},
      ],
      'daily': [
        {'day': '2026-12-11', 'signups': 0, 'tickets_sold': 0, 'revenue': 0},
        {'day': '2026-12-12', 'signups': 5, 'tickets_sold': 12, 'revenue': 60000},
      ],
    });

    expect(overview.periodDays, 7);
    expect((overview.organizersSelling, overview.organizersTotal), (9, 25));
    expect(overview.commissions, 130000);
    expect(overview.withdrawalsPending, 3);
    expect(overview.topCategories.single.secondary, 42);
    expect(overview.topSpaces.single.secondary, isNull);
    expect(overview.popularSearches.single.id, isNull);
    final last = overview.daily.last;
    expect((last.day.year, last.day.month, last.day.day), (2026, 12, 12));
    expect((last.signups, last.ticketsSold, last.revenue), (5, 12, 60000));
  });

  test('AdminOverview : classements et série absents → listes vides', () {
    final overview = AdminOverview.fromJson({'period_days': 30});
    expect(overview.usersTotal, 0);
    expect(overview.topEvents, isEmpty);
    expect(overview.daily, isEmpty);
  });

  test('AdminQueues : total du travail en attente', () {
    const queues = AdminQueues(eventsToReview: 2, spacesToReview: 1, openReports: 4, refundsRequired: 1);
    expect(queues.total, 8);
    expect(const AdminQueues().total, 0);
    expect(queues, const AdminQueues(eventsToReview: 2, spacesToReview: 1, openReports: 4, refundsRequired: 1));
  });
}