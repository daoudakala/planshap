import 'package:dio/dio.dart';

/// Erreur unique remontée aux apps, miroir de `{"error": {code, message, details}}`.
///
/// Les messages du backend sont déjà en français : on les affiche tels quels.
/// Le catalogue ne couvre que les cas vus seulement par le client (réseau, délai…).
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
    this.fieldErrors = const {},
  });

  // --- Codes propres au client ---
  static const networkError = 'network_error';
  static const timeout = 'timeout';
  static const serverError = 'server_error';

  /// 502 / 503 / 504 : proxy ou hébergeur sans réponse de l'API (redémarrage, mise en veille…).
  static const serviceUnavailable = 'service_unavailable';
  static const cancelled = 'cancelled';
  static const invalidResponse = 'invalid_response';
  static const unknownError = 'unknown_error';

  /// Code métier du backend (« sold_out », « phone_required », « account_suspended »…) ou code client.
  final String code;

  /// Message du backend (français) ou message technique.
  final String message;
  final int? statusCode;
  final Object? details;

  /// Erreurs par champ de formulaire (validation 422) : {"phone": "Numéro invalide"}.
  final Map<String, String> fieldErrors;

  factory ApiException.fromDio(DioException error) {
    final inner = error.error;
    if (inner is ApiException) return inner;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const ApiException(
        code: timeout,
        message: 'Délai de réponse dépassé',
      ),
      DioExceptionType.cancel => const ApiException(
        code: cancelled,
        message: 'Requête annulée',
      ),
      DioExceptionType.connectionError || DioExceptionType.badCertificate =>
        const ApiException(code: networkError, message: 'Connexion impossible'),
      DioExceptionType.badResponse => ApiException.fromResponse(
        error.response?.statusCode,
        error.response?.data,
      ),
      // unknown et toute valeur ajoutée par une future version de dio
      _ =>
        error.response != null
            ? ApiException.fromResponse(
                error.response?.statusCode,
                error.response?.data,
              )
            : const ApiException(
                code: networkError,
                message: 'Connexion impossible',
              ),
    };
  }

  factory ApiException.fromResponse(int? statusCode, Object? data) {
    // Format PLAN SHAP : {"error": {code, message, details}}
    if (data is Map && data['error'] is Map) {
      final error = data['error'] as Map;
      final details = error['details'];
      return ApiException(
        statusCode: statusCode,
        code: error['code']?.toString() ?? _codeForStatus(statusCode),
        message: error['message']?.toString() ?? _defaultMessage(statusCode),
        details: details,
        fieldErrors: _parseFieldErrors(details),
      );
    }

    // Réponse FastAPI brute ({"detail": …}) ou page d'erreur d'un proxy
    final detail = data is Map ? data['detail'] : null;
    return ApiException(
      statusCode: statusCode,
      code: _codeForStatus(statusCode),
      message: detail is String ? detail : _defaultMessage(statusCode),
      details: detail is String ? null : detail,
      fieldErrors: _parseFieldErrors(detail),
    );
  }

  // --- Lecture rapide ---
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isSuspended => code == 'account_suspended';
  bool get isCancelled => code == cancelled;
  bool get isNetwork => code == networkError || code == timeout;
  bool get isServer => (statusCode ?? 0) >= 500 || code == serverError;

  /// Service momentanément indisponible (passerelle 502, 503, 504).
  bool get isUnavailable => code == serviceUnavailable || const {502, 503, 504}.contains(statusCode);

  /// Message à afficher à l'utilisateur.
  String get userMessage {
    if (isUnavailable) return _clientMessages[serviceUnavailable]!;
    if (isServer) return _clientMessages[serverError]!;
    return _clientMessages[code] ?? message;
  }

  static const Map<String, String> _clientMessages = {
    // Sur le Web, une coupure internet et un serveur arrêté sont indiscernables : un seul message
    networkError:
        'Impossible de joindre PLAN SHAP. Vérifiez votre connexion internet ; '
        'si elle fonctionne, le service est peut-être momentanément indisponible.',
    timeout: 'Le serveur met trop de temps à répondre. Réessayez dans un instant.',
    serviceUnavailable: 'Le service est momentanément indisponible. Réessayez dans quelques minutes.',
    serverError:
        'Un problème est survenu de notre côté. Réessayez dans un instant.',
    invalidResponse:
        "Réponse inattendue du serveur. Réessayez ou mettez l'application à jour.",
    unknownError: 'Une erreur inattendue est survenue.',
    cancelled: 'Requête annulée.',
  };

  static String _codeForStatus(int? status) => switch (status) {
    null => unknownError,
    400 => 'bad_request',
    401 => 'unauthorized',
    403 => 'forbidden',
    404 => 'not_found',
    409 => 'conflict',
    422 => 'validation_error',
    429 => 'rate_limited',
    502 || 503 || 504 => serviceUnavailable,
    >= 500 => serverError,
    _ => 'http_$status',
  };

  /// Mêmes messages par défaut que core/exceptions.py.
  static String _defaultMessage(int? status) => switch (status) {
    401 => 'Authentification requise',
    403 => 'Accès refusé',
    404 => 'Ressource introuvable',
    409 => "Conflit avec l'état actuel de la ressource",
    422 => 'Opération impossible',
    429 => 'Trop de requêtes, réessayez plus tard',
    _ => 'Requête invalide',
  };

  /// Validation PLAN SHAP : [{"field": "phone", "message": "…", "type": "…"}] → {"phone": "…"}.
  /// (Format brut FastAPI {"loc", "msg"} accepté aussi, par sécurité.)
  static Map<String, String> _parseFieldErrors(Object? details) {
    final result = <String, String>{};
    if (details is List) {
      for (final item in details) {
        if (item is! Map) continue;

        // Format du backend : field = chemin sans "body" (ex. « phone », « query.limit »)
        final field = item['field'];
        final message = item['message'] ?? item['msg'];
        if (field is String && field.isNotEmpty && message != null) {
          result.putIfAbsent(field.split('.').last, () => message.toString());
          continue;
        }

        // Format FastAPI brut
        final loc = item['loc'];
        if (loc is List && message != null) {
          final part = loc.lastWhere(
            (p) => p is String && p != 'body' && p != 'query',
            orElse: () => null,
          );
          if (part != null) {
            result.putIfAbsent(part.toString(), () => message.toString());
          }
        }
      }
    } else if (details is Map) {
      details.forEach((key, value) {
        if (value is String) result[key.toString()] = value;
      });
    }
    return result;
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}