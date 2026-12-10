import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/shared/external_actions.dart';

void main() {
  group('internationalDigits', () {
    test('garde un numéro international', () {
      expect(internationalDigits('+225 07 00 00 01 01'), '2250700000101');
    });
    test('ajoute 225 à un numéro local', () {
      expect(internationalDigits('07 00 00 01 01'), '2250700000101');
    });
  });

  test('phoneUri', () {
    expect(phoneUri('+225 07 00 00 01 01').toString(), 'tel:+2250700000101');
  });

  test('whatsappUri', () {
    expect(whatsappUri('+2250700000101').toString(), 'https://wa.me/2250700000101');
    expect(whatsappUri('0700000101', message: 'Bonjour').toString(), 'https://wa.me/2250700000101?text=Bonjour');
  });

  group('websiteUri', () {
    test('ajoute https', () {
      expect(websiteUri('planshap.ci').toString(), 'https://planshap.ci');
    });
    test('garde le schéma existant', () {
      expect(websiteUri('http://exemple.ci/a').toString(), 'http://exemple.ci/a');
    });
    test('vide → null', () {
      expect(websiteUri('  '), isNull);
    });
  });

  group('directionsUri', () {
    const to = Coordinates(latitude: 5.36, longitude: -4.0083);

    test('iOS → Plans', () {
      final uri = directionsUri(to, platform: TargetPlatform.iOS, label: 'Lieu');
      expect(uri.host, 'maps.apple.com');
      expect(uri.queryParameters['daddr'], '5.36,-4.0083');
      expect(uri.queryParameters['q'], 'Lieu');
    });

    test('Android → Google Maps', () {
      final uri = directionsUri(to, platform: TargetPlatform.android);
      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['destination'], '5.36,-4.0083');
    });
  });
}
