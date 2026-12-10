import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:planshap_core/planshap_core.dart';

import 'app.dart';
import 'shared/system_screens.dart';

/// Lancement (Firefox) : flutter run -d web-server --web-port 5200 --dart-define-from-file=env/local.json
/// puis http://localhost:5200 (origine autorisée par CORS_ORIGINS côté backend).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Adresses sans « # » : un lien copié rouvre la même page.
  usePathUrlStrategy();

  Intl.defaultLocale = 'fr';
  await initializeDateFormatting('fr');

  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on StateError catch (error) {
    runApp(ConfigErrorApp(message: error.message));
    return;
  }

  runApp(ProviderScope(overrides: [appConfigProvider.overrideWithValue(config)], child: const DashboardApp()));
}
