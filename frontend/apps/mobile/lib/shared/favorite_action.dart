import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../features/favorites/application/favorites_controller.dart';
import 'account_prompt.dart';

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
      // Après connexion, retour ici ; le favori n'est pas ajouté automatiquement
      await ensureSignedIn(
        context,
        ref,
        title: 'Gardez vos coups de cœur',
        icon: Icons.favorite,
        message:
            'Connectez-vous pour enregistrer lieux, événements et annonces, '
            'et les retrouver sur tous vos appareils.',
      );
    case FavoriteToggleResult.failed:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Impossible de mettre à jour vos favoris. Réessayez.')));
    case FavoriteToggleResult.done:
      break;
  }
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