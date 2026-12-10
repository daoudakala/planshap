import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_ui/planshap_ui.dart';

void main() {
  const nbsp = '\u00A0';

  group('formatFcfa', () {
    test('groupe les milliers avec un espace insécable', () {
      expect(formatFcfa(5000), '5${nbsp}000${nbsp}FCFA');
      expect(formatFcfa(1250000), '1${nbsp}250${nbsp}000${nbsp}FCFA');
    });

    test('petits montants et zéro', () {
      expect(formatFcfa(500), '500${nbsp}FCFA');
      expect(formatFcfa(0), '0${nbsp}FCFA');
    });

    test('montants négatifs (grand livre)', () {
      expect(formatFcfa(-1500), '-1${nbsp}500${nbsp}FCFA');
    });

    test('sans devise', () {
      expect(formatFcfa(25000, withCurrency: false), '25${nbsp}000');
    });
  });
}