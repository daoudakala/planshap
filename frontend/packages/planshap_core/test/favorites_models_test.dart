import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('lit FavoritesSummaryOut', () {
    final summary = FavoritesSummary.fromJson({
      'spaces': 3,
      'cities': 1,
      'events': 2,
      'announcements': 0,
      'total': 6,
    });
    expect(summary.total, 6);
    expect(summary.countFor(FavoriteKind.space), 3);
    expect(summary.countFor(FavoriteKind.event), 2);
    expect(summary.countFor(FavoriteKind.announcement), 0);
    expect(summary.countFor(FavoriteKind.city), 1);
  });

  test('champs absents → 0', () {
    expect(FavoritesSummary.fromJson({}).total, 0);
  });

  test('segments d\'URL alignés sur le backend', () {
    expect(FavoriteKind.values.map((k) => k.path), ['spaces', 'events', 'announcements', 'cities']);
  });
}