import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/api_exception.dart';
import 'auth_models.dart';
import 'token_storage.dart';

/// Événements de session émis hors de toute action de l'utilisateur.
enum SessionEvent {
  /// Refresh token refusé (expiré, révoqué) : reconnexion nécessaire.
  expired,

  /// Le backend signale account_suspended.
  suspended,
}

/// Appel réseau /auth/refresh (client SANS intercepteur d'authentification).
typedef TokenRefresher = Future<TokenPair> Function(String refreshToken);

/// Détient l'access token (mémoire) et orchestre le rafraîchissement.
///
/// Le backend fait une rotation du refresh token à chaque /auth/refresh :
/// un seul rafraîchissement à la fois, partagé par toutes les requêtes en attente.
class TokenManager {
  TokenManager({required this._storage, required this._refresher});

  final TokenStorage _storage;
  final TokenRefresher _refresher;
  final _events = StreamController<SessionEvent>.broadcast();

  String? _accessToken;
  Future<TokenPair?>? _inFlight;

  Stream<SessionEvent> get events => _events.stream;
  String? get accessToken => _accessToken;

  Future<String?> readRefreshToken() => _storage.readRefreshToken();

  /// Après login / register / google / refresh.
  Future<void> save(TokenPair pair) async {
    _accessToken = pair.accessToken;
    await _storage.writeRefreshToken(pair.refreshToken);
  }

  /// Rafraîchit les tokens. Les appels simultanés partagent la même requête.
  ///
  /// - null : pas de session (aucun refresh token, ou refusé → événement `expired`) ;
  /// - ApiException réseau/serveur relancée : session conservée, on réessaiera.
  Future<TokenPair?> refresh() =>
      _inFlight ??= _doRefresh().whenComplete(() => _inFlight = null);

  Future<TokenPair?> _doRefresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return null;

    try {
      final pair = await _refresher(refreshToken);
      await save(pair);
      return pair;
    } on ApiException catch (error) {
      if (error.isNetwork || error.isServer) rethrow;
      if (error.isSuspended) {
        await reportSuspended();
      } else {
        await clear();
        _events.add(SessionEvent.expired);
      }
      return null;
    }
  }

  /// Compte suspendu détecté (refresh ou n'importe quelle requête).
  Future<void> reportSuspended() async {
    await clear();
    _events.add(SessionEvent.suspended);
  }

  /// Déconnexion locale (le refresh token est oublié).
  Future<void> clear() async {
    _accessToken = null;
    await _storage.clear();
  }

  Future<void> dispose() => _events.close();
}

/// Ajoute le Bearer et gère les 401 : rafraîchissement unique puis rejeu de la requête.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens, this._dio);

  final TokenManager _tokens;

  /// Le Dio qui porte cet intercepteur (pour rejouer la requête).
  final Dio _dio;

  static const _sentTokenKey = 'planshap.sent_token';
  static const _retriedKey = 'planshap.retried';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokens.accessToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_sentTokenKey] = token;
    } else {
      options.headers.remove('Authorization');
      options.extra.remove(_sentTokenKey);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final status = err.response?.statusCode;

    // Compte suspendu signalé par n'importe quelle requête
    if (status == 403 && ApiException.fromDio(err).isSuspended) {
      await _tokens.reportSuspended();
      return handler.next(err);
    }

    final sentToken = options.extra[_sentTokenKey] as String?;
    // Pas un 401, requête anonyme (ex. mauvais mot de passe au login) ou déjà rejouée
    if (status != 401 ||
        sentToken == null ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    try {
      final current = _tokens.accessToken;
      // Si un autre appel a déjà rafraîchi pendant que celui-ci était en vol : simple rejeu
      if (current == null || current == sentToken) {
        final pair = await _tokens.refresh();
        if (pair == null) return handler.next(err);
      }
      options.extra[_retriedKey] = true;
      final response = await _dio.fetch<Object?>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    } on ApiException catch (refreshError) {
      // Réseau coupé pendant le rafraîchissement : l'ApiException remonte telle quelle
      return handler.next(
        DioException(requestOptions: options, error: refreshError),
      );
    }
  }
}
