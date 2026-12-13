import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../organizers/models.dart';
import 'admin_moderation_repository.dart' show adminPageSize;

/// Organisateurs vus par l'administration (/admin/organizers) : vérification et suspension.
/// L'équipe se lit par la route business (un administrateur y a accès : organizerMembersProvider).
class AdminOrganizersRepository {
  AdminOrganizersRepository(this._api);

  final ApiClient _api;

  static const _base = '/admin/organizers';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  static OrganizerBusiness _parse(Object? json) => OrganizerBusiness.fromJson(json! as Map<String, dynamic>);

  /// `q` : nom (sans accents) ; `level` : 1 à 4 ; status null = tous.
  Future<Paginated<OrganizerBusiness>> list({
    OrganizerStatus? status,
    VerificationLevel? level,
    String? q,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _base,
    item: OrganizerBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'level': level?.value, 'q': q},
    cancelToken: cancelToken,
  );

  Future<OrganizerBusiness> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_one(id), parse: _parse, cancelToken: cancelToken);

  /// Niveau 1 à 4 et note visible par l'organisateur. Niveau ≥ 3 : vérifié (date) ; niveau 4 : vente payante.
  Future<OrganizerBusiness> setVerification(String id, VerificationLevel level, {String? note}) => _api.put(
    '${_one(id)}/verification',
    body: {'level': level.value, 'note': _clean(note)},
    parse: _parse,
  );

  /// Événements retirés du public, ventes et créations bloquées. Motif ≥ 5 caractères.
  Future<OrganizerBusiness> suspend(String id, String reason) =>
      _api.post('${_one(id)}/suspend', body: {'reason': reason.trim()}, parse: _parse);

  Future<OrganizerBusiness> reactivate(String id) => _api.post('${_one(id)}/reactivate', parse: _parse);

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

final adminOrganizersRepositoryProvider = Provider<AdminOrganizersRepository>(
  (ref) => AdminOrganizersRepository(ref.watch(apiClientProvider)),
);

/// Critères de la liste (status null = tous, level null = tous niveaux).
typedef AdminOrganizersQuery = ({OrganizerStatus? status, VerificationLevel? level, String? q, int offset});

final adminOrganizersProvider = FutureProvider.autoDispose
    .family<Paginated<OrganizerBusiness>, AdminOrganizersQuery>((ref, query) {
      ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(adminOrganizersRepositoryProvider)
          .list(
            status: query.status,
            level: query.level,
            q: query.q,
            page: PageRequest(limit: adminPageSize, offset: query.offset),
            cancelToken: cancelToken,
          );
    });

final adminOrganizerProvider = FutureProvider.autoDispose.family<OrganizerBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminOrganizersRepositoryProvider).get(id, cancelToken: cancelToken);
});