import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../users/models.dart';
import 'admin_moderation_repository.dart' show adminPageSize;
import 'models.dart';

/// Valeur d'un rôle dans l'API (core/enums.UserRole).
String userRoleWire(UserRole role) => switch (role) {
  UserRole.user => 'user',
  UserRole.spaceManager => 'space_manager',
  UserRole.organizer => 'organizer',
  UserRole.admin => 'admin',
  UserRole.superAdmin => 'super_admin',
  UserRole.unknown => 'unknown',
};

/// Valeur d'un statut de compte dans l'API (core/enums.UserStatus).
String userStatusWire(UserStatus status) => switch (status) {
  UserStatus.active => 'active',
  UserStatus.suspended => 'suspended',
  UserStatus.deactivated => 'deactivated',
  UserStatus.unknown => 'unknown',
};

/// Comptes vus par l'administration (/admin/users) : recherche, suspension, rôles.
/// Règles (super_admin, propre compte, compte supprimé) appliquées par le backend.
class AdminUsersRepository {
  AdminUsersRepository(this._api);

  final ApiClient _api;

  static const _base = '/admin/users';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  static UserAdmin _parse(Object? json) => UserAdmin.fromJson(json! as Map<String, dynamic>);

  /// `q` : nom, e-mail ou téléphone ; role / status null = tous.
  Future<Paginated<UserAdmin>> list({
    String? q,
    UserRole? role,
    UserStatus? status,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _base,
    item: UserAdmin.fromJson,
    page: page,
    query: {
      'q': q,
      'role': role == null ? null : userRoleWire(role),
      'status_filter': status == null ? null : userStatusWire(status),
    },
    cancelToken: cancelToken,
  );

  Future<UserAdmin> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_one(id), parse: _parse, cancelToken: cancelToken);

  /// Actif ou suspendu (la suspension déconnecte tous les appareils ; motif gardé par le journal d'audit).
  Future<UserAdmin> setStatus(String id, UserStatus status, {String? reason}) {
    final trimmed = reason?.trim();
    return _api.put(
      '${_one(id)}/status',
      body: {'status': userStatusWire(status), 'reason': trimmed == null || trimmed.isEmpty ? null : trimmed},
      parse: _parse,
    );
  }

  /// Rôles complets du compte (« user » est toujours conservé par le backend).
  Future<UserAdmin> setRoles(String id, List<UserRole> roles) => _api.put(
    '${_one(id)}/roles',
    body: {
      'roles': [
        for (final role in roles)
          if (role != UserRole.unknown) userRoleWire(role),
      ],
    },
    parse: _parse,
  );
}

final adminUsersRepositoryProvider = Provider<AdminUsersRepository>(
  (ref) => AdminUsersRepository(ref.watch(apiClientProvider)),
);

/// Critères de la liste (role / status null = tous).
typedef AdminUsersQuery = ({String? q, UserRole? role, UserStatus? status, int offset});

final adminUsersProvider = FutureProvider.autoDispose.family<Paginated<UserAdmin>, AdminUsersQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminUsersRepositoryProvider)
      .list(
        q: query.q,
        role: query.role,
        status: query.status,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

final adminUserProvider = FutureProvider.autoDispose.family<UserAdmin, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminUsersRepositoryProvider).get(id, cancelToken: cancelToken);
});