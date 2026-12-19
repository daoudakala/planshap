import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Conservation du refresh token entre deux lancements.
///
/// Le JWT (access token) n'est jamais écrit sur disque : il vit en mémoire
/// dans la session et se régénère via /auth/refresh au démarrage.
abstract interface class TokenStorage {
  /// true : le refresh token vit dans un cookie HttpOnly géré par le navigateur (dashboard Web) ;
  /// l'app ne le voit jamais et ne le stocke pas.
  bool get usesCookie;

  Future<String?> readRefreshToken();
  Future<void> writeRefreshToken(String token);
  Future<void> clear();
}

/// Trousseau iOS / Keystore Android (chiffré) ; stockage chiffré du navigateur sur le Web.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _refreshKey = 'planshap.refresh_token';

  final FlutterSecureStorage _storage;

  @override
  bool get usesCookie => false;

  /// Copie en mémoire : évite une lecture du trousseau à chaque rafraîchissement.
  String? _cached;
  bool _loaded = false;

  @override
  Future<String?> readRefreshToken() async {
    if (!_loaded) {
      _cached = await _storage.read(key: _refreshKey);
      _loaded = true;
    }
    return _cached;
  }

  @override
  Future<void> writeRefreshToken(String token) async {
    _cached = token;
    _loaded = true;
    await _storage.write(key: _refreshKey, value: token);
  }

  @override
  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _refreshKey);
  }
}

/// Pour les tests (et un éventuel mode démo) : rien n'est persisté.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this._token]);

  String? _token;

  @override
  bool get usesCookie => false;

  @override
  Future<String?> readRefreshToken() async => _token;

  @override
  Future<void> writeRefreshToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}


/// Dashboard Web : le backend pose le refresh token dans un cookie HttpOnly (illisible en JavaScript,
/// donc hors de portée d'une faille XSS). Rien n'est stocké côté app ; /auth/refresh lit le cookie.
class CookieTokenStorage implements TokenStorage {
  const CookieTokenStorage();

  @override
  bool get usesCookie => true;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> writeRefreshToken(String token) async {}

  @override
  Future<void> clear() async {}
}

/// Ancien refresh token du dashboard (stockage du navigateur, avant le cookie) : effacé une fois.
Future<void> forgetLegacyWebRefreshToken() async {
  try {
    await const FlutterSecureStorage().delete(key: SecureTokenStorage._refreshKey);
  } on Object {
    // Rien à effacer ou stockage indisponible : sans conséquence
  }
}
