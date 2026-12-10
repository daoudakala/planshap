import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

DioException _response(int status, Object? data) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

DioException _ofType(DioExceptionType type) =>
    DioException(requestOptions: RequestOptions(path: '/test'), type: type);

void main() {
  group('ApiException.fromDio', () {
    test('erreur métier : code et message du backend repris', () {
      final e = ApiException.fromDio(_response(422, {
        'error': {'code': 'sold_out', 'message': 'Plus de places disponibles', 'details': null},
      }));
      expect(e.code, 'sold_out');
      expect(e.statusCode, 422);
      expect(e.userMessage, 'Plus de places disponibles');
    });

    test('validation 422 : erreurs par champ (format du backend)', () {
      final e = ApiException.fromDio(_response(422, {
        'error': {
          'code': 'validation_error',
          'message': 'Données invalides',
          'details': [
            {'field': 'phone', 'message': 'Numéro invalide', 'type': 'value_error'},
            {'field': 'password', 'message': 'Trop court', 'type': 'string_too_short'},
            {'field': 'query.limit', 'message': 'Trop grand', 'type': 'less_than_equal'},
          ],
        },
      }));
      expect(e.fieldErrors, {'phone': 'Numéro invalide', 'password': 'Trop court', 'limit': 'Trop grand'});
    });

    test('compte suspendu', () {
      final e = ApiException.fromDio(_response(403, {
        'error': {'code': 'account_suspended', 'message': 'Compte suspendu', 'details': null},
      }));
      expect(e.isSuspended, isTrue);
      expect(e.isForbidden, isTrue);
    });

    test('erreur serveur : message générique, jamais le détail technique', () {
      final e = ApiException.fromDio(_response(500, 'Internal Server Error'));
      expect(e.code, ApiException.serverError);
      expect(e.userMessage, contains('notre côté'));
    });

    test('réseau, délai, annulation', () {
      expect(ApiException.fromDio(_ofType(DioExceptionType.connectionError)).isNetwork, isTrue);
      expect(ApiException.fromDio(_ofType(DioExceptionType.receiveTimeout)).code, ApiException.timeout);
      expect(ApiException.fromDio(_ofType(DioExceptionType.cancel)).isCancelled, isTrue);
    });
  });

  group('ApiClient.cleanQuery', () {
    test('retire les valeurs vides et garde les listes (clés répétées)', () {
      expect(
        ApiClient.cleanQuery({
          'q': '  ',
          'price': null,
          'event_category_slugs': ['concerts', 'soirees'],
          'service_ids': <String>[],
          'featured_only': true,
          'radius_km': 5.0,
        }),
        {
          'event_category_slugs': ['concerts', 'soirees'],
          'featured_only': 'true',
          'radius_km': '5.0',
        },
      );
    });

    test('requête entièrement vide → null', () {
      expect(ApiClient.cleanQuery({'q': null}), isNull);
    });
  });
}