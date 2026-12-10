import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import 'state_views.dart';

/// Image distante (R2) avec cache, squelette pendant le chargement et image de repli.
///
/// L'image est décodée à la taille affichée (memCacheWidth) : moins de mémoire
/// dans les longues listes de résultats.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
    this.semanticLabel,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final source = url;

    final Widget image = (source == null || source.isEmpty)
        ? _ImageFallback(icon: fallbackIcon)
        : LayoutBuilder(
            builder: (context, constraints) {
              final ratio = MediaQuery.devicePixelRatioOf(context);
              final targetWidth = constraints.hasBoundedWidth ? constraints.maxWidth : width;
              return CachedNetworkImage(
                imageUrl: source,
                fit: fit,
                width: width,
                height: height,
                memCacheWidth: targetWidth == null ? null : (targetWidth * ratio).round(),
                fadeInDuration: AppDurations.normal,
                placeholder: (_, _) => const SkeletonBox(
                  width: double.infinity,
                  height: double.infinity,
                  radius: 0,
                ),
                errorWidget: (_, _, _) => _ImageFallback(icon: fallbackIcon),
              );
            },
          );

    final sized = SizedBox(
      width: width,
      height: height,
      child: Semantics(image: true, label: semanticLabel, child: image),
    );

    return borderRadius == null ? sized : ClipRRect(borderRadius: borderRadius!, child: sized);
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: ColoredBox(
          color: AppColors.surfaceMuted,
          child: Center(child: Icon(icon, size: 32, color: AppColors.textTertiary)),
        ),
      );
}