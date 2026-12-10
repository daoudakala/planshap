import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:planshap_ui/planshap_ui.dart';

void main() {
  // Pas de téléchargement de police pendant les tests
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const items = [
    FilterChipItem(value: 'concerts', label: 'Concerts'),
    FilterChipItem(value: 'soirees', label: 'Soirées'),
  ];

  Future<Set<String>> tapAndCapture(
    WidgetTester tester, {
    required Set<String> selected,
    required String tap,
    bool multiSelect = true,
  }) async {
    Set<String>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FilterChipBar<String>(
            items: items,
            selected: selected,
            multiSelect: multiSelect,
            allLabel: 'Tous',
            onChanged: (value) => result = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text(tap));
    return result ?? selected;
  }

  testWidgets('sélection multiple : les catégories se cumulent (OU)', (tester) async {
    final result = await tapAndCapture(tester, selected: {'concerts'}, tap: 'Soirées');
    expect(result, {'concerts', 'soirees'});
  });

  testWidgets('re-toucher un chip actif le retire', (tester) async {
    final result = await tapAndCapture(tester, selected: {'concerts'}, tap: 'Concerts');
    expect(result, isEmpty);
  });

  testWidgets('sélection unique : le nouveau choix remplace l\'ancien', (tester) async {
    final result = await tapAndCapture(tester, selected: {'concerts'}, tap: 'Soirées', multiSelect: false);
    expect(result, {'soirees'});
  });

  testWidgets('« Tous » vide la sélection', (tester) async {
    final result = await tapAndCapture(tester, selected: {'concerts', 'soirees'}, tap: 'Tous');
    expect(result, isEmpty);
  });
}