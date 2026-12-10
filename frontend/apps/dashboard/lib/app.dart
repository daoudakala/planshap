import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'router/router.dart';

/// Messages globaux (session expirée…), affichables depuis n'importe où.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class DashboardApp extends ConsumerStatefulWidget {
  const DashboardApp({super.key});

  @override
  ConsumerState<DashboardApp> createState() => _DashboardAppState();
}

class _DashboardAppState extends ConsumerState<DashboardApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Onglet du navigateur de nouveau visible : rôles relus (/me), ou nouvelle tentative hors ligne.
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onResume() {
    final controller = ref.read(sessionProvider.notifier);
    switch (ref.read(sessionProvider)) {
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
    });

    return MaterialApp.router(
      title: 'PLAN SHAP Business',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
