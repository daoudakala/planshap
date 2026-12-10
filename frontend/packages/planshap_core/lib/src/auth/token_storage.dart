import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Conservation du refresh token entre deux lancements.
///
/// Le JWT (access token) n'est jamais écrit sur disque : il vit en mémoire
/// dans la session et se régénère via /auth/refresh au démarrage.
abstract interface class TokenStorage {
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
  Future<String?> readRefreshToken() async => _token;

  @override
  Future<void> writeRefreshToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
