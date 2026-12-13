import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';

String? _id(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

// ---------------------------------------------------------------------------
// Géographie : colonnes ouvertes dans l'adresse
// ---------------------------------------------------------------------------

/// Région, ville et commune ouvertes (une ville sans région, une commune sans ville sont ignorées).
typedef GeoSelection = ({String? regionId, String? cityId, String? communeId});

GeoSelection geoSelectionFromUri(Uri uri) {
  final params = uri.queryParameters;
  final region = _id(params['region']);
  final city = region == null ? null : _id(params['city']);
  final commune = city == null ? null : _id(params['commune']);
  return (regionId: region, cityId: city, communeId: commune);
}

String adminGeoLocation(GeoSelection selection) =>
    Routes.adminGeoWith(region: selection.regionId, city: selection.cityId, commune: selection.communeId);

// ---------------------------------------------------------------------------
// Catalogue : onglet et catégorie ouverte dans l'adresse
// ---------------------------------------------------------------------------

enum CatalogTab {
  categories('categories', 'Catégories de lieux', Icons.storefront_outlined),
  services('services', 'Services', Icons.room_service_outlined),
  eventCategories('event-categories', 'Catégories d’événements', Icons.event_outlined),
  interests('interests', 'Centres d’intérêt', Icons.interests_outlined);

  const CatalogTab(this.param, this.label, this.icon);

  final String param;
  final String label;
  final IconData icon;
}

/// Onglet (défaut : catégories de lieux) ; catégorie ouverte seulement dans cet onglet.
typedef CatalogSelection = ({CatalogTab tab, String? categoryId});

CatalogSelection catalogSelectionFromUri(Uri uri) {
  final params = uri.queryParameters;
  final tab = CatalogTab.values.where((t) => t.param == params['tab']).firstOrNull ?? CatalogTab.categories;
  return (tab: tab, categoryId: tab == CatalogTab.categories ? _id(params['category']) : null);
}

String adminCatalogLocation(CatalogSelection selection) => Routes.adminCatalogWith(
  tab: selection.tab == CatalogTab.categories ? null : selection.tab.param,
  category: selection.tab == CatalogTab.categories ? selection.categoryId : null,
);

// ---------------------------------------------------------------------------
// Saisie
// ---------------------------------------------------------------------------

/// Ordre d'affichage : vide = 0 ; null si ce n'est pas un entier positif.
int? parseSortOrder(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 0;
  final number = int.tryParse(trimmed);
  return number == null || number < 0 ? null : number;
}

/// Couleur #RRGGBB → Color (null si invalide).
Color? colorFromHex(String? value) {
  if (value == null || !isHexColor(value)) return null;
  return Color(int.parse('FF${value.trim().substring(1)}', radix: 16));
}

/// Teintes proposées pour les catégories (saisie libre #RRGGBB possible).
const referentialColors = [
  '#D75639',
  '#E8913A',
  '#E3B23C',
  '#4C9A6A',
  '#2E8C8C',
  '#3B7DD8',
  '#6B5BD2',
  '#B8477A',
  '#8D6E63',
  '#546E7A',
];

/// Clés d'icônes connues de l'app (même table que le mobile).
List<String> get referentialIconKeys => catalogIcons.keys.toList();

// ---------------------------------------------------------------------------
// Relecture après une modification
// ---------------------------------------------------------------------------

/// Relit les listes admin et les référentiels publics (formulaires Business, sélecteurs).
void refreshReferentials(WidgetRef ref) {
  ref
    ..invalidate(adminRegionsProvider)
    ..invalidate(adminCitiesProvider)
    ..invalidate(adminCommunesProvider)
    ..invalidate(adminNeighborhoodsProvider)
    ..invalidate(adminCategoriesProvider)
    ..invalidate(adminSpaceTypesProvider)
    ..invalidate(adminServicesProvider)
    ..invalidate(adminEventCategoriesProvider)
    ..invalidate(adminInterestsProvider)
    ..invalidate(locationOptionsProvider)
    ..invalidate(citiesProvider)
    ..invalidate(communesProvider)
    ..invalidate(neighborhoodsProvider)
    ..invalidate(spaceCategoriesProvider)
    ..invalidate(spaceTypesProvider)
    ..invalidate(catalogServicesProvider)
    ..invalidate(eventCategoriesProvider);
}