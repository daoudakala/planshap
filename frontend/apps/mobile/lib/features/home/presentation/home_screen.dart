import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/category_icons.dart';
import '../../../shared/model_cards.dart';
import '../../location/application/zone_controller.dart';
import '../application/home_controller.dart';

/// Accueil : zone, recherche, catégories, « Près de vous », « À la une », destinations.
/// L'en-tête (zone + recherche) reste affiché pendant le chargement et en cas d'erreur.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final zone = ref.watch(zoneProvider).zone;
    final data = home.value;

    final List<Widget> body;
    if (data != null) {
      body = _sections(context, data, zone);
    } else if (home.hasError) {
      final error = home.error;
      body = [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxl),
          child: ErrorState(
            message: error is ApiException ? error.message : null,
            onRetry: () => ref.invalidate(homeProvider),
          ),
        ),
      ];
    } else {
      body = const [
        Padding(
          padding: EdgeInsets.only(top: AppSpacing.xxxl),
          child: LoadingState(),
        ),
      ];
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(homeProvider.future),
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              _Header(zone: zone),
              ...body,
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, HomeData data, HomeZone zone) => [
    if (data.eventCategories.isNotEmpty)
      _HScroll(
        spacing: AppSpacing.sm,
        children: [
          for (final category in data.eventCategories)
            ActionChip(
              label: Text(category.name),
              onPressed: () => context.go(Routes.exploreWith(tab: 'events', category: category.slug)),
            ),
        ],
      ),
    if (data.categories.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.lg),
      _HScroll(children: [for (final category in data.categories) _CategoryPastille(category: category)]),
    ],
    if (data.nearbySpaces.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.xl),
      SectionHeader(
        title: 'Près de vous',
        subtitle: zone.label,
        onAction: () => context.go(Routes.exploreWith(tab: 'spaces')),
      ),
      const SizedBox(height: AppSpacing.md),
      _HScroll(children: [for (final space in data.nearbySpaces) spaceCardFor(context, space)]),
    ],
    if (data.featured.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.xl),
      SectionHeader(
        title: 'À la une',
        onAction: () => context.go(Routes.exploreWith(tab: 'feed')),
      ),
      const SizedBox(height: AppSpacing.md),
      _HScroll(children: [for (final card in data.featured) feedCardFor(context, card)]),
    ],
    if (data.destinations.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.xl),
      const SectionHeader(title: "Découvrez la Côte d'Ivoire"),
      const SizedBox(height: AppSpacing.md),
      _HScroll(children: [for (final city in data.destinations) _DestinationCard(city: city)]),
    ],
  ];
}

// ---------------------------------------------------------------------------
// En-tête : zone + titre + fausse barre de recherche
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.zone});

  final HomeZone zone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('${Routes.zone}/pick'),
            borderRadius: AppRadius.pillAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    zone.mode == ZoneMode.gps ? Icons.my_location : Icons.place_outlined,
                    size: AppSizes.iconSm,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      zone.label,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: AppSizes.iconMd, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text("Que faire aujourd'hui ?", style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.md),
          Material(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.pillAll,
            child: InkWell(
              borderRadius: AppRadius.pillAll,
              onTap: () => context.go(Routes.exploreWith(focusSearch: true)),
              child: SizedBox(
                height: AppSizes.inputHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: AppSizes.iconMd, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Lieux, événements, sorties…',
                        style: text.bodyMedium?.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Éléments de section
// ---------------------------------------------------------------------------

/// Défilement horizontal aligné sur les marges de l'écran ; hauteur = plus grand enfant.
class _HScroll extends StatelessWidget {
  const _HScroll({required this.children, this.spacing = AppSpacing.md});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: AppSpacing.screenPadding,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: spacing), children[i]],
      ],
    ),
  );
}

class _CategoryPastille extends StatelessWidget {
  const _CategoryPastille({required this.category});

  final CatalogCategory category;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: AppRadius.mdAll,
    onTap: () => context.go(Routes.exploreWith(tab: 'spaces', category: category.slug)),
    child: SizedBox(
      width: AppSizes.avatarLg + AppSpacing.lg,
      child: Column(
        children: [
          Container(
            width: AppSizes.avatarLg,
            height: AppSizes.avatarLg,
            decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
            child: Icon(catalogIcon(category.icon), size: AppSizes.iconLg, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.city});

  final City city;

  static const double _width = 150;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _width,
    child: AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Material(
          child: InkWell(
            onTap: () => context.go(Routes.exploreWith(cityId: city.id)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(url: city.coverImageUrl, fallbackIcon: Icons.landscape_outlined),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.scrimLight, AppColors.scrim],
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Text(
                    city.name,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.textOnDark, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
