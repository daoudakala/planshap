import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Lieux du gestionnaire connecté (/business/spaces). Le backend vérifie à chaque appel
/// que le compte gère le lieu (403 not_space_manager sinon).
class BusinessSpacesRepository {
  BusinessSpacesRepository(this._api);

  final ApiClient _api;

  static const _base = '/business/spaces';

  static String _space(String id) => '$_base/${Uri.encodeComponent(id)}';

  static SpaceBusiness _parse(Object? json) => SpaceBusiness.fromJson(json! as Map<String, dynamic>);

  static List<SpaceMedia> _gallery(Object? json) => [
    for (final item in json! as List) SpaceMedia.fromJson(Map<String, dynamic>.from(item as Map)),
  ];

  /// Mes lieux (hors archivés), les plus récemment modifiés d'abord.
  Future<Paginated<SpaceBusiness>> list({PageRequest page = const PageRequest(), CancelToken? cancelToken}) =>
      _api.getPage(_base, item: SpaceBusiness.fromJson, page: page, cancelToken: cancelToken);

  Future<SpaceBusiness> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_space(id), parse: _parse, cancelToken: cancelToken);

  /// Crée la fiche en brouillon ; le compte en devient propriétaire.
  Future<SpaceBusiness> create(SpaceInput input) => _api.post(_base, body: input.toJson(), parse: _parse);

  /// Fiche complète envoyée (voir SpaceInput). Refus possibles : space_archived,
  /// space_incomplete (fiche publiée ou en attente qui perdrait un champ exigé).
  Future<SpaceBusiness> update(String id, SpaceInput input) =>
      _api.patch(_space(id), body: input.toJson(), parse: _parse);

  /// Soumission à validation. Refus : invalid_status, space_incomplete (details.missing).
  Future<SpaceBusiness> submit(String id) => _api.post('${_space(id)}/submit', parse: _parse);

  // --- Galerie (20 photos au maximum : gallery_full) ---

  Future<List<SpaceMedia>> addMedia(String id, {required String url, String? caption}) =>
      _api.post('${_space(id)}/media', body: {'url': url, 'caption': caption}, parse: _gallery);

  Future<List<SpaceMedia>> deleteMedia(String id, String mediaId) =>
      _api.delete('${_space(id)}/media/${Uri.encodeComponent(mediaId)}', parse: _gallery);

  /// Nouvel ordre : chaque photo exactement une fois (invalid_media_order sinon).
  Future<List<SpaceMedia>> reorderMedia(String id, List<String> mediaIds) =>
      _api.put('${_space(id)}/media/order', body: {'media_ids': mediaIds}, parse: _gallery);
}

final businessSpacesRepositoryProvider = Provider<BusinessSpacesRepository>(
  (ref) => BusinessSpacesRepository(ref.watch(apiClientProvider)),
);

/// Un gestionnaire a peu de lieux : une page de 50 suffit (pas de pagination à l'écran).
const mySpacesPage = PageRequest(limit: 50);

/// Mes lieux. Relu à la connexion / déconnexion.
final mySpacesProvider = FutureProvider.autoDispose<Paginated<SpaceBusiness>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessSpacesRepositoryProvider).list(page: mySpacesPage, cancelToken: cancelToken);
});

/// Un de mes lieux, par identifiant.
final mySpaceProvider = FutureProvider.autoDispose.family<SpaceBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessSpacesRepositoryProvider).get(id, cancelToken: cancelToken);
});