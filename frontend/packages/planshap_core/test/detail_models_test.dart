import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_core/src/json_helpers.dart';

void main() {
  group('OpeningSlot', () {
    OpeningSlot slot(String opens, String closes) => OpeningSlot.fromJson({
          'day_of_week': 0,
          'opens_at': opens,
          'closes_at': closes,
        });

    test('lit les heures au format Pydantic', () {
      final s = slot('09:00:00', '18:30:00');
      expect(s.opensMinutes, 540);
      expect(s.closesMinutes, 1110);
      expect(s.isAllDay, isFalse);
      expect(s.endsNextDay, isFalse);
    });

    test('fermeture le lendemain', () {
      expect(slot('18:00:00', '02:00:00').endsNextDay, isTrue);
      expect(slot('09:00:00', '00:00:00').endsNextDay, isTrue);
    });

    test('24h/24', () {
      final s = slot('00:00:00', '00:00:00');
      expect(s.isAllDay, isTrue);
      expect(s.endsNextDay, isFalse);
    });
  });

  test('readSelf renvoie l\'objet JSON entier', () {
    final json = {'id': 'x', 'name': 'Lieu'};
    expect(readSelf(json, 'summary'), same(json));
  });
}