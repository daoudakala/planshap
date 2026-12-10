import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Écran ou bloc vide : « Aucun événement ce week-end ».
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.search_off_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _StateLayout(
        icon: icon,
        iconColor: AppColors.textTertiary,
        title: title,
        message: message,
        action: actionLabel != null && onAction != null
            ? OutlinedButton(onPressed: onAction, child: Text(actionLabel!))
            : null,
      );
}

/// Erreur avec bouton « Réessayer ». Le message vient du catalogue d'erreurs de l'app.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'Oups, une erreur est survenue',
    this.message,
    this.onRetry,
    this.retryLabel = 'Réessayer',
    this.icon = Icons.cloud_off_rounded,
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) => _StateLayout(
        icon: icon,
        iconColor: AppColors.error,
        title: title,
        message: message,
        action: onRetry != null ? FilledButton(onPressed: onRetry, child: Text(retryLabel)) : null,
      );
}

/// Chargement plein écran ou plein bloc.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5)),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(message!, style: AppTypography.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      );
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(color: AppColors.surfaceMuted, shape: BoxShape.circle),
                  child: Icon(icon, size: 32, color: iconColor),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(title, style: AppTypography.title, textAlign: TextAlign.center),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(message!, style: AppTypography.bodySmall, textAlign: TextAlign.center),
                ],
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  action!,
                ],
              ],
            ),
          ),
        ),
      );
}

/// Bloc gris pulsé pour les squelettes de chargement (cartes, lignes de texte).
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = AppRadius.sm});

  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(begin: 0.45, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _opacity,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      );
}