import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/events/application/event_editor.dart';
import 'package:planshap_dashboard/router/access.dart';

void main() {
  group('Filtres de la liste dans l’URL', () {
    test('sans paramètre : tous les statuts, page 1', () {
      final query = eventsQueryFromUri('org-1', Uri.parse('/o/org-1/events'));
      expect(query.organizerId, 'org-1');
      expect(query.status, isNull);
      expect(query.offset, 0);
    });

    test('statut et page lus', () {
      final query = eventsQueryFromUri('org-1', Uri.parse('/o/org-1/events?status=pending_review&page=3'));
      expect(query.status, EventStatus.pendingReview);
      expect(query.offset, 2 * myEventsPageSize);
    });

    test('valeurs invalides ignorées', () {
      final query = eventsQueryFromUri('org-1', Uri.parse('/o/org-1/events?status=unknown&page=-2'));
      expect(query.status, isNull);
      expect(query.offset, 0);
    });

    test('aller-retour avec organizerEventsWith', () {
      final location = Routes.organizerEventsWith('org-1', status: EventStatus.rejected.wire, page: 2);
      expect(location, '/o/org-1/events?status=rejected&page=2');
      final query = eventsQueryFromUri('org-1', Uri.parse(location));
      expect(query.status, EventStatus.rejected);
      expect(query.offset, myEventsPageSize);
      expect(Routes.organizerEventsWith('org-1'), '/o/org-1/events');
    });
  });

  test('créneau proposé : demain 20 h → 23 h, passage d’année compris', () {
    final period = defaultEventPeriod(DateTime.utc(2026, 12, 31, 15));
    expect(period.start, DateTime.utc(2027, 1, 1, 20));
    expect(period.end, DateTime.utc(2027, 1, 1, 23));
  });

  test('nouvel événement : adresse de création', () {
    expect(Routes.organizerEventNew('org-1'), '/o/org-1/events/new');
  });
}