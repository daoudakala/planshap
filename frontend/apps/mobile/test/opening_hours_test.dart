import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/shared/opening_hours.dart';

OpeningSlot slot(String opens, String closes, {int day = 0}) =>
    OpeningSlot.fromJson({'day_of_week': day, 'opens_at': opens, 'closes_at': closes});

void main() {
  test('formatClock', () {
    expect(formatClock(540), '9h');
    expect(formatClock(570), '9h30');
    expect(formatClock(0), '00h');
    expect(formatClock(1425), '23h45');
  });

  test('slotLabel', () {
    expect(slotLabel(slot('09:00:00', '18:00:00')), '9h – 18h');
    expect(slotLabel(slot('18:00:00', '02:00:00')), '18h – 2h');
    expect(slotLabel(slot('00:00:00', '00:00:00')), '24h/24');
  });

  test('abidjanWeekday suit l\'UTC', () {
    // Mercredi 9 décembre 2026, 23h30 UTC → mercredi (2), quel que soit le fuseau du téléphone.
    expect(abidjanWeekday(DateTime.utc(2026, 12, 9, 23, 30)), 2);
    expect(abidjanWeekday(DateTime.utc(2026, 12, 14)), 0); // lundi
  });
}
