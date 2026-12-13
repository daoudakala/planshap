import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/admin/presentation/admin_overview_screen.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shared/stats_widgets.dart';

void main() {
  group('Files de travail', () {
    test('six files, dans l’ordre de priorité, avec leur total', () {
      const queues = AdminQueues(
        eventsToReview: 3,
        spacesToReview: 1,
        pendingWithdrawals: 2,
        payoutMethodsToVerify: 4,
        refundsRequired: 1,
        openReports: 5,
      );
      final items = adminQueueItems(queues);
      expect(items.map((i) => i.count), [3, 1, 2, 4, 1, 5]);
      expect(items.first.label, '\u00C9v\u00E9nements \u00E0 valider');
      expect(items.last.label, 'Avis signal\u00E9s');
      expect(items.fold(0, (sum, i) => sum + i.count), queues.total);
    });
  });

  group('Classements', () {
    test('valeur affichée selon le classement', () {
      expect(categoryRanking(const RankedItem(label: 'Maquis', value: 800, secondary: 42)), '800 vues \u00B7 42 lieux');
      expect(spaceRanking(const RankedItem(label: 'Chez Ambroise', value: 120)), '120 vues');
      expect(searchRanking(const RankedItem(label: 'garba', value: 35)), '35 recherches');
      // Espaces insécables du format français : comparés sans eux
      final event = eventRanking(const RankedItem(label: 'Nuit', value: 60, secondary: 750000));
      expect(event.replaceAll(RegExp(r'\s'), ''), '60commandes\u00B7750000FCFA');
    });
  });

  group('Axe des montants', () {
    test('montants compacts', () {
      expect(compactAmount(0), '0');
      expect(compactAmount(950), '950');
      expect(compactAmount(1000), '1 k');
      expect(compactAmount(1500), '1,5 k');
      expect(compactAmount(25000), '25 k');
      expect(compactAmount(2600000), '2,6 M');
      expect(compactAmount(1200000000), '1,2 Md');
    });
  });

  test('période de la vue d\'ensemble dans l\'adresse', () {
    expect(withStatsDays(Routes.admin, defaultStatsDays), '/admin');
    expect(withStatsDays(Routes.admin, 7), '/admin?days=7');
    expect(statsDaysFromUri(Uri.parse('/admin?days=365')), 365);
  });
}