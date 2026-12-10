import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'router/router.dart';
import 'features/auth/application/google_auth.dart';
import 'features/notifications/application/push_service.dart';

/// Messages globaux (session expirée…), affichables depuis n'importe où.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class PlanShapApp extends ConsumerStatefulWidget {
  const PlanShapApp({super.key});

  @override
  ConsumerState<PlanShapApp> createState() => _PlanShapAppState();
}

class _PlanShapAppState extends ConsumerState<PlanShapApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Retour au premier plan : rôles et profil relus (/me), ou nouvelle tentative hors ligne.
  void _onResume() {
    final session = ref.read(sessionProvider);
    final controller = ref.read(sessionProvider.notifier);
    switch (session) {
      case SessionSignedIn():
        controller.refreshMe();
      case SessionOffline():
        controller.restore();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    ref.listen<SessionState>(sessionProvider, (previous, next) {
      if (next is SessionSignedOut && next.reason == SignedOutReason.expired && previous is! SessionSignedOut) {
        scaffoldMessengerKey.currentState?.showSnackBar(
          const SnackBar(content: Text('Votre session a expiré. Reconnectez-vous.')),
        );
      }
      // Déconnexion : fermer aussi la session Google (sélecteur de compte à la prochaine connexion)
      if (next is SessionSignedOut && previous is SessionSignedIn) {
        ref.read(googleAuthServiceProvider).signOut();
      }
    });

    return MaterialApp.router(
      title: 'PLAN SHAP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => PushBinding(child: child ?? const SizedBox.shrink()),
    );
  }
}
