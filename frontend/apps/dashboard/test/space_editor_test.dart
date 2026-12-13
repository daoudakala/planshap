import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/spaces/application/space_editor.dart';
import 'package:planshap_dashboard/shared/location_fields.dart';

void main() {
  group('Coordonnées depuis Google Maps', () {
    test('fiche d’un lieu : position exacte (!3d!4d) prioritaire sur le centre de la carte', () {
      const link =
          'https://www.google.com/maps/place/Maquis/@5.3400,-4.0300,17z/data=!3m1!4b1!4m6!3m5!8m2!3d5.3364!4d-4.0267';
      expect(parseCoordinates(link), const Coordinates(latitude: 5.3364, longitude: -4.0267));
    });

    test('centre de la carte (@lat,lng)', () {
      expect(
        parseCoordinates('https://www.google.com/maps/@5.3364,-4.0267,15z'),
        const Coordinates(latitude: 5.3364, longitude: -4.0267),
      );
    });

    test('paramètre q= / query=, même encodé', () {
      expect(
        parseCoordinates('https://maps.google.com/?q=5.3364,-4.0267'),
        const Coordinates(latitude: 5.3364, longitude: -4.0267),
      );
      expect(
        parseCoordinates('https://www.google.com/maps/search/?api=1&query=5.3364%2C-4.0267'),
        const Coordinates(latitude: 5.3364, longitude: -4.0267),
      );
    });

    test('texte « latitude, longitude »', () {
      expect(parseCoordinates(' 5.3364, -4.0267 '), const Coordinates(latitude: 5.3364, longitude: -4.0267));
    });

    test('lien court, texte quelconque ou hors limites : null', () {
      expect(parseCoordinates('https://maps.app.goo.gl/AbCdEf123'), isNull);
      expect(parseCoordinates('Cocody, Abidjan'), isNull);
      expect(parseCoordinates('95.0, 10.0'), isNull);
      expect(parseCoordinates(''), isNull);
    });

    test('champs latitude / longitude (virgule décimale acceptée)', () {
      expect(coordinatesFromFields('5,3364', '-4.0267'), const Coordinates(latitude: 5.3364, longitude: -4.0267));
      expect(coordinatesFromFields('5.3', ''), isNull);
      expect(coordinatesFromFields('abc', '1'), isNull);
      expect(coordinatesFromFields('5', '200'), isNull);
    });
  });

  group('Horaires de la semaine', () {
    const monday = OpeningSlot(dayOfWeek: 0, opensAt: '18:00:00', closesAt: '02:00:00');

    test('lecture : créneaux triés par jour, autres jours fermés', () {
      final hours = WeekHours.fromSlots([
        monday,
        const OpeningSlot(dayOfWeek: 0, opensAt: '08:00:00', closesAt: '12:00:00'),
      ]);
      expect(hours.day(0).map((s) => s.opensAt), ['08:00:00', '18:00:00']);
      expect(hours.isClosed(1), isTrue);
    });

    test('ajout d’un créneau par défaut, modification, retrait', () {
      var hours = WeekHours.fromSlots(const []).addSlot(2);
      expect(hours.day(2).single.opensAt, '08:00:00');
      expect(hours.day(2).single.closesAt, '22:00:00');

      hours = hours.updateSlot(2, 0, opens: 9 * 60 + 30, closes: 1 * 60);
      expect(hours.day(2).single.opensAt, '09:30:00');
      expect(hours.day(2).single.endsNextDay, isTrue);

      expect(hours.removeSlot(2, 0).isClosed(2), isTrue);
    });

    test('24h/24 puis ajout d’un créneau : le 24h/24 est remplacé', () {
      final hours = WeekHours.fromSlots(const []).allDay(5);
      expect(hours.isAllDay(5), isTrue);
      expect(hours.addSlot(5).isAllDay(5), isFalse);
      expect(hours.addSlot(5).day(5), hasLength(1));
    });

    test('appliquer à toute la semaine', () {
      final slots = WeekHours.fromSlots(const [monday]).copyToAllDays(0).toSlots();
      expect(slots, hasLength(7));
      expect(slots.map((s) => s.dayOfWeek), [0, 1, 2, 3, 4, 5, 6]);
      expect(slots.every((s) => s.opensAt == '18:00:00' && s.closesAt == '02:00:00'), isTrue);
    });

    test('fermer un jour', () {
      expect(WeekHours.fromSlots(const [monday]).close(0).toSlots(), isEmpty);
    });
  });
}