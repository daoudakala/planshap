import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:planshap_ui/planshap_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget wrap(Widget child) => MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: SizedBox(width: 380, child: child))),
      );

  const longTitle = 'Festival des musiques urbaines d\'Anoumabo — édition spéciale fin d\'année';

  for (final layout in CardLayout.values) {
    testWidgets('EventCard ${layout.name} : titre long, sans image', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(EventCard(
        title: longTitle,
        dateLabel: 'Sam. 14 déc. · 20 h',
        placeLabel: 'Palais de la culture, Treichville',
        distanceLabel: 'à 2,3 km',
        categoryLabel: 'Concerts',
        dayBadge: '14',
        monthBadge: 'déc.',
        priceAmount: 5000,
        isFavorite: false,
        onFavorite: () {},
        onTap: () => tapped = true,
        layout: layout,
      )));
      expect(tester.takeException(), isNull);
      expect(find.text('Dès\u00A05\u00A0000\u00A0FCFA', findRichText: true), findsOneWidget);
      await tester.tap(find.byType(EventCard));
      expect(tapped, isTrue);
    });

    testWidgets('SpaceCard ${layout.name} : note au format français', (tester) async {
      await tester.pumpWidget(wrap(SpaceCard(
        name: 'Maquis Le Coin des Amis',
        typeLabel: 'Maquis',
        locationLabel: 'Cocody, Abidjan',
        ratingAverage: 4.6,
        ratingCount: 128,
        openingLabel: 'Ouvert · ferme à 23 h',
        isOpen: true,
        isFavorite: true,
        onFavorite: () {},
        layout: layout,
      )));
      expect(tester.takeException(), isNull);
      expect(find.text('4,6'), findsOneWidget);
    });

    testWidgets('AnnouncementCard ${layout.name} : gratuit', (tester) async {
      await tester.pumpWidget(wrap(AnnouncementCard(
        title: longTitle,
        spaceName: 'Bushman Café',
        periodLabel: 'Jusqu\'au 31 déc.',
        priceAmount: 0,
        layout: layout,
      )));
      expect(tester.takeException(), isNull);
      expect(find.text('Gratuit'), findsOneWidget);
    });
  }
}