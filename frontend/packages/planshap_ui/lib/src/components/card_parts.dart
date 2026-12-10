import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'app_network_image.dart';

/// Bouton cœur posé sur une image. L'app gère l'état (mise à jour optimiste).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.size = 36,
  });

  final bool isFavorite;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
        child: Material(
          color: AppColors.surface.withValues(alpha: 0.92),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: AnimatedSwitcher(
                duration: AppDurations.fast,
                transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(isFavorite),
                  size: size * 0.55,
                  color: isFavorite ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      );
}

/// Image de couverture d'une carte, avec éléments superposés aux coins.
class CardCover extends StatelessWidget {
  const CardCover({
    super.key,
    required this.imageUrl,
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.compact = false,
  });

  final String? imageUrl;
  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;

  /// Vignette de petite taille (disposition horizontale) : marges réduites.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final inset = compact ? AppSpacing.xs : AppSpacing.sm;
    return Stack(
      fit: StackFit.expand,
      children: [
        AppNetworkImage(url: imageUrl),
        if (topLeft != null) Positioned(top: inset, left: inset, child: topLeft!),
        if (topRight != null) Positioned(top: inset, right: inset, child: topRight!),
        if (bottomLeft != null) Positioned(bottom: inset, left: inset, child: bottomLeft!),
      ],
    );
  }
}

/// Pastille de date sur l'image d'un événement : « 14 / DÉC. » (textes formatés par l'app).
class CardDateBadge extends StatelessWidget {
  const CardDateBadge({super.key, required this.day, required this.month});

  final String day;
  final String month;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: AppRadius.mdAll,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(day, style: AppTypography.title.copyWith(height: 1.1, fontWeight: FontWeight.w700)),
            Text(month.toUpperCase(), style: AppTypography.overline.copyWith(color: AppColors.primary)),
          ],
        ),
      );
}

/// Ligne d'information : icône + texte (date, lieu, horaires).
class MetaLine extends StatelessWidget {
  const MetaLine({super.key, required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 14, color: color ?? AppColors.textTertiary),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
}