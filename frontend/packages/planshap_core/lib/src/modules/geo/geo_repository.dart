import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

/// Référentiel géographique (public).
class GeoRepository {
  GeoRepository(this._api);

  final ApiClient _api;

  static List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) item) => [
    for (final entry in json! as List) item(Map<String, dynamic>.from(entry as Map)),
  ];

  /// Sélecteur unifié « Choisir une ville / commune ».
  Future<List<LocationOption>> locations() =>
      _api.get('/geo/locations', parse: (json) => _list(json, LocationOption.fromJson));

  /// Toutes les villes (formulaire de lieu : liste « Ville »).
  Future<List<City>> cities() => _api.get('/geo/cities', parse: (json) => _list(json, City.fromJson));

  /// Communes d'une ville (liste liée « Commune »).
  Future<List<Commune>> communes(String cityId) => _api.get(
    '/geo/cities/${Uri.encodeComponent(cityId)}/communes',
    parse: (json) => _list(json, Commune.fromJson),
  );

  /// Quartiers d'une commune (liste liée « Quartier »).
  Future<List<Neighborhood>> neighborhoods(String communeId) => _api.get(
    '/geo/communes/${Uri.encodeComponent(communeId)}/neighborhoods',
    parse: (json) => _list(json, Neighborhood.fromJson),
  );
}

final geoRepositoryProvider = Provider<GeoRepository>(
  (ref) => GeoRepository(ref.watch(apiClientProvider)),
);

/// Options du sélecteur, chargées une fois par session de l'app (référentiel stable).
final locationOptionsProvider = FutureProvider<List<LocationOption>>(
  (ref) => ref.watch(geoRepositoryProvider).locations(),
);

/// Villes, chargées une fois (référentiel stable).
final citiesProvider = FutureProvider<List<City>>((ref) => ref.watch(geoRepositoryProvider).cities());

/// Communes d'une ville, gardées en mémoire tant que l'app tourne (référentiel stable).
final communesProvider = FutureProvider.family<List<Commune>, String>(
  (ref, cityId) => ref.watch(geoRepositoryProvider).communes(cityId),
);

/// Quartiers d'une commune.
final neighborhoodsProvider = FutureProvider.family<List<Neighborhood>, String>(
  (ref, communeId) => ref.watch(geoRepositoryProvider).neighborhoods(communeId),
);