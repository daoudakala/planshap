import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../location/application/zone_controller.dart';

/// Onglets d'Explorer (ordre du prototype). « Annonces » = flux unifié /feed.
enum ExploreTab {
  spaces('spaces', 'Lieux', SearchTarget.spaces),
  events('events', 'Événements', SearchTarget.events),
  feed('feed', 'Annonces', SearchTarget.feed);

  const ExploreTab(this.wire, this.label, this.target);

  /// Valeur du paramètre `tab` (Routes.exploreWith).
  final String wire;
  final String label;
  final SearchTarget target;

  static ExploreTab? fromWire(String? value) => values.where((tab) => tab.wire == value).firstOrNull;
}

// ======================================================================
// Zone → filtres
// ======================================================================

/// Remplace la localisation des filtres par celle de la zone de l'accueil.
/// GPS : position seule (distances + tri « Distance »), sans rayon imposé.
SearchFilters withZone(SearchFilters filters, HomeZone zone) {
  final cleared = filters.copyWith(
    cityId: null,
    communeId: null,
    neighborhoodId: null,
    lat: null,
    lng: null,
    radiusKm: null,
  );
  return switch (zone.mode) {
    ZoneMode.none => cleared,
    ZoneMode.gps => cleared.copyWith(lat: zone.latitude, lng: zone.longitude),
    ZoneMode.place => cleared.copyWith(cityId: zone.cityId, communeId: zone.communeId),
  };
}

// ======================================================================
// Paramètres d'entrée (depuis l'Accueil)
// ======================================================================

class ExploreEntry {
  const ExploreEntry({this.tab, this.category, this.cityId, this.focusSearch = false});

  factory ExploreEntry.fromQuery(Map<String, String> query) => ExploreEntry(
    tab: ExploreTab.fromWire(query['tab']),
    category: query['category'],
    cityId: query['city'],
    focusSearch: query['focus'] == 'search',
  );

  final ExploreTab? tab;

  /// Slug : catégorie de lieux (onglet Lieux) ou d'événements (autres onglets).
  final String? category;
  final String? cityId;
  final bool focusSearch;

  bool get isEmpty => tab == null && category == null && cityId == null && !focusSearch;

  /// Change les filtres (et pas seulement l'onglet ou le focus).
  bool get changesFilters => category != null || cityId != null;
}

/// Filtres d'arrivée : point de départ propre (zone), puis catégorie et/ou ville demandées.
SearchFilters entryFilters(ExploreTab tab, HomeZone zone, ExploreEntry entry) {
  var filters = withZone(const SearchFilters(), zone);

  final cityId = entry.cityId;
  if (cityId != null) {
    // Destination choisie : la ville remplace la ville/commune de la zone (la position reste pour les distances)
    filters = filters.copyWith(cityId: cityId, communeId: null, neighborhoodId: null);
  }

  final category = entry.category;
  if (category != null) {
    filters = tab == ExploreTab.spaces
        ? filters.copyWith(spaceCategorySlug: category)
        : filters.copyWith(categorySlugs: {category});
  }
  return filters;
}

// ======================================================================
// Onglet courant
// ======================================================================

class ExploreTabController extends Notifier<ExploreTab> {
  @override
  ExploreTab build() => ExploreTab.spaces;

  void select(ExploreTab tab) => state = tab;

  /// Arrivée depuis l'Accueil : onglet + filtres propres si une catégorie ou une ville est demandée.
  void openEntry(ExploreEntry entry) {
    final tab = entry.tab ?? state;
    state = tab;
    if (entry.changesFilters) {
      final zone = ref.read(zoneProvider).zone;
      ref.read(exploreFiltersProvider(tab).notifier).apply(entryFilters(tab, zone, entry));
    }
  }
}

final exploreTabProvider = NotifierProvider<ExploreTabController, ExploreTab>(ExploreTabController.new);

// ======================================================================
// Filtres d'un onglet
// ======================================================================

class ExploreFiltersController extends Notifier<SearchFilters> {
  ExploreFiltersController(this.tab);

  final ExploreTab tab;
  Timer? _debounce;

  @override
  SearchFilters build() {
    ref.onDispose(() => _debounce?.cancel());
    // Zone changée depuis l'Accueil : les onglets suivent, sans perdre leurs autres filtres
    ref.listen<HomeZone>(zoneProvider.select((state) => state.zone), (_, zone) => state = withZone(state, zone));
    return withZone(const SearchFilters(), ref.read(zoneProvider).zone);
  }

  /// Saisie : seule la dernière frappe (après 300 ms) part au serveur.
  void setQuery(String text) {
    _debounce?.cancel();
    _debounce = Timer(AppDurations.debounce, () {
      final query = text.trim();
      if (query != (state.q ?? '')) {
        state = state.copyWith(q: query.isEmpty ? null : query);
      }
    });
  }

  // --- Chips de catégories ---

  /// Événements / Annonces : catégories en OU (« Tous » = ensemble vide).
  void setCategories(Set<String> slugs) => state = state.copyWith(categorySlugs: slugs);

  /// Lieux : une seule catégorie ; le type (dépendant de la catégorie) est effacé.
  void selectSpaceCategory(String? slug) {
    if (slug == state.spaceCategorySlug) return;
    state = state.copyWith(spaceCategorySlug: slug, spaceTypeId: null);
  }

  // --- Raccourcis ---

  /// Préréglage de date : re-toucher le chip actif le désélectionne.
  void toggleDatePreset(DatePreset preset) =>
      state = state.copyWith(datePreset: state.datePreset == preset ? null : preset, dateFrom: null, dateTo: null);

  void toggleOpenNow() => state = state.copyWith(openNow: !state.openNow);

  void toggleFeaturedOnly() => state = state.copyWith(featuredOnly: !state.featuredOnly);

  void setFeedKind(FeedKind kind) => state = state.copyWith(feedKind: kind);

  /// null = pertinence (tri par défaut du backend).
  void setSort(SearchSort? sort) => state = state.copyWith(sort: sort);

  // --- Localisation ---

  /// « Partout » : plus de filtre de zone pour cet onglet.
  void searchEverywhere() => state = withZone(state, const HomeZone.none());

  /// Revenir à la zone de l'accueil.
  void useHomeZone() => state = withZone(state, ref.read(zoneProvider).zone);

  // --- Feuille de filtres ---

  /// Brouillon validé dans la feuille de filtres.
  void apply(SearchFilters filters) {
    _debounce?.cancel();
    state = filters;
  }

  /// Tout effacer, puis réappliquer la zone de l'accueil.
  void reset() {
    _debounce?.cancel();
    state = withZone(state.reset(), ref.read(zoneProvider).zone);
  }
}

final exploreFiltersProvider = NotifierProvider.family<ExploreFiltersController, SearchFilters, ExploreTab>(
  ExploreFiltersController.new,
);
