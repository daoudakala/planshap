import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import 'app_network_image.dart';

// ---------------------------------------------------------------------------
// Galerie d'en-tête
// ---------------------------------------------------------------------------

/// Images d'en-tête d'une fiche : défilement horizontal + compteur « 2/5 ».
/// Une seule image : pas de compteur. Aucune image : fond neutre.
class DetailGallery extends StatefulWidget {
  const DetailGallery({super.key, required this.urls, this.onOpen});

  final List<String> urls;

  /// Appui sur une image (ouvre la visionneuse plein écran).
  final void Function(int index)? onOpen;

  @override
  State<DetailGallery> createState() => _DetailGalleryState();
}

class _DetailGalleryState extends State<DetailGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    return AspectRatio(
      aspectRatio: AppSizes.coverAspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (urls.isEmpty)
            const ColoredBox(
              color: AppColors.surfaceMuted,
              child: Center(
                child: Icon(Icons.image_outlined,
                    size: AppSizes.avatarMd, color: AppColors.textTertiary),
              ),
            )
          else
            PageView.builder(
              itemCount: urls.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => GestureDetector(
                onTap: widget.onOpen == null ? null : () => widget.onOpen!(i),
                child: AppNetworkImage(url: urls[i], fit: BoxFit.cover),
              ),
            ),
          if (urls.length > 1)
            Positioned(
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.scrim,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                  child: Text(
                    '${_index + 1}/${urls.length}',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppColors.textOnDark),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Visionneuse plein écran (zoom au pincement, défilement entre les images).
class GalleryViewer extends StatefulWidget {
  const GalleryViewer({super.key, required this.urls, this.initialIndex = 0});

  final List<String> urls;
  final int initialIndex;

  static Future<void> show(BuildContext context, List<String> urls, {int initialIndex = 0}) {
    if (urls.isEmpty) return Future.value();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => GalleryViewer(urls: urls, initialIndex: initialIndex),
      ),
    );
  }

  @override
  State<GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<GalleryViewer> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.textOnDark,
        title: widget.urls.length > 1 ? Text('${_index + 1}/${widget.urls.length}') : null,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.urls.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) => InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: AppNetworkImage(url: widget.urls[i], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton rond posé sur l'image (retour, partager, favori)
// ---------------------------------------------------------------------------

class DetailOverlayButton extends StatelessWidget {
  const DetailOverlayButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;

  /// null = désactivé (affiché atténué).
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.card),
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppSizes.avatarMd,
              child: Icon(
                icon,
                size: AppSizes.iconMd,
                color: enabled ? (color ?? AppColors.textPrimary) : AppColors.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ligne d'information (date, adresse, organisateur, lieu…)
// ---------------------------------------------------------------------------

class DetailInfoRow extends StatelessWidget {
  const DetailInfoRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// Par défaut : chevron si la ligne est cliquable.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final end = trailing ??
        (onTap == null
            ? null
            : const Icon(Icons.chevron_right,
                size: AppSizes.iconMd, color: AppColors.textTertiary));
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            const SizedBox.shrink(),
            Container(
              width: AppSizes.avatarMd,
              height: AppSizes.avatarMd,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.mdAll,
              ),
              child: Icon(icon, size: AppSizes.iconMd, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (end != null) ...[const SizedBox(width: AppSpacing.sm), end],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Texte repliable (« Lire plus »)
// ---------------------------------------------------------------------------

class ExpandableText extends StatefulWidget {
  const ExpandableText(this.text, {super.key, this.maxLines = 4});

  final String text;
  final int maxLines;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: AppColors.textSecondary);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: AppDurations.normal,
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : widget.maxLines,
                overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            if (overflows)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(_expanded ? 'Réduire' : 'Lire plus'),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Barre d'action fixée en bas de la fiche
// ---------------------------------------------------------------------------

/// `leading` (prix…) prend la place disponible, les actions s'alignent à droite.
/// Sans `leading`, les actions se partagent la largeur.
class DetailActionBar extends StatelessWidget {
  const DetailActionBar({super.key, this.leading, required this.actions});

  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    if (leading != null) {
      children.add(Expanded(child: leading!));
      for (final action in actions) {
        children
          ..add(const SizedBox(width: AppSpacing.md))
          ..add(action);
      }
    } else {
      for (var i = 0; i < actions.length; i++) {
        if (i > 0) children.add(const SizedBox(width: AppSpacing.md));
        children.add(Expanded(child: actions[i]));
      }
    }
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.surface, boxShadow: AppShadows.bar),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
          child: Row(children: children),
        ),
      ),
    );
  }
}