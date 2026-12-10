import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

/// Démarrage : affiché pendant la reprise de session (SessionRestoring).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('PLAN SHAP', style: AppTypography.display.copyWith(color: AppColors.primary, letterSpacing: 1)),
          const SizedBox(height: AppSpacing.xs),
          Text('Sortir, découvrir, réserver en Côte d\'Ivoire', style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.xxl),
          const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
        ],
      ),
    ),
  );
}

/// Compte suspendu (SessionSuspended).
class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: ErrorState(
        icon: Icons.block_rounded,
        title: 'Compte suspendu',
        message:
            'Votre compte a été suspendu par l\'équipe PLAN SHAP. '
            'Contactez le support pour en connaître la raison.',
        retryLabel: 'Se déconnecter',
        onRetry: () => ref.read(sessionProvider.notifier).logout(),
      ),
    ),
  );
}

/// Écran provisoire (onglets et écrans pas encore développés).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.showBack = false});

  final String title;
  final bool showBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      automaticallyImplyLeading: false,
      leading: showBack && context.canPop()
          ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: context.pop)
          : null,
    ),
    body: const EmptyState(
      icon: Icons.construction_rounded,
      title: 'Bientôt disponible',
      message: 'Cet écran arrive dans une prochaine version.',
    ),
  );
}

/// API_BASE_URL manquant : message clair au lieu d'un plantage au démarrage.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: Scaffold(
      body: SafeArea(
        child: ErrorState(icon: Icons.settings_rounded, title: 'Configuration manquante', message: message),
      ),
    ),
  );
}
