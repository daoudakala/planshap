import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/features/explore/application/explore_filters.dart';
import 'package:planshap_mobile/features/location/application/location_service.dart';
import 'package:planshap_mobile/features/location/application/zone_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoGps extends LocationService {
  @override
  Future<GpsResult> currentPosition() async => const GpsResult.failure(GpsFailure.denied);

  @override
  Future<GpsResult> currentPositionIfAllowed() async => const GpsResult.failure(GpsFailure.denied);
}

const _cocody = LocationOption(
  id: 'cocody',
  level: LocationLevel.commune,
  name: 'Cocody',
  label: 'Cocody, Abidjan',
  cityId: 'abidjan',
);
const _plateau = LocationOption(
  id: 'plateau',
  level: LocationLevel.commune,
  name: 'Plateau',
  label: 'Plateau, Abidjan',
  cityId: 'abidjan',
);

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      locationServiceProvider.overrideWithValue(_NoGps()),
    ],
  );
  await container.read(zoneProvider.notifier).choosePlace(_cocody);
  for (final tab in ExploreTab.values) {
    container.listen(exploreFiltersProvider(tab), (_, _) {});
  }
  container.listen(exploreTabProvider, (_, _) {});
  return container;
}

void main() {
  test('zone de l\'accueil appliquée par défaut, puis suivie par tous les onglets', () async {
    final container = await _container();
    addTearDown(container.dispose);

    expect(container.read(exploreFiltersProvider(ExploreTab.events)).communeId, 'cocody');

    container.read(exploreFiltersProvider(ExploreTab.events).notifier).toggleDatePreset(DatePreset.weekend);
    await container.read(zoneProvider.notifier).choosePlace(_plateau);

    final events = container.read(exploreFiltersProvider(ExploreTab.events));
    expect(events.communeId, 'plateau');
    expect(events.datePreset, DatePreset.weekend); // les autres filtres sont conservés
    expect(container.read(exploreFiltersProvider(ExploreTab.spaces)).communeId, 'plateau');
  });

  test('onglets indépendants', () async {
    final container = await _container();
    addTearDown(container.dispose);

    container.read(exploreFiltersProvider(ExploreTab.events).notifier).setCategories({'concerts'});
    expect(container.read(exploreFiltersProvider(ExploreTab.feed)).categorySlugs, isEmpty);
  });

  test('lieux : changer de catégorie efface le type', () async {
    final container = await _container();
    addTearDown(container.dispose);
    final controller = container.read(exploreFiltersProvider(ExploreTab.spaces).notifier);

    controller.apply(
      container
          .read(exploreFiltersProvider(ExploreTab.spaces))
          .copyWith(spaceCategorySlug: 'restaurants', spaceTypeId: 'maquis'),
    );
    controller.selectSpaceCategory('hotels');

    final filters = container.read(exploreFiltersProvider(ExploreTab.spaces));
    expect(filters.spaceCategorySlug, 'hotels');
    expect(filters.spaceTypeId, isNull);
  });

  test('préréglage de date : re-toucher le désélectionne', () async {
    final container = await _container();
    addTearDown(container.dispose);
    final controller = container.read(exploreFiltersProvider(ExploreTab.events).notifier);

    controller.toggleDatePreset(DatePreset.tonight);
    expect(container.read(exploreFiltersProvider(ExploreTab.events)).datePreset, DatePreset.tonight);
    controller.toggleDatePreset(DatePreset.tonight);
    expect(container.read(exploreFiltersProvider(ExploreTab.events)).datePreset, isNull);
  });

  test('recherche texte : seule la dernière saisie est appliquée, après 300 ms', () async {
    final container = await _container();
    addTearDown(container.dispose);
    final controller = container.read(exploreFiltersProvider(ExploreTab.events).notifier);

    controller.setQuery('ja');
    controller.setQuery('jazz');
    expect(container.read(exploreFiltersProvider(ExploreTab.events)).q, isNull);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(container.read(exploreFiltersProvider(ExploreTab.events)).q, 'jazz');
  });

  test('« Partout » puis retour à la zone', () async {
    final container = await _container();
    addTearDown(container.dispose);
    final controller = container.read(exploreFiltersProvider(ExploreTab.spaces).notifier);

    controller.searchEverywhere();
    expect(container.read(exploreFiltersProvider(ExploreTab.spaces)).communeId, isNull);
    controller.useHomeZone();
    expect(container.read(exploreFiltersProvider(ExploreTab.spaces)).communeId, 'cocody');
  });

  test('arrivée depuis l\'Accueil : onglet + filtres propres', () async {
    final container = await _container();
    addTearDown(container.dispose);

    // Une recherche précédente ne doit pas se mélanger au raccourci « Concerts »
    container.read(exploreFiltersProvider(ExploreTab.events).notifier).toggleDatePreset(DatePreset.tomorrow);

    container
        .read(exploreTabProvider.notifier)
        .openEntry(ExploreEntry.fromQuery({'tab': 'events', 'category': 'concerts'}));

    expect(container.read(exploreTabProvider), ExploreTab.events);
    final filters = container.read(exploreFiltersProvider(ExploreTab.events));
    expect(filters.categorySlugs, {'concerts'});
    expect(filters.datePreset, isNull);
    expect(filters.communeId, 'cocody'); // la zone reste appliquée
  });

  test('destination depuis l\'Accueil : la ville remplace la commune', () {
    const zone = HomeZone.place(_cocody);
    final filters = entryFilters(ExploreTab.spaces, zone, const ExploreEntry(cityId: 'assinie'));
    expect(filters.cityId, 'assinie');
    expect(filters.communeId, isNull);
  });
}
