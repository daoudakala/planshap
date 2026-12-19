import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../errors/api_exception.dart';

/// Transforme le JSON reçu en objet Dart (ex. `Event.fromJson`).
typedef JsonParser<T> = T Function(Object? json);

/// Client HTTP unique de PLAN SHAP.
///
/// - toutes les erreurs sortent en ApiException (réseau, HTTP, JSON inattendu) ;
/// - listes envoyées en clés répétées, comme FastAPI les attend :
///   event_category_slugs=concerts&event_category_slugs=soirees ;
/// - valeurs nulles ou vides retirées de la requête.
class ApiClient {
  ApiClient(this.config, {Dio? dio}) : dio = dio ?? Dio(_options(config));

  final AppConfig config;

  /// Exposé pour les intercepteurs (authentification) ; les repositories
  /// passent uniquement par les méthodes ci-dessous.
  final Dio dio;

  /// Dashboard Web : en-tête attendu par le backend pour le refresh token en cookie HttpOnly,
  /// et cookies envoyés à l'API (autre sous-domaine : app.… → api.…).
  static const webClientHeader = 'X-PlanShap-Client';

  static BaseOptions _options(AppConfig config) => BaseOptions(
    baseUrl: config.apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    responseType: ResponseType.json,
    listFormat: ListFormat.multi,
    headers: {
      'Accept': 'application/json',
      'Accept-Language': 'fr',
      if (kIsWeb) webClientHeader: 'web',
    },
    // Lu par l'adaptateur navigateur de dio ; sans effet hors Web
    extra: {if (kIsWeb) 'withCredentials': true},
  );

  /// Pour les réponses sans contenu (204) : `parse: ApiClient.noContent`.
  static void noContent(Object? _) {}

  Future<T> get<T>(
    String path, {
    required JsonParser<T> parse,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) => _send(
    () => dio.get<Object?>(
      path,
      queryParameters: cleanQuery(query),
      cancelToken: cancelToken,
    ),
    parse,
  );

  Future<T> post<T>(
    String path, {
    required JsonParser<T> parse,
    Object? body,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) => _send(
    () => dio.post<Object?>(
      path,
      data: body,
      queryParameters: cleanQuery(query),
      cancelToken: cancelToken,
    ),
    parse,
  );

  Future<T> put<T>(
    String path, {
    required JsonParser<T> parse,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => dio.put<Object?>(path, data: body, cancelToken: cancelToken),
    parse,
  );

  Future<T> patch<T>(
    String path, {
    required JsonParser<T> parse,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => dio.patch<Object?>(path, data: body, cancelToken: cancelToken),
    parse,
  );

  Future<T> delete<T>(
    String path, {
    JsonParser<T>? parse,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => dio.delete<Object?>(path, data: body, cancelToken: cancelToken),
    parse ?? (json) => json as T,
  );

  Future<T> _send<T>(
    Future<Response<Object?>> Function() request,
    JsonParser<T> parse,
  ) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }

    try {
      return parse(response.data);
    } on ApiException {
      rethrow;
    } on Object catch (error, stackTrace) {
      // JSON différent de ce que le modèle attend : jamais de TypeError dans les apps
      Error.throwWithStackTrace(
        ApiException(
          code: ApiException.invalidResponse,
          message: 'Réponse inattendue du serveur',
          statusCode: response.statusCode,
          details: error.toString(),
        ),
        stackTrace,
      );
    }
  }

  /// Retire null, chaînes vides et listes vides ; convertit le reste en texte.
  /// Les dates sont formatées en amont (SearchFilters : AAAA-MM-JJ).
  static Map<String, dynamic>? cleanQuery(Map<String, Object?>? query) {
    if (query == null) return null;
    final result = <String, dynamic>{};
    query.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.trim().isEmpty) return;
      if (value is Iterable) {
        final list = value.map((item) => item.toString()).toList();
        if (list.isNotEmpty) result[key] = list;
        return;
      }
      result[key] = value.toString();
    });
    return result.isEmpty ? null : result;
  }
}
