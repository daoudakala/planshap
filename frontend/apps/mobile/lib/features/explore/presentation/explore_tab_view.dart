import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/category_icons.dart';
import '../../../shared/model_cards.dart';
import '../../location/application/zone_controller.dart';
import '../application/explore_filters.dart';
import '../application/explore_results.dart';
import 'explore_filter_sheet.dart';
import 'explore_screen.dart';

/// Préréglages proposés en raccourci (« Choisir des dates » reste dans la feuille).
const _quickPresets = [
  DatePreset.today,
  DatePreset.tonight,
  DatePreset.tomorrow,
  DatePreset.weekend,
  DatePreset.thisWeek,
  DatePreset.nextWeek,
];

/// Un onglet d'Explorer : recherche, zone, chips, raccourcis, tri, liste infinie.
class ExploreTabView extends ConsumerStatefulWidget {
  const ExploreTabView({super.key, required this.tab});

  final ExploreTab tab;

  @override
  ConsumerState<ExploreTabView> createState() => _ExploreTabViewState();
}

class _ExploreTabViewState extends ConsumerState<ExploreTabView> with AutomaticKeepAliveClientMixin {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(exploreFiltersProvider(widget.tab)).q ?? '',
  );
  final _focus = FocusNode();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _hint => switch (widget.tab) {
    ExploreTab.spaces => 'Restaurant, plage, maquis…',
    ExploreTab.events => 'Concert, soirée, artiste…',
    ExploreTab.feed => 'Promo, happy hour, soirée…',
  };

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tab = widget.tab;
    final filters = ref.watch(exploreFiltersProvider(tab));
    final controller = ref.read(exploreFiltersProvider(tab).notifier);

    // Filtres réinitialisés ailleurs (feuille, état vide) : le champ suit
    ref.listen<String?>(exploreFiltersProvider(tab).select((value) => value.q), (_, query) {
      if (query == null && _search.text.isNotEmpty && !_focus.hasFocus) {
        _search.clear();
      }
    });

    // « focus=search » venu de l'Accueil
    if (ref.watch(searchFocusRequestProvider) == tab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _focus.requestFocus();
        ref.read(searchFocusRequestProvider.notifier).consume();
      });
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: SearchField(
            controller: _search,
            focusNode: _focus,
            hintText: _hint,
            onChanged: controller.setQuery,
            onFilterTap: () => openExploreFilters(context, ref, tab),
            activeFilterCount: filters.activeCount(tab.target),
          ),
        ),
        _ZoneLine(tab: tab, filters: filters),
        _CategoryChips(tab: tab, filters: filters),
        const SizedBox(height: AppSpacing.sm),
        _Shortcuts(tab: tab, filters: filters),
        _ResultsHeader(tab: tab, filters: filters),
        Expanded(child: _results()),
      ],
    );
  }

  Widget _results() => switch (widget.tab) {
    ExploreTab.spaces => _PagedResults<SpaceSummary>(
      tab: widget.tab,
      provider: spaceResultsProvider,
      emptyTitle: 'Aucun lieu trouvé',
      itemBuilder: (context, space) => spaceCardFor(context, space, layout: CardLayout.horizontal),
    ),
    ExploreTab.events => _PagedResults<EventSummary>(
      tab: widget.tab,
      provider: eventResultsProvider,
      emptyTitle: 'Aucun événement trouvé',
      itemBuilder: (context, event) => eventCardFor(context, event, layout: CardLayout.horizontal),
    ),
    ExploreTab.feed => _PagedResults<FeedCard>(
      tab: widget.tab,
      provider: feedResultsProvider,
      emptyTitle: 'Rien à afficher',
      itemBuilder: (context, card) => feedCardFor(context, card, layout: CardLayout.horizontal),
    ),
  };
}

/// Total de la liste de l'onglet (ligne « N résultats »).
PagedState<Object?> _resultsOf(WidgetRef ref, ExploreTab tab) => switch (tab) {
  ExploreTab.spaces => ref.watch(spaceResultsProvider),
  ExploreTab.events => ref.watch(eventResultsProvider),
  ExploreTab.feed => ref.watch(feedResultsProvider),
};

// ----------------------------------------------------------------------
// Zone
// ----------------------------------------------------------------------

class _ZoneLine extends ConsumerWidget {
  const _ZoneLine({required this.tab, required this.filters});

  final ExploreTab tab;
  final SearchFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(exploreFiltersProvider(tab).notifier);
    final homeZone = ref.watch(zoneProvider).zone;
    final placeId = filters.communeId ?? filters.cityId;

    final String label;
    if (placeId != null) {
      final options = ref.watch(locationOptionsProvider).value ?? const <LocationOption>[];
      label = options.where((option) => option.id == placeId).firstOrNull?.label ?? homeZone.label;
    } else if (filters.hasPosition) {
      label = 'Autour de moi';
    } else {
      label = 'Partout';
    }

    final everywhere = placeId == null && !filters.hasPosition;
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            filters.hasPosition && placeId == null ? Icons.near_me_rounded : Icons.place_outlined,
            size: AppSizes.iconSm,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(label, style: AppTypography.bodySmall, overflow: TextOverflow.ellipsis),
          ),
          if (!everywhere)
            TextButton(onPressed: controller.searchEverywhere, child: const Text('Partout'))
          else if (homeZone.mode != ZoneMode.none)
            TextButton(onPressed: controller.useHomeZone, child: const Text('Ma zone'))
          else
            const SizedBox(height: AppSizes.minTouchTarget),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Chips de catégories
// ----------------------------------------------------------------------

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.tab, required this.filters});

  final ExploreTab tab;
  final SearchFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(exploreFiltersProvider(tab).notifier);
    const placeholder = SizedBox(height: AppSizes.chipHeight);

    if (tab == ExploreTab.spaces) {
      // Lieux : une seule catégorie (category_slug)
      return ref
          .watch(spaceCategoriesProvider)
          .when(
            loading: () => placeholder,
            error: (_, _) => const SizedBox.shrink(),
            data: (categories) => FilterChipBar<String>(
              items: [
                for (final category in categories)
                  FilterChipItem(value: category.slug, label: category.name, leading: Icon(catalogIcon(category.icon))),
              ],
              selected: {?filters.spaceCategorySlug},
              multiSelect: false,
              allLabel: 'Toutes',
              onChanged: (selection) => controller.selectSpaceCategory(selection.firstOrNull),
            ),
          );
    }

    // Événements / Annonces : catégories en OU
    return ref
        .watch(eventCategoriesProvider)
        .when(
          loading: () => placeholder,
          error: (_, _) => const SizedBox.shrink(),
          data: (categories) => FilterChipBar<String>(
            items: [
              for (final category in categories)
                FilterChipItem(value: category.slug, label: category.name, leading: Icon(catalogIcon(category.icon))),
            ],
            selected: filters.categorySlugs,
            allLabel: 'Tous',
            onChanged: controller.setCategories,
          ),
        );
  }
}

// ----------------------------------------------------------------------
// Raccourcis
// ----------------------------------------------------------------------

class _Shortcuts extends ConsumerWidget {
  const _Shortcuts({required this.tab, required this.filters});

  final ExploreTab tab;
  final SearchFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(exploreFiltersProvider(tab).notifier);

    if (tab == ExploreTab.spaces) {
      return SizedBox(
        height: AppSizes.chipHeight,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: AppSpacing.screenPadding,
          children: [
            AppFilterChip(
              label: 'Ouvert maintenant',
              selected: filters.openNow,
              leading: const Icon(Icons.schedule_rounded),
              onTap: controller.toggleOpenNow,
            ),
            const SizedBox(width: AppSpacing.sm),
            AppFilterChip(
              label: 'À la une',
              selected: filters.featuredOnly,
              leading: const Icon(Icons.star_outline_rounded),
              onTap: controller.toggleFeaturedOnly,
            ),
          ],
        ),
      );
    }

    // Événements / Annonces : préréglages de date (sélection unique)
    return FilterChipBar<DatePreset>(
      items: [for (final preset in _quickPresets) FilterChipItem(value: preset, label: preset.label)],
      selected: {?filters.datePreset},
      multiSelect: false,
      onChanged: (selection) {
        final current = filters.datePreset;
        if (selection.isEmpty) {
          if (current != null) controller.toggleDatePreset(current);
        } else {
          controller.toggleDatePreset(selection.first);
        }
      },
    );
  }
}

// ----------------------------------------------------------------------
// « N résultats » + tri
// ----------------------------------------------------------------------

class _ResultsHeader extends ConsumerWidget {
  const _ResultsHeader({required this.tab, required this.filters});

  final ExploreTab tab;
  final SearchFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = _resultsOf(ref, tab);
    final controller = ref.read(exploreFiltersProvider(tab).notifier);
    final total = results.total;
    final countLabel = results.isFirstLoad ? '' : '$total résultat${total > 1 ? 's' : ''}';

    final sorts = [
      for (final sort in tab.target.sorts)
        if (sort != SearchSort.distance || filters.hasPosition) sort,
    ];
    final current = filters.sort ?? SearchSort.relevance;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.xs, 0),
      child: Row(
        children: [
          Expanded(child: Text(countLabel, style: AppTypography.bodySmall)),
          PopupMenuButton<SearchSort>(
            tooltip: 'Trier',
            initialValue: current,
            onSelected: (sort) => controller.setSort(sort == SearchSort.relevance ? null : sort),
            itemBuilder: (_) => [for (final sort in sorts) PopupMenuItem(value: sort, child: Text(sort.label))],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.swap_vert_rounded, size: AppSizes.iconMd, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(current.label, style: AppTypography.label),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Liste infinie
// ----------------------------------------------------------------------

class _PagedResults<T> extends ConsumerWidget {
  const _PagedResults({required this.tab, required this.provider, required this.itemBuilder, required this.emptyTitle});

  final ExploreTab tab;
  final NotifierProvider<PagedNotifier<T>, PagedState<T>> provider;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    if (state.isFirstLoad) return const _ListSkeleton();
    if (state.hasFirstPageError) {
      return ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);
    }
    if (state.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: "Essayez d'autres filtres ou une autre zone.",
        actionLabel: 'Réinitialiser les filtres',
        onAction: ref.read(exploreFiltersProvider(tab).notifier).reset,
      );
    }

    final items = state.items;
    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Page suivante 600 px avant la fin ; jamais de relance automatique après une erreur
          if (notification.metrics.extentAfter < 600 && !state.hasMoreError) {
            notifier.loadMore();
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) => index < items.length
              ? itemBuilder(context, items[index])
              : _Footer(state: state, onRetry: notifier.retry),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.onRetry});

  final PagedState<Object?> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    if (state.hasMoreError) {
      return Column(
        children: [
          Text(state.error?.userMessage ?? '', style: AppTypography.bodySmall, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      );
    }
    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text('Vous avez tout vu', style: AppTypography.caption, textAlign: TextAlign.center),
      );
    }
    return const SizedBox.shrink();
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
    itemCount: 5,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
    itemBuilder: (_, _) => const SkeletonBox(height: 120, radius: AppRadius.lg),
  );
}
