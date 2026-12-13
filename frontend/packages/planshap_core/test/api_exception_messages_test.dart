import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

DioException _dio(DioExceptionType type, {int? status, Object? data}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null ? null : Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  test('connexion impossible : réseau ou serveur arrêté', () {
    final error = ApiException.fromDio(_dio(DioExceptionType.connectionError));
    expect(error.code, ApiException.networkError);
    expect(error.isNetwork, isTrue);
    expect(error.userMessage, startsWith('Impossible de joindre PLAN SHAP'));
  });

  test('délai dépassé', () {
    for (final type in [DioExceptionType.connectionTimeout, DioExceptionType.receiveTimeout]) {
      final error = ApiException.fromDio(_dio(type));
      expect(error.code, ApiException.timeout);
      expect(error.userMessage, contains('trop de temps'));
    }
  });

  test('passerelle 502 / 503 / 504 : service indisponible', () {
    for (final status in [502, 503, 504]) {
      final error = ApiException.fromDio(_dio(DioExceptionType.badResponse, status: status, data: '<html>'));
      expect(error.code, ApiException.serviceUnavailable, reason: '$status');
      expect(error.isUnavailable, isTrue);
      expect(error.isServer, isTrue);
      expect(error.userMessage, startsWith('Le service est momentan\u00E9ment indisponible'));
    }
  });

  test('500 : erreur du serveur, message générique', () {
    final error = ApiException.fromDio(_dio(DioExceptionType.badResponse, status: 500));
    expect((error.code, error.isUnavailable), (ApiException.serverError, false));
    expect(error.userMessage, contains('de notre c\u00F4t\u00E9'));
  });

  test('refus métier du backend : message affiché tel quel', () {
    final error = ApiException.fromResponse(409, {
      'error': {'code': 'sold_out', 'message': 'Plus de places disponibles', 'details': null},
    });
    expect((error.code, error.userMessage), ('sold_out', 'Plus de places disponibles'));
  });
}