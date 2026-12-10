import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/category_icons.dart';
import '../../../shared/formatting.dart';
import '../../location/application/zone_controller.dart';
import '../application/explore_filters.dart';

const _radiusOptions = [2.0, 5.0, 10.0, 25.0, 50.0];
const _ratingOptions = [3.0, 4.0, 4.5];

typedef _Update = ValueChanged<SearchFilters>;

/// Ouvre la feuille de filtres de l'onglet ; les filtres ne changent qu'à la validation.
Future<void> openExploreFilters(BuildContext context, WidgetRef ref, ExploreTab tab) async {
  final current = ref.read(exploreFiltersProvider(tab));
  final zone = ref.read(zoneProvider).zone;

  final applied = await showFilterSheet<SearchFilters>(
    context: context,
    initial: current,
    resetValue: withZone(current.reset(), zone),
    sectionsBuilder: (context, draft, update) => switch (tab) {
      ExploreTab.spaces => _spaceSections(draft, update),
      ExploreTab.events => [
        _dateSection(context, draft, update),
        _priceSection(draft, update),
        _distanceSection(draft, update),
        _featuredSection(draft, update),
      ],
      ExploreTab.feed => [
        _feedKindSection(draft, update),
        _dateSection(context, draft, update),
        _priceSection(draft, update),
        _distanceSection(draft, update),
        _featuredSection(draft, update),
      ],
    },
  );

  if (applied != null) {
    ref.read(exploreFiltersProvider(tab).notifier).apply(applied);
  }
}

// ----------------------------------------------------------------------
// Lieux
// ----------------------------------------------------------------------

List<Widget> _spaceSections(SearchFilters draft, _Update update) => [
  _spaceTypeSection(draft, update),
  FilterSection(
    title: 'Budget',
    child: ChipWrap<PriceLevel>(
      items: [for (final level in PriceLevel.values) FilterChipItem(value: level, label: level.label)],
      selected: draft.priceLevels,
      onChanged: (levels) => update(draft.copyWith(priceLevels: levels)),
    ),
  ),
  FilterSection(
    title: 'Note minimale',
    child: ChipWrap<double>(
      multiSelect: false,
      items: [
        for (final rating in _ratingOptions)
          FilterChipItem(
            value: rating,
            label: '${rating.toString().replaceAll('.0', '').replaceAll('.', ',')}+',
            leading: const Icon(Icons.star_rounded),
          ),
      ],
      selected: {?draft.minRating},
      onChanged: (selection) => update(draft.copyWith(minRating: selection.firstOrNull)),
    ),
  ),
  _servicesSection(draft, update),
  SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    title: const Text('Ouvert maintenant'),
    value: draft.openNow,
    onChanged: (value) => update(draft.copyWith(openNow: value)),
  ),
  _distanceSection(draft, update),
  _featuredSection(draft, update),
];

/// Types de la catégorie choisie (Maquis, Rooftop…), chargés depuis /categories/{slug}.
Widget _spaceTypeSection(SearchFilters draft, _Update update) {
  final categorySlug = draft.spaceCategorySlug;
  return FilterSection(
    title: 'Type',
    child: categorySlug == null
        ? Text("Choisissez d'abord une catégorie (Restaurants, Hôtels…).", style: AppTypography.bodySmall)
        : Consumer(
            builder: (context, ref, _) => ref
                .watch(spaceTypesProvider(categorySlug))
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => Text('Types indisponibles.', style: AppTypography.bodySmall),
                  data: (types) => types.isEmpty
                      ? Text('Aucun type pour cette catégorie.', style: AppTypography.bodySmall)
                      : ChipWrap<String>(
                          multiSelect: false,
                          items: [for (final type in types) FilterChipItem(value: type.id, label: type.name)],
                          selected: {?draft.spaceTypeId},
                          onChanged: (selection) => update(draft.copyWith(spaceTypeId: selection.firstOrNull)),
                        ),
                ),
          ),
  );
}

/// Services requis (tous doivent être présents).
Widget _servicesSection(SearchFilters draft, _Update update) => FilterSection(
  title: 'Services',
  child: Consumer(
    builder: (context, ref, _) => ref
        .watch(catalogServicesProvider)
        .when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => Text('Services indisponibles.', style: AppTypography.bodySmall),
          data: (services) => ChipWrap<String>(
            items: [
              for (final service in services)
                FilterChipItem(value: service.id, label: service.name, leading: Icon(catalogIcon(service.icon))),
            ],
            selected: draft.serviceIds,
            onChanged: (ids) => update(draft.copyWith(serviceIds: ids)),
          ),
        ),
  ),
);

// ----------------------------------------------------------------------
// Événements / flux
// ----------------------------------------------------------------------

Widget _feedKindSection(SearchFilters draft, _Update update) => FilterSection(
  title: 'Afficher',
  child: ChipWrap<FeedKind>(
    multiSelect: false,
    items: [for (final kind in FeedKind.values) FilterChipItem(value: kind, label: kind.label)],
    selected: {draft.feedKind},
    // Sélection obligatoire : re-toucher le choix actif ne le retire pas
    onChanged: (selection) {
      if (selection.isNotEmpty) {
        update(draft.copyWith(feedKind: selection.first));
      }
    },
  ),
);

/// « Quand » : préréglages + calendrier pour « Choisir des dates ».
Widget _dateSection(BuildContext context, SearchFilters draft, _Update update) {
  final from = draft.dateFrom;
  final to = draft.dateTo;
  final isCustom = draft.datePreset == DatePreset.custom;

  Future<void> pickDates() async {
    final today = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: (from != null && to != null) ? DateTimeRange(start: from, end: to) : null,
    );
    if (range == null) return;
    // Minuit UTC : la date ne recule pas d'un jour sur un téléphone en avance sur Abidjan
    update(
      draft.copyWith(
        datePreset: DatePreset.custom,
        dateFrom: DateTime.utc(range.start.year, range.start.month, range.start.day),
        dateTo: DateTime.utc(range.end.year, range.end.month, range.end.day),
      ),
    );
  }

  return FilterSection(
    title: 'Quand',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChipWrap<DatePreset>(
          multiSelect: false,
          items: [for (final preset in DatePreset.values) FilterChipItem(value: preset, label: preset.label)],
          selected: {?draft.datePreset},
          onChanged: (selection) {
            final preset = selection.firstOrNull;
            if (preset == DatePreset.custom) {
              pickDates();
            } else {
              update(draft.copyWith(datePreset: preset, dateFrom: null, dateTo: null));
            }
          },
        ),
        if (isCustom && from != null && to != null) ...[
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: pickDates,
            icon: const Icon(Icons.edit_calendar_outlined),
            label: Text('Du ${formatDayMonth(from)} au ${formatDayMonth(to)}'),
          ),
        ],
      ],
    ),
  );
}

Widget _priceSection(SearchFilters draft, _Update update) {
  const all = 'all';
  final selectedKey = draft.price?.wire ?? all;
  return FilterSection(
    title: 'Prix',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChipWrap<String>(
          multiSelect: false,
          items: [
            const FilterChipItem(value: all, label: 'Tous'),
            for (final price in PriceFilter.values) FilterChipItem(value: price.wire, label: price.label),
          ],
          selected: {selectedKey},
          onChanged: (selection) {
            final key = selection.firstOrNull ?? all;
            final price = PriceFilter.values.where((value) => value.wire == key).firstOrNull;
            // « Gratuit » n'a pas de fourchette (refusé par le backend)
            update(
              price == PriceFilter.free
                  ? draft.copyWith(price: price, priceMin: null, priceMax: null)
                  : draft.copyWith(price: price),
            );
          },
        ),
        if (draft.price != PriceFilter.free) ...[
          const SizedBox(height: AppSpacing.md),
          PriceRangeFields(
            min: draft.priceMin,
            max: draft.priceMax,
            onChanged: (min, max) => update(draft.copyWith(priceMin: min, priceMax: max)),
          ),
        ],
      ],
    ),
  );
}

// ----------------------------------------------------------------------
// Communs
// ----------------------------------------------------------------------

/// Rayon : seulement avec une position (« Autour de moi »).
Widget _distanceSection(SearchFilters draft, _Update update) => FilterSection(
  title: 'Distance',
  child: !draft.hasPosition
      ? Text(
          "Choisissez « Autour de moi » comme zone sur l'accueil pour filtrer par distance.",
          style: AppTypography.bodySmall,
        )
      : ChipWrap<double>(
          multiSelect: false,
          items: [
            for (final radius in _radiusOptions)
              FilterChipItem(value: radius, label: '${radius.toStringAsFixed(0)} km'),
          ],
          selected: {?draft.radiusKm},
          onChanged: (selection) => update(draft.copyWith(radiusKm: selection.firstOrNull)),
        ),
);

Widget _featuredSection(SearchFilters draft, _Update update) => SwitchListTile.adaptive(
  contentPadding: EdgeInsets.zero,
  title: const Text('À la une uniquement'),
  value: draft.featuredOnly,
  onChanged: (value) => update(draft.copyWith(featuredOnly: value)),
);
