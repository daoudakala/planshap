import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Tonalité d'un badge. La correspondance statut backend → (libellé, tonalité)
/// se fait dans les apps (lib/shared/), pas ici.
enum BadgeTone { neutral, brand, success, warning, error, info }

/// Petit badge de statut : « Brouillon », « En attente », « Publié », « Rejeté », « Complet »…
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  /// Version compacte (posée sur une carte ou une image).
  final bool dense;

  static ({Color background, Color foreground}) colorsFor(BadgeTone tone) => switch (tone) {
        BadgeTone.neutral => (background: AppColors.surfaceMuted, foreground: AppColors.textSecondary),
        BadgeTone.brand => (background: AppColors.primarySoft, foreground: AppColors.primaryPressed),
        BadgeTone.success => (
            background: AppColors.successSoft,
            foreground: Color.lerp(AppColors.success, AppColors.textPrimary, 0.25)!,
          ),
        BadgeTone.warning => (
            background: AppColors.warningSoft,
            foreground: Color.lerp(AppColors.warning, AppColors.textPrimary, 0.4)!,
          ),
        BadgeTone.error => (background: AppColors.errorSoft, foreground: AppColors.error),
        BadgeTone.info => (background: AppColors.infoSoft, foreground: AppColors.info),
      };

  @override
  Widget build(BuildContext context) {
    final colors = colorsFor(tone);
    final textStyle = (dense ? AppTypography.overline : AppTypography.caption).copyWith(
      color: colors.foreground,
      fontWeight: FontWeight.w600,
      letterSpacing: dense ? 0.4 : 0,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? AppSpacing.sm - 2 : AppSpacing.sm,
        vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 14, color: colors.foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(dense ? label.toUpperCase() : label, style: textStyle, maxLines: 1),
        ],
      ),
    );
  }
}