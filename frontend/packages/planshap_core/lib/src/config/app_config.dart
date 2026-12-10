/// Environnement d'exécution (APP_ENV).
enum AppEnvironment { local, test, production }

/// Configuration lue au lancement :
/// `flutter run --dart-define-from-file=env/local.json`
///
/// API_BASE_URL sans /api/v1 :
/// - émulateur Android : http://10.0.2.2:8000
/// - simulateur iOS, Chrome : http://localhost:8000
/// - téléphone réel : `http://IP_DU_MAC:8000`
///
/// Les identifiants OAuth Google ne sont pas des secrets (ils sont publics par nature).
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.environment = AppEnvironment.local,
    this.qrPublicKey,
    this.googleServerClientId,
    this.googleIosClientId,
  });

  factory AppConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment('API_BASE_URL');
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'local');
    const qrKey = String.fromEnvironment('QR_PUBLIC_KEY');
    const googleServer = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    const googleIos = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

    if (baseUrl.isEmpty) {
      throw StateError(
        "API_BASE_URL manquant : lance l'app avec --dart-define-from-file=env/local.json",
      );
    }

    return AppConfig(
      apiBaseUrl: baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl,
      environment: AppEnvironment.values.firstWhere(
        (value) => value.name == env,
        orElse: () => AppEnvironment.local,
      ),
      qrPublicKey: qrKey.isEmpty ? null : qrKey,
      googleServerClientId: googleServer.isEmpty ? null : googleServer,
      googleIosClientId: googleIos.isEmpty ? null : googleIos,
    );
  }

  /// Ex. https://planshap-api.onrender.com
  final String apiBaseUrl;
  final AppEnvironment environment;

  /// Clé publique Ed25519 (vérification hors-ligne des QR en mode scan).
  final String? qrPublicKey;

  /// Client OAuth « Web application » = GOOGLE_CLIENT_ID du backend (audience de l'id_token).
  final String? googleServerClientId;

  /// Client OAuth iOS (obligatoire sur iOS).
  final String? googleIosClientId;

  /// Racine de l'API versionnée.
  String get apiUrl => '$apiBaseUrl/api/v1';

  bool get isProduction => environment == AppEnvironment.production;
}
