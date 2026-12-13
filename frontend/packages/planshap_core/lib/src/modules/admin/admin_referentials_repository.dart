import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../providers.dart';
import 'referential_models.dart';

/// Niveau d'un référentiel : chemin d'administration de ses éléments (PATCH /{id}).
enum ReferentialKind {
  region('/admin/geo/regions'),
  city('/admin/geo/cities'),
  commune('/admin/geo/communes'),
  neighborhood('/admin/geo/neighborhoods'),
  category('/admin/catalog/categories'),
  spaceType('/admin/catalog/space-types'),
  service('/admin/catalog/services'),
  eventCategory('/admin/catalog/event-categories'),
  interest('/admin/catalog/interests');

  const ReferentialKind(this.path);

  final String path;

  String item(String id) => '$path/${Uri.encodeComponent(id)}';
}

/// Référentiels (géographie, catalogue) : listes complètes, création, modification, (dés)activation.
/// Pas de suppression ; nom unique au même niveau (`name_taken`) ; le slug ne change jamais.
class AdminReferentialsRepository {
  AdminReferentialsRepository(this._api);

  final ApiClient _api;

  static List<T> Function(Object?) _list<T>(T Function(Map<String, dynamic>) item) =>
      (json) => [for (final e in json! as List) item(Map<String, dynamic>.from(e as Map))];

  static T Function(Object?) _one<T>(T Function(Map<String, dynamic>) item) =>
      (json) => item(json! as Map<String, dynamic>);

  Future<List<T>> _get<T>(String path, T Function(Map<String, dynamic>) item, {CancelToken? cancelToken}) =>
      _api.get(path, parse: _list(item), cancelToken: cancelToken);

  Future<T> _create<T>(ReferentialKind kind, Map<String, dynamic> body, T Function(Map<String, dynamic>) item) =>
      _api.post(kind.path, body: body, parse: _one(item));

  Future<T> _update<T>(
    ReferentialKind kind,
    String id,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) item,
  ) => _api.patch(kind.item(id), body: body, parse: _one(item));

  /// Désactiver retire l'élément des listes publiques et des formulaires ; ce qui l'utilise ne change pas.
  Future<void> setActive(ReferentialKind kind, String id, bool active) =>
      _api.patch(kind.item(id), body: {'is_active': active}, parse: (_) {});

  // --- Géographie ---

  Future<List<RegionAdmin>> regions({CancelToken? cancelToken}) =>
      _get(ReferentialKind.region.path, RegionAdmin.fromJson, cancelToken: cancelToken);

  Future<RegionAdmin> createRegion(RegionInput input) =>
      _create(ReferentialKind.region, input.toJson(), RegionAdmin.fromJson);

  Future<RegionAdmin> updateRegion(String id, RegionInput input) =>
      _update(ReferentialKind.region, id, input.toJson(), RegionAdmin.fromJson);

  Future<List<CityAdmin>> cities(String regionId, {CancelToken? cancelToken}) => _api.get(
    ReferentialKind.city.path,
    query: {'region_id': regionId},
    parse: _list(CityAdmin.fromJson),
    cancelToken: cancelToken,
  );

  Future<CityAdmin> createCity(CityInput input) => _create(ReferentialKind.city, input.toJson(), CityAdmin.fromJson);

  Future<CityAdmin> updateCity(String id, CityInput input) =>
      _update(ReferentialKind.city, id, input.toJson(), CityAdmin.fromJson);

  Future<List<CommuneAdmin>> communes(String cityId, {CancelToken? cancelToken}) =>
      _get('${ReferentialKind.city.item(cityId)}/communes', CommuneAdmin.fromJson, cancelToken: cancelToken);

  Future<CommuneAdmin> createCommune(String cityId, PlaceInput input) =>
      _create(ReferentialKind.commune, {...input.toJson(), 'city_id': cityId}, CommuneAdmin.fromJson);

  Future<CommuneAdmin> updateCommune(String id, PlaceInput input) =>
      _update(ReferentialKind.commune, id, input.toJson(), CommuneAdmin.fromJson);

  Future<List<NeighborhoodAdmin>> neighborhoods(String communeId, {CancelToken? cancelToken}) => _get(
    '${ReferentialKind.commune.item(communeId)}/neighborhoods',
    NeighborhoodAdmin.fromJson,
    cancelToken: cancelToken,
  );

  Future<NeighborhoodAdmin> createNeighborhood(String communeId, PlaceInput input) =>
      _create(ReferentialKind.neighborhood, {...input.toJson(), 'commune_id': communeId}, NeighborhoodAdmin.fromJson);

  Future<NeighborhoodAdmin> updateNeighborhood(String id, PlaceInput input) =>
      _update(ReferentialKind.neighborhood, id, input.toJson(), NeighborhoodAdmin.fromJson);

  // --- Catalogue ---

  Future<List<CategoryAdmin>> categories({CancelToken? cancelToken}) =>
      _get(ReferentialKind.category.path, CategoryAdmin.fromJson, cancelToken: cancelToken);

  Future<CategoryAdmin> createCategory(CategoryInput input) =>
      _create(ReferentialKind.category, input.toJson(), CategoryAdmin.fromJson);

  Future<CategoryAdmin> updateCategory(String id, CategoryInput input) =>
      _update(ReferentialKind.category, id, input.toJson(), CategoryAdmin.fromJson);

  Future<List<SpaceTypeAdmin>> spaceTypes(String categoryId, {CancelToken? cancelToken}) =>
      _get('${ReferentialKind.category.item(categoryId)}/types', SpaceTypeAdmin.fromJson, cancelToken: cancelToken);

  Future<SpaceTypeAdmin> createSpaceType(String categoryId, SpaceTypeInput input) =>
      _create(ReferentialKind.spaceType, {...input.toJson(), 'category_id': categoryId}, SpaceTypeAdmin.fromJson);

  Future<SpaceTypeAdmin> updateSpaceType(String id, SpaceTypeInput input) =>
      _update(ReferentialKind.spaceType, id, input.toJson(), SpaceTypeAdmin.fromJson);

  Future<List<ServiceAdmin>> services({CancelToken? cancelToken}) =>
      _get(ReferentialKind.service.path, ServiceAdmin.fromJson, cancelToken: cancelToken);

  Future<ServiceAdmin> createService(ServiceInput input) =>
      _create(ReferentialKind.service, input.toJson(), ServiceAdmin.fromJson);

  Future<ServiceAdmin> updateService(String id, ServiceInput input) =>
      _update(ReferentialKind.service, id, input.toJson(), ServiceAdmin.fromJson);

  Future<List<EventCategoryAdmin>> eventCategories({CancelToken? cancelToken}) =>
      _get(ReferentialKind.eventCategory.path, EventCategoryAdmin.fromJson, cancelToken: cancelToken);

  Future<EventCategoryAdmin> createEventCategory(EventCategoryInput input) =>
      _create(ReferentialKind.eventCategory, input.toJson(), EventCategoryAdmin.fromJson);

  Future<EventCategoryAdmin> updateEventCategory(String id, EventCategoryInput input) =>
      _update(ReferentialKind.eventCategory, id, input.toJson(), EventCategoryAdmin.fromJson);

  Future<List<InterestAdmin>> interests({CancelToken? cancelToken}) =>
      _get(ReferentialKind.interest.path, InterestAdmin.fromJson, cancelToken: cancelToken);

  Future<InterestAdmin> createInterest(InterestInput input) =>
      _create(ReferentialKind.interest, input.toJson(), InterestAdmin.fromJson);

  Future<InterestAdmin> updateInterest(String id, InterestInput input) =>
      _update(ReferentialKind.interest, id, input.toJson(), InterestAdmin.fromJson);
}

final adminReferentialsRepositoryProvider = Provider<AdminReferentialsRepository>(
  (ref) => AdminReferentialsRepository(ref.watch(apiClientProvider)),
);

// Listes : relues à la (re)connexion, requête annulée quand l'écran se ferme.

final adminRegionsProvider = FutureProvider.autoDispose<List<RegionAdmin>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).regions(cancelToken: cancelToken);
});

final adminCitiesProvider = FutureProvider.autoDispose.family<List<CityAdmin>, String>((ref, regionId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).cities(regionId, cancelToken: cancelToken);
});

final adminCommunesProvider = FutureProvider.autoDispose.family<List<CommuneAdmin>, String>((ref, cityId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).communes(cityId, cancelToken: cancelToken);
});

final adminNeighborhoodsProvider = FutureProvider.autoDispose.family<List<NeighborhoodAdmin>, String>((ref, communeId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).neighborhoods(communeId, cancelToken: cancelToken);
});

final adminCategoriesProvider = FutureProvider.autoDispose<List<CategoryAdmin>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).categories(cancelToken: cancelToken);
});

final adminSpaceTypesProvider = FutureProvider.autoDispose.family<List<SpaceTypeAdmin>, String>((ref, categoryId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).spaceTypes(categoryId, cancelToken: cancelToken);
});

final adminServicesProvider = FutureProvider.autoDispose<List<ServiceAdmin>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).services(cancelToken: cancelToken);
});

final adminEventCategoriesProvider = FutureProvider.autoDispose<List<EventCategoryAdmin>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).eventCategories(cancelToken: cancelToken);
});

final adminInterestsProvider = FutureProvider.autoDispose<List<InterestAdmin>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminReferentialsRepositoryProvider).interests(cancelToken: cancelToken);
});