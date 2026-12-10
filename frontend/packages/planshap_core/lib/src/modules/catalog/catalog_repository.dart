import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

/// Lecture d'une liste JSON en modèles.
List<T> Function(Object?) _listOf<T>(
  T Function(Map<String, dynamic>) fromJson,
) =>
    (json) => [
      for (final item in json! as List)
        fromJson(Map<String, dynamic>.from(item as Map)),
    ];

/// Référentiels publics du catalogue.
class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  /// Catégories de lieux (Restaurants, Hôtels…). [homeOnly] : celles de l'accueil.
  Future<List<CatalogCategory>> categories({bool homeOnly = false}) => _api.get(
    '/categories',
    query: {if (homeOnly) 'home': true},
    parse: _listOf(CatalogCategory.fromJson),
  );

  /// Types d'une catégorie (filtre « Type », variable selon la catégorie).
  Future<List<SpaceType>> spaceTypes(String categorySlug) => _api.get(
    '/categories/${Uri.encodeComponent(categorySlug)}',
    parse: (json) {
      final types = (json! as Map)['types'] as List? ?? const [];
      return [
        for (final item in types)
          SpaceType.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    },
  );

  /// Services / équipements (filtre « Services »).
  Future<List<CatalogService>> services() =>
      _api.get('/services', parse: _listOf(CatalogService.fromJson));

  /// Chips Concerts, Soirées…
  Future<List<EventCategory>> eventCategories() =>
      _api.get('/event-categories', parse: _listOf(EventCategory.fromJson));
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

// --- Référentiels stables : chargés une fois par session de l'app ---

/// Toutes les catégories de lieux (Explorer › Lieux), y compris celles absentes de l'accueil.
final spaceCategoriesProvider = FutureProvider<List<CatalogCategory>>(
  (ref) => ref.watch(catalogRepositoryProvider).categories(),
);

final eventCategoriesProvider = FutureProvider<List<EventCategory>>(
  (ref) => ref.watch(catalogRepositoryProvider).eventCategories(),
);

final catalogServicesProvider = FutureProvider<List<CatalogService>>(
  (ref) => ref.watch(catalogRepositoryProvider).services(),
);

/// Types d'une catégorie, par slug (mis en cache pour chaque catégorie consultée).
final spaceTypesProvider = FutureProvider.family<List<SpaceType>, String>(
  (ref, categorySlug) =>
      ref.watch(catalogRepositoryProvider).spaceTypes(categorySlug),
);
