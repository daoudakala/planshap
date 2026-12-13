import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/announcements/application/announcement_editor.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shared/date_time_field.dart';
import 'package:planshap_dashboard/shared/formatting.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('Filtres de la liste dans l’URL', () {
    test('sans paramètre : tout, page 1', () {
      final query = announcementsQueryFromUri(Uri.parse('/announcements'));
      expect(query, (spaceId: null, status: null, offset: 0));
      expect(pageOf(query), 1);
    });

    test('lieu, statut et page', () {
      final query = announcementsQueryFromUri(Uri.parse('/announcements?space=s1&status=withdrawn&page=3'));
      expect(query.spaceId, 's1');
      expect(query.status, AnnouncementStatus.withdrawn);
      expect(query.offset, 2 * myAnnouncementsPageSize);
      expect(pageOf(query), 3);
    });

    test('valeurs invalides ignorées', () {
      final query = announcementsQueryFromUri(Uri.parse('/announcements?space=&status=unknown&page=-2'));
      expect(query, (spaceId: null, status: null, offset: 0));
    });

    test('aller-retour avec Routes.announcementsWith', () {
      final location = Routes.announcementsWith(spaceId: 's1', status: 'published', page: 2);
      expect(location, '/announcements?space=s1&status=published&page=2');
      final query = announcementsQueryFromUri(Uri.parse(location));
      expect(query.status, AnnouncementStatus.published);
      expect(pageOf(query), 2);
      expect(Routes.announcementsWith(), '/announcements');
    });

    test('nouvelle annonce avec lieu présélectionné', () {
      expect(Routes.announcementNew(), '/announcements/new');
      expect(Routes.announcementNew(spaceId: 's1'), '/announcements/new?space=s1');
    });
  });

  group('Dates d’Abidjan', () {
    final start = DateTime.utc(2026, 12, 14, 20, 30);

    test('changer le jour garde l’heure, changer l’heure garde le jour', () {
      expect(withDate(start, DateTime(2026, 12, 20)), DateTime.utc(2026, 12, 20, 20, 30));
      expect(withTime(start, 2, 0), DateTime.utc(2026, 12, 14, 2));
    });

    test('période proposée : demain 18 h → 23 h', () {
      final period = defaultAnnouncementPeriod(DateTime.utc(2026, 12, 31, 23, 50));
      expect(period.start, DateTime.utc(2027, 1, 1, 18));
      expect(period.end, DateTime.utc(2027, 1, 1, 23));
    });

    test('affichage d’une période sur un ou plusieurs jours', () {
      expect(formatDateTime(start), '14 déc. 2026 · 20 h 30');
      expect(formatPeriod(DateTime.utc(2026, 12, 14, 18), DateTime.utc(2026, 12, 14, 23)), '14 déc. 2026 · 18 h – 23 h');
      expect(
        formatPeriod(DateTime.utc(2026, 12, 14, 20), DateTime.utc(2026, 12, 15, 2)),
        '14 déc. 2026 · 20 h → 15 déc. 2026 · 2 h',
      );
    });
  });
}