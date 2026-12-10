import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../features/favorites/application/favorites_controller.dart';
import '../router/router.dart';

/// Appui sur un cœur : bascule, invitation à se connecter, ou message d'échec.
Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref, {
  required FavoriteKind kind,
  required String id,
  required bool current,
}) async {
  final result = await ref.read(favoritesProvider.notifier).toggle(kind, id, current: current);
  if (!context.mounted) return;
  switch (result) {
    case FavoriteToggleResult.needsAccount:
      await showFavoriteSignInPrompt(context);
    case FavoriteToggleResult.failed:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Impossible de mettre à jour vos favoris. Réessayez.')));
    case FavoriteToggleResult.done:
      break;
  }
}

/// Visiteur : explique l'intérêt du compte. Après connexion, le router ramène ici (`from`) ;
/// le favori n'est pas ajouté automatiquement.
Future<void> showFavoriteSignInPrompt(BuildContext context) {
  final from = GoRouterState.of(context).uri.toString();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final text = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.favorite, size: AppSizes.avatarMd, color: AppColors.primary),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Gardez vos coups de cœur',
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Connectez-vous pour enregistrer lieux, événements et annonces, '
                'et les retrouver sur tous vos appareils.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(Uri(path: Routes.auth, queryParameters: {'from': from}).toString());
                },
                child: const Text('Se connecter'),
              ),
              TextButton(onPressed: () => Navigator.of(sheetContext).pop(), child: const Text('Plus tard')),
            ],
          ),
        ),
      );
    },
  );
}

/// Cœur rond posé sur l'image d'une fiche.
class FavoriteOverlayButton extends ConsumerWidget {
  const FavoriteOverlayButton({super.key, required this.kind, required this.id, required this.serverValue});

  final FavoriteKind kind;
  final String id;
  final bool serverValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite = watchIsFavorite(ref, kind, id, server: serverValue);
    return DetailOverlayButton(
      icon: favorite ? Icons.favorite : Icons.favorite_border,
      color: favorite ? AppColors.primary : null,
      tooltip: favorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      onPressed: () => toggleFavorite(context, ref, kind: kind, id: id, current: favorite),
    );
  }
}
