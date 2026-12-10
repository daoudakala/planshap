import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../announcements/models.dart';
import '../events/models.dart';
import '../geo/models.dart';
import '../spaces/models.dart';
import 'models.dart';

/// Favoris de l'utilisateur connecté (/me/favorites). Ajout / retrait par id, idempotents (204).
class FavoritesRepository {
  FavoritesRepository(this._api);

  final ApiClient _api;

  static const _base = '/me/favorites';

  Future<FavoritesSummary> summary({CancelToken? cancelToken}) => _api.get(
    '$_base/summary',
    cancelToken: cancelToken,
    parse: (json) =>
        FavoritesSummary.fromJson(Map<String, dynamic>.from(json! as Map)),
  );

  Future<Paginated<SpaceSummary>> spaces({
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/spaces',
    item: SpaceSummary.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  Future<Paginated<EventSummary>> events({
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/events',
    item: EventSummary.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  Future<Paginated<AnnouncementSummary>> announcements({
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/announcements',
    item: AnnouncementSummary.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  Future<Paginated<City>> cities({
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '$_base/cities',
    item: City.fromJson,
    page: page,
    cancelToken: cancelToken,
  );

  String _itemPath(FavoriteKind kind, String id) =>
      '$_base/${kind.path}/${Uri.encodeComponent(id)}';

  Future<void> add(FavoriteKind kind, String id) =>
      _api.put<void>(_itemPath(kind, id), parse: ApiClient.noContent);

  Future<void> remove(FavoriteKind kind, String id) =>
      _api.delete<void>(_itemPath(kind, id), parse: ApiClient.noContent);

  /// Ajoute ou retire selon [favorite].
  Future<void> set(FavoriteKind kind, String id, {required bool favorite}) =>
      favorite ? add(kind, id) : remove(kind, id);
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(ref.watch(apiClientProvider)),
);
