import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_repository.dart';
import 'auth/session.dart';
import 'auth/token_manager.dart';
import 'auth/token_storage.dart';
import 'config/app_config.dart';
import 'network/api_client.dart';

/// Configuration (dart-define). Surchargée dans les tests.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// Mobile : trousseau chiffré. Dashboard Web : cookie HttpOnly posé par le backend (rien en local ;
/// l'ancien jeton stocké par le navigateur est effacé).
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  if (kIsWeb) {
    unawaited(forgetLegacyWebRefreshToken());
    return const CookieTokenStorage();
  }
  return SecureTokenStorage();
});

final tokenManagerProvider = Provider<TokenManager>((ref) {
  // Client « nu » réservé à /auth/refresh : aucun intercepteur, donc aucune boucle de 401
  final bareClient = ApiClient(ref.watch(appConfigProvider));
  final manager = TokenManager(
    storage: ref.watch(tokenStorageProvider),
    refresher: (refreshToken) =>
        AuthRepository.refreshWith(bareClient, refreshToken),
  );
  ref.onDispose(manager.dispose);
  return manager;
});

/// Client utilisé par tous les repositories.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(appConfigProvider));
  client.dio.interceptors.add(
    AuthInterceptor(ref.watch(tokenManagerProvider), client.dio),
  );
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

/// Session courante : SessionRestoring → SignedIn / SignedOut / Suspended / Offline.
final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);
