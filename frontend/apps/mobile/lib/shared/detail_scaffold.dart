import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../router/router.dart';
import 'external_actions.dart';

void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.home);

/// États d'une fiche chargée par slug : chargement, introuvable (404), erreur, contenu.
/// Pendant un rafraîchissement, le contenu déjà chargé reste affiché.
class DetailView<T> extends StatelessWidget {
  const DetailView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.notFoundTitle,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final String notFoundTitle;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    final data = value.value;
    if (data != null) return builder(context, data);

    if (value.hasError) {
      final error = value.error;
      final notFound = error is ApiException && error.statusCode == 404;
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => _back(context))),
        body: notFound
            ? EmptyState(
                title: notFoundTitle,
                message: "Ce contenu n'existe plus ou n'est plus publié.",
                icon: Icons.location_off_outlined,
                actionLabel: "Retour à l'accueil",
                onAction: () => context.go(Routes.home),
              )
            : ErrorState(message: error is ApiException ? error.message : null, onRetry: onRetry),
      );
    }

    return const _DetailSkeleton();
  }
}

/// Mise en page d'une fiche : images en tête (retour · favori · partager), contenu,
/// barre d'action fixée en bas.
class DetailPage extends ConsumerWidget {
  const DetailPage({
    super.key,
    required this.images,
    required this.shareUrl,
    required this.shareTitle,
    required this.children,
    this.bottomBar,
    this.onRefresh,
    this.favorite,
  });

  final List<String> images;
  final String shareUrl;
  final String shareTitle;
  final List<Widget> children;
  final Widget? bottomBar;
  final Future<void> Function()? onRefresh;

  /// Cœur de la fiche (FavoriteOverlayButton) ; absent = pas de cœur.
  final Widget? favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scroll = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              DetailGallery(
                urls: images,
                onOpen: (i) => GalleryViewer.show(context, images, initialIndex: i),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        DetailOverlayButton(icon: Icons.arrow_back, tooltip: 'Retour', onPressed: () => _back(context)),
                        const Spacer(),
                        if (favorite != null) ...[favorite!, const SizedBox(width: AppSpacing.sm)],
                        DetailOverlayButton(
                          icon: Icons.ios_share,
                          tooltip: 'Partager',
                          onPressed: () => ref.read(externalActionsProvider).share(url: shareUrl, title: shareTitle),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          sliver: SliverList.list(children: children),
        ),
      ],
    );

    return Scaffold(
      body: onRefresh == null ? scroll : RefreshIndicator(onRefresh: onRefresh!, edgeOffset: 0, child: scroll),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Bloc titre : surtitre (type, catégorie), titre, ligne de badges.
class DetailHeading extends StatelessWidget {
  const DetailHeading({super.key, this.overline, required this.title, this.badges = const []});

  final String? overline;
  final String title;
  final List<Widget> badges;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null) Text(overline!, style: text.labelMedium?.copyWith(color: AppColors.primary)),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (badges.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: badges,
          ),
        ],
      ],
    );
  }
}

/// Section titrée de la fiche (« À propos », « Horaires »…).
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            AspectRatio(
              aspectRatio: AppSizes.coverAspectRatio,
              child: SkeletonBox(width: double.infinity, height: double.infinity, radius: 0),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 90),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(width: 240, height: 24),
                  SizedBox(height: AppSpacing.xl),
                  SkeletonBox(width: double.infinity),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(width: double.infinity),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(width: 180),
                ],
              ),
            ),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: DetailOverlayButton(icon: Icons.arrow_back, tooltip: 'Retour', onPressed: () => _back(context)),
          ),
        ),
      ],
    ),
  );
}
