import '../modules/users/models.dart';
import '../network/api_client.dart';
import 'auth_models.dart';

Map<String, dynamic> _json(Object? data) =>
    Map<String, dynamic>.from(data! as Map);

TokenPair _tokenPair(Object? data) => TokenPair.fromJson(_json(data));

/// Routes /auth/* et /me.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  /// L'inscription connecte directement (TokenPair).
  Future<TokenPair> register({
    required AccountType accountType,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) => _api.post(
    '/auth/register',
    body: {
      'account_type': accountType.name,
      'full_name': fullName,
      'phone': phone,
      'email': (email == null || email.trim().isEmpty) ? null : email.trim(),
      'password': password,
    },
    parse: _tokenPair,
  );

  /// [identifier] : e-mail ou téléphone (normalisé par le backend).
  Future<TokenPair> login({
    required String identifier,
    required String password,
  }) => _api.post(
    '/auth/login',
    body: {'identifier': identifier.trim(), 'password': password},
    parse: _tokenPair,
  );

  /// 1er passage sans téléphone → ApiException code `phone_required` : redemander avec [phone].
  Future<TokenPair> loginWithGoogle({
    required String idToken,
    AccountType accountType = AccountType.visitor,
    String? phone,
  }) => _api.post(
    '/auth/google',
    body: {
      'id_token': idToken,
      'account_type': accountType.name,
      'phone': phone,
    },
    parse: _tokenPair,
  );

  /// Révoque ce refresh token côté serveur (null : mode cookie, le backend lit et efface le cookie).
  Future<void> logout(String? refreshToken) => _api.post(
    '/auth/logout',
    body: refreshToken == null ? null : {'refresh_token': refreshToken},
    parse: ApiClient.noContent,
  );

  /// Révoque toutes les sessions de l'utilisateur.
  Future<void> logoutAll() =>
      _api.post('/auth/logout-all', parse: ApiClient.noContent);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _api.post(
    '/auth/change-password',
    body: {'current_password': currentPassword, 'new_password': newPassword},
    parse: ApiClient.noContent,
  );

  Future<Me> me() => _api.get('/me', parse: (data) => Me.fromJson(_json(data)));

  /// /auth/refresh avec un client SANS intercepteur d'authentification (pas de boucle de 401).
  /// [refreshToken] null : mode cookie (corps vide, cookie envoyé par le navigateur).
  static Future<TokenPair> refreshWith(
    ApiClient bareClient,
    String? refreshToken,
  ) => bareClient.post(
    '/auth/refresh',
    body: refreshToken == null ? null : {'refresh_token': refreshToken},
    parse: _tokenPair,
  );
}
