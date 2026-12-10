import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Annonces des lieux du gestionnaire connecté (/business/announcements). Le backend vérifie
/// à chaque appel que le compte gère le lieu de l'annonce (403 not_space_manager sinon).
class BusinessAnnouncementsRepository {
  BusinessAnnouncementsRepository(this._api);

  final ApiClient _api;

  static const _base = '/business/announcements';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  static AnnouncementBusiness _parse(Object? json) => AnnouncementBusiness.fromJson(json! as Map<String, dynamic>);

  /// Annonces de tous mes lieux (ou d'un lieu), les plus récentes d'abord.
  Future<Paginated<AnnouncementBusiness>> list({
    String? spaceId,
    AnnouncementStatus? status,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _base,
    item: AnnouncementBusiness.fromJson,
    page: page,
    query: {'space_id': spaceId, 'status_filter': status?.wire},
    cancelToken: cancelToken,
  );

  Future<AnnouncementBusiness> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_one(id), parse: _parse, cancelToken: cancelToken);

  /// Brouillon, ou publication immédiate (`publish`). Refus : space_archived, invalid_period,
  /// announcement_incomplete (image, fin dans le futur, lieu publié), validation_error (gratuite avec prix).
  Future<AnnouncementBusiness> create(AnnouncementInput input, {bool publish = false}) =>
      _api.post(_base, body: input.toCreateJson(publish: publish), parse: _parse);

  /// Refus : announcement_removed, invalid_period, invalid_price, announcement_incomplete (image retirée).
  Future<AnnouncementBusiness> update(String id, AnnouncementInput input) =>
      _api.patch(_one(id), body: input.toUpdateJson(), parse: _parse);

  /// Depuis brouillon ou retirée. Refus : invalid_status, announcement_incomplete (details.missing).
  Future<AnnouncementBusiness> publish(String id) => _api.post('${_one(id)}/publish', parse: _parse);

  /// Depuis publiée. Refus : invalid_status.
  Future<AnnouncementBusiness> withdraw(String id) => _api.post('${_one(id)}/withdraw', parse: _parse);
}

final businessAnnouncementsRepositoryProvider = Provider<BusinessAnnouncementsRepository>(
  (ref) => BusinessAnnouncementsRepository(ref.watch(apiClientProvider)),
);

/// Critères de la liste (valeur : sert de clé au provider).
typedef MyAnnouncementsQuery = ({String? spaceId, AnnouncementStatus? status, int offset});

/// Taille d'une page du tableau des annonces.
const myAnnouncementsPageSize = 20;

/// Une page de mes annonces. Relue à la connexion / déconnexion.
final myAnnouncementsProvider = FutureProvider.autoDispose.family<Paginated<AnnouncementBusiness>, MyAnnouncementsQuery>(
  (ref, query) {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    final cancelToken = CancelToken();
    ref.onDispose(cancelToken.cancel);
    return ref
        .watch(businessAnnouncementsRepositoryProvider)
        .list(
          spaceId: query.spaceId,
          status: query.status,
          page: PageRequest(limit: myAnnouncementsPageSize, offset: query.offset),
          cancelToken: cancelToken,
        );
  },
);

/// Une de mes annonces, par identifiant.
final myAnnouncementProvider = FutureProvider.autoDispose.family<AnnouncementBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessAnnouncementsRepositoryProvider).get(id, cancelToken: cancelToken);
});