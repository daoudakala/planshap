import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/location/application/zone_controller.dart';
import 'shared/system_screens.dart';

/// Lancement : flutter run --dart-define-from-file=env/local.json
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on StateError catch (error) {
    // Configuration absente : écran explicite plutôt qu'un plantage
    runApp(ConfigErrorApp(message: error.message));
    return;
  }

  // Préférences locales (zone de l'accueil…) lues une fois, avant le premier écran
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const PlanShapApp(),
    ),
  );
}
