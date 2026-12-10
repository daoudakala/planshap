import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

/// Référentiel géographique (public).
class GeoRepository {
  GeoRepository(this._api);

  final ApiClient _api;

  /// Sélecteur unifié « Choisir une ville / commune ».
  Future<List<LocationOption>> locations() => _api.get(
    '/geo/locations',
    parse: (json) => [
      for (final item in json! as List)
        LocationOption.fromJson(Map<String, dynamic>.from(item as Map)),
    ],
  );
}

final geoRepositoryProvider = Provider<GeoRepository>(
  (ref) => GeoRepository(ref.watch(apiClientProvider)),
);

/// Options du sélecteur, chargées une fois par session de l'app (référentiel stable).
final locationOptionsProvider = FutureProvider<List<LocationOption>>(
  (ref) => ref.watch(geoRepositoryProvider).locations(),
);
