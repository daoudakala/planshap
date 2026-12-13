import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../providers.dart';
import '../scanning/models.dart' show OrganizerMemberRole;
import 'models.dart';

/// Organisateurs dont le compte fait partie (/business/organizers). Le backend vérifie à chaque
/// appel l'appartenance et le rôle d'équipe (not_organizer_member, insufficient_organizer_role,
/// owner_required). Routes auditées.
class BusinessOrganizersRepository {
  BusinessOrganizersRepository(this._api);

  final ApiClient _api;

  static const _base = '/business/organizers';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  static OrganizerBusiness _parse(Object? json) => OrganizerBusiness.fromJson(json! as Map<String, dynamic>);

  static List<OrganizerMember> _members(Object? json) => [
    for (final item in json! as List) OrganizerMember.fromJson(Map<String, dynamic>.from(item as Map)),
  ];

  /// Mes organisateurs (avec mon rôle), par nom.
  Future<List<OrganizerBusiness>> list({CancelToken? cancelToken}) => _api.get(
    _base,
    parse: (json) => [for (final item in json! as List) _parse(Map<String, dynamic>.from(item as Map))],
    cancelToken: cancelToken,
  );

  Future<OrganizerBusiness> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_one(id), parse: _parse, cancelToken: cancelToken);

  /// « Compléter mon profil organisateur » : le compte devient propriétaire et reçoit le rôle
  /// organizer (relire la session ensuite).
  Future<OrganizerBusiness> create(OrganizerInput input) => _api.post(_base, body: input.toJson(), parse: _parse);

  /// Infos légales : propriétaire seulement (owner_required) ; sur un organisateur vérifié,
  /// leur modification le ramène au niveau 2.
  Future<OrganizerBusiness> update(String id, OrganizerInput input) =>
      _api.patch(_one(id), body: input.toJson(), parse: _parse);

  // --- Équipe ---

  Future<List<OrganizerMember>> members(String id, {CancelToken? cancelToken}) =>
      _api.get('${_one(id)}/members', parse: _members, cancelToken: cancelToken);

  /// Compte existant, par téléphone ou e-mail. Refus : user_not_found, already_member,
  /// owner_required (un gestionnaire n'ajoute que des contrôleurs).
  Future<List<OrganizerMember>> addMember(String id, {required String identifier, required OrganizerMemberRole role}) =>
      _api.post(
        '${_one(id)}/members',
        body: {'identifier': identifier.trim(), 'role': organizerRoleWire(role)},
        parse: _members,
      );

  /// Propriétaire seulement. Refus : last_owner.
  Future<List<OrganizerMember>> updateMemberRole(String id, String userId, OrganizerMemberRole role) => _api.patch(
    '${_one(id)}/members/${Uri.encodeComponent(userId)}',
    body: {'role': organizerRoleWire(role)},
    parse: _members,
  );

  /// Retrait par le propriétaire, ou départ volontaire (liste vide renvoyée). Refus : last_owner.
  Future<List<OrganizerMember>> removeMember(String id, String userId) =>
      _api.delete('${_one(id)}/members/${Uri.encodeComponent(userId)}', parse: _members);
}

final businessOrganizersRepositoryProvider = Provider<BusinessOrganizersRepository>(
  (ref) => BusinessOrganizersRepository(ref.watch(apiClientProvider)),
);

/// Mes organisateurs. Relus à la connexion / déconnexion.
final myOrganizersProvider = FutureProvider.autoDispose<List<OrganizerBusiness>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessOrganizersRepositoryProvider).list(cancelToken: cancelToken);
});

/// Un de mes organisateurs.
final myOrganizerProvider = FutureProvider.autoDispose.family<OrganizerBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessOrganizersRepositoryProvider).get(id, cancelToken: cancelToken);
});

/// Équipe d'un organisateur.
final organizerMembersProvider = FutureProvider.autoDispose.family<List<OrganizerMember>, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessOrganizersRepositoryProvider).members(id, cancelToken: cancelToken);
});