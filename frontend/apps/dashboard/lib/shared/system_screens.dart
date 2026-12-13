import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../router/access.dart';

/// Reprise de session (SessionRestoring).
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
          Text('Espace pro', style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.xxl),
          const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
        ],
      ),
    ),
  );
}

/// Pages système centrées (largeur limitée sur grand écran).
class _CenteredState extends StatelessWidget {
  const _CenteredState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child),
      ),
    ),
  );
}

/// Compte suspendu (SessionSuspended).
class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _CenteredState(
    child: ErrorState(
      icon: Icons.block_rounded,
      title: 'Compte suspendu',
      message:
          'Votre compte a été suspendu par l’équipe PLAN SHAP. '
          'Contactez le support pour en connaître la raison.',
      retryLabel: 'Se déconnecter',
      onRetry: () => ref.read(sessionProvider.notifier).logout(),
    ),
  );
}

/// Serveur injoignable au démarrage (SessionOffline).
class OfflineScreen extends ConsumerWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _CenteredState(
    child: ErrorState(
      icon: Icons.cloud_off_rounded,
      title: 'Connexion impossible',
      message:
          'Impossible de joindre PLAN SHAP. Vérifiez votre connexion internet ; '
          'si elle fonctionne, le service est peut-être momentanément indisponible.',
      retryLabel: 'Réessayer',
      onRetry: () => ref.read(sessionProvider.notifier).restore(),
    ),
  );
}

/// Compte connecté sans rôle pro : création d'un profil organisateur possible ici
/// (un compte Établissement se crée dans l'app mobile).
class NoAccessScreen extends ConsumerWidget {
  const NoAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(sessionProvider.select(DashboardAccess.of)).admin;
    final logout = TextButton(
      onPressed: () => ref.read(sessionProvider.notifier).logout(),
      child: const Text('Se déconnecter'),
    );
    if (admin) {
      return _CenteredState(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'Espace réservé aux professionnels',
              message: 'L’espace Admin arrive dans une prochaine version.',
            ),
            logout,
          ],
        ),
      );
    }
    return _CenteredState(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'Espace réservé aux professionnels',
            message:
                'Vous organisez des événements ? Créez votre profil organisateur pour gérer billets et équipe. '
                'Pour un établissement (restaurant, hôtel…), créez un compte Établissement dans l’application mobile.',
            actionLabel: 'Créer un profil organisateur',
            onAction: () => context.go(Routes.organizerNew),
          ),
          logout,
        ],
      ),
    );
  }
}

/// Adresse inconnue.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => _CenteredState(
    child: EmptyState(
      icon: Icons.search_off_rounded,
      title: 'Page introuvable',
      message: 'Cette adresse ne correspond à aucune page de l’espace pro.',
      actionLabel: 'Retour à l’accueil',
      onAction: () => context.go(Routes.root),
    ),
  );
}

/// Titre de page et actions (bouton « Nouveau lieu »…), en tête du contenu.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const []});

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle!, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: AppSpacing.sm), action],
        ],
      ),
    );
  }
}

/// Page provisoire d'une section pas encore développée.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeader(title: title),
      const Expanded(
        child: EmptyState(
          icon: Icons.construction_rounded,
          title: 'Bientôt disponible',
          message: 'Cette section arrive dans une prochaine version du dashboard.',
        ),
      ),
    ],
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