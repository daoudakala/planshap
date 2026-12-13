import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shared/stats_widgets.dart';

void main() {
  group('Période dans l’URL', () {
    test('valeurs proposées lues, autres ramenées à la période par défaut', () {
      expect(statsDaysFromUri(Uri.parse('/o/org?days=90')), 90);
      expect(statsDaysFromUri(Uri.parse('/o/org?days=365')), 365);
      expect(statsDaysFromUri(Uri.parse('/o/org')), defaultStatsDays);
      expect(statsDaysFromUri(Uri.parse('/o/org?days=45')), defaultStatsDays);
      expect(statsDaysFromUri(Uri.parse('/o/org?days=abc')), defaultStatsDays);
    });

    test('adresse : période par défaut omise', () {
      expect(withStatsDays('/o/org', defaultStatsDays), '/o/org');
      expect(withStatsDays('/o/org', 7), '/o/org?days=7');
      expect(withStatsDays(Routes.organizerEventStats('org', 'evt'), 90), '/o/org/events/evt/stats?days=90');
      expect(withStatsDays(Routes.spaceStats('sp'), 365), '/spaces/sp/stats?days=365');
    });
  });

  group('Mise en forme', () {
    test('libellés de période', () {
      expect(statsPeriodLabel(7), '7 jours');
      expect(statsPeriodLabel(365), '1 an');
    });

    test('pourcentages', () {
      expect(formatPercent(12.5), '12,5 %');
      expect(formatPercent(50.0), '50 %');
      expect(formatPercent(100.0), '100 %');
      expect(formatPercent(null), '—');
    });

    test('jour d’un point de série, sans conversion de fuseau', () {
      expect(dayLabel(DateTime(2026, 12, 1)), '01/12');
      expect(dayLabel(DateTime.parse('2026-01-09')), '09/01');
    });

    test('étiquettes des jours : aujourd’hui toujours, jamais deux voisines', () {
      final shown30 = [for (var i = 0; i < 30; i++) if (showDayLabel(i, 30)) i];
      expect(shown30.last, 29);
      expect(shown30.length, lessThanOrEqualTo(8));
      for (var k = 1; k < shown30.length; k++) {
        expect(shown30[k] - shown30[k - 1], 4);
      }
      expect([for (var i = 0; i < 7; i++) if (showDayLabel(i, 7)) i], [0, 1, 2, 3, 4, 5, 6]);
      expect(showDayLabel(30, 30), isFalse);
    });

    test('au plus ~8 étiquettes sur l’axe des jours', () {
      expect(dayLabelInterval(7), 1);
      expect(dayLabelInterval(30), 4);
      expect(dayLabelInterval(365), 46);
    });
  });
}