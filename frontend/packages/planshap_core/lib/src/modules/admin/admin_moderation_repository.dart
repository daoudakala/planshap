import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import '../events/models.dart';
import '../spaces/models.dart';
import '../users/models.dart';
import 'models.dart';

/// Validation et modération des événements et des lieux (/admin/events, /admin/spaces).
/// Réservé aux administrateurs. Le backend reste juge des transitions (refus invalid_status,
/// event_incomplete / space_incomplete avec details.missing).
class AdminModerationRepository {
  AdminModerationRepository(this._api);

  final ApiClient _api;

  static const _events = '/admin/events';
  static const _spaces = '/admin/spaces';

  static String _event(String id) => '$_events/${Uri.encodeComponent(id)}';
  static String _space(String id) => '$_spaces/${Uri.encodeComponent(id)}';

  static EventBusiness _parseEvent(Object? json) => EventBusiness.fromJson(json! as Map<String, dynamic>);
  static SpaceBusiness _parseSpace(Object? json) => SpaceBusiness.fromJson(json! as Map<String, dynamic>);

  /// Date de fin de mise à la une (null = retirer), envoyée en UTC.
  static Map<String, Object?> _featured(DateTime? until) => {'featured_until': until?.toUtc().toIso8601String()};

  // --- Événements ---

  /// Tous statuts (null) ou un statut ; `q` : titre ; `organizerId` : événements d'un organisateur.
  Future<Paginated<EventBusiness>> events({
    EventStatus? status,
    String? q,
    String? organizerId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _events,
    item: EventBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'q': q, 'organizer_id': organizerId},
    cancelToken: cancelToken,
  );

  Future<EventBusiness> event(String id, {CancelToken? cancelToken}) =>
      _api.get(_event(id), parse: _parseEvent, cancelToken: cancelToken);

  /// Depuis en attente (fiche complète exigée) ou suspendu. Refus : invalid_status,
  /// event_incomplete, organizer_suspended.
  Future<EventBusiness> publishEvent(String id) => _api.post('${_event(id)}/publish', parse: _parseEvent);

  /// En attente seulement. Motif ≥ 5 caractères.
  Future<EventBusiness> rejectEvent(String id, String reason) =>
      _api.post('${_event(id)}/reject', body: {'reason': reason.trim()}, parse: _parseEvent);

  /// Publié seulement : retiré du public, ventes arrêtées.
  Future<EventBusiness> suspendEvent(String id) => _api.post('${_event(id)}/suspend', parse: _parseEvent);

  /// Événement ensuite figé ; les acheteurs sont à rembourser (finance). Motif ≥ 5 caractères.
  Future<EventBusiness> cancelEvent(String id, String reason) =>
      _api.post('${_event(id)}/cancel', body: {'reason': reason.trim()}, parse: _parseEvent);

  Future<EventBusiness> closeEvent(String id) => _api.post('${_event(id)}/close', parse: _parseEvent);

  /// Publié seulement (sauf pour retirer : `until` null).
  Future<EventBusiness> setEventFeatured(String id, DateTime? until) =>
      _api.put('${_event(id)}/featured', body: _featured(until), parse: _parseEvent);

  // --- Lieux ---

  /// Tous statuts (null) ou un statut ; `q` : nom (sans accents) ; les plus récemment modifiés d'abord.
  Future<Paginated<SpaceBusiness>> spaces({
    SpaceStatus? status,
    String? q,
    String? cityId,
    String? categoryId,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _spaces,
    item: SpaceBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'q': q, 'city_id': cityId, 'category_id': categoryId},
    cancelToken: cancelToken,
  );

  Future<SpaceBusiness> space(String id, {CancelToken? cancelToken}) =>
      _api.get(_space(id), parse: _parseSpace, cancelToken: cancelToken);

  /// Refus : invalid_status (publié, archivé), space_incomplete (details.missing).
  Future<SpaceBusiness> publishSpace(String id) => _api.post('${_space(id)}/publish', parse: _parseSpace);

  /// En attente seulement. Motif ≥ 5 caractères.
  Future<SpaceBusiness> rejectSpace(String id, String reason) =>
      _api.post('${_space(id)}/reject', body: {'reason': reason.trim()}, parse: _parseSpace);

  Future<SpaceBusiness> suspendSpace(String id) => _api.post('${_space(id)}/suspend', parse: _parseSpace);

  /// Définitif : le lieu n'est plus modifiable ni publiable.
  Future<SpaceBusiness> archiveSpace(String id) => _api.post('${_space(id)}/archive', parse: _parseSpace);

  Future<SpaceBusiness> setSpaceFeatured(String id, DateTime? until) =>
      _api.put('${_space(id)}/featured', body: _featured(until), parse: _parseSpace);

  // --- Équipe d'un lieu ---

  Future<List<SpaceManagerItem>> spaceManagers(String spaceId, {CancelToken? cancelToken}) => _api.get(
    '${_space(spaceId)}/managers',
    parse: (json) => [
      for (final item in json! as List) SpaceManagerItem.fromJson(Map<String, dynamic>.from(item as Map)),
    ],
    cancelToken: cancelToken,
  );

  /// Ajout ou changement de rôle. Refus : not_space_manager (compte non Établissement),
  /// last_owner (le dernier propriétaire ne repasse pas éditeur), 404.
  Future<void> setSpaceManager(String spaceId, String userId, SpaceManagerRole role) => _api.post(
    '${_space(spaceId)}/managers',
    body: {'user_id': userId, 'role': role.wire},
    parse: ApiClient.noContent,
  );

  /// Refus : last_owner, 404.
  Future<void> removeSpaceManager(String spaceId, String userId) => _api.delete(
    '${_space(spaceId)}/managers/${Uri.encodeComponent(userId)}',
    parse: ApiClient.noContent,
  );

  /// Comptes Établissement trouvés par nom, téléphone ou e-mail (ajout à l'équipe d'un lieu).
  Future<Paginated<User>> searchSpaceManagers(String q, {CancelToken? cancelToken}) => _api.getPage(
    '/admin/users',
    item: User.fromJson,
    page: const PageRequest(limit: 10),
    query: {'q': q, 'role': 'space_manager', 'status_filter': 'active'},
    cancelToken: cancelToken,
  );
}

final adminModerationRepositoryProvider = Provider<AdminModerationRepository>(
  (ref) => AdminModerationRepository(ref.watch(apiClientProvider)),
);

/// Taille d'une page des listes de l'administration.
const adminPageSize = 20;

/// Critères de la liste des événements (status null = tous ; organizerId : un seul organisateur).
typedef AdminEventsQuery = ({EventStatus? status, String? q, String? organizerId, int offset});

/// Critères de la liste des lieux (status null = tous).
typedef AdminSpacesQuery = ({SpaceStatus? status, String? q, String? cityId, String? categoryId, int offset});

final adminEventsProvider = FutureProvider.autoDispose.family<Paginated<EventBusiness>, AdminEventsQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminModerationRepositoryProvider)
      .events(
        status: query.status,
        q: query.q,
        organizerId: query.organizerId,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

final adminEventProvider = FutureProvider.autoDispose.family<EventBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminModerationRepositoryProvider).event(id, cancelToken: cancelToken);
});

final adminSpacesProvider = FutureProvider.autoDispose.family<Paginated<SpaceBusiness>, AdminSpacesQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(adminModerationRepositoryProvider)
      .spaces(
        status: query.status,
        q: query.q,
        cityId: query.cityId,
        categoryId: query.categoryId,
        page: PageRequest(limit: adminPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

final adminSpaceProvider = FutureProvider.autoDispose.family<SpaceBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminModerationRepositoryProvider).space(id, cancelToken: cancelToken);
});

final adminSpaceManagersProvider = FutureProvider.autoDispose.family<List<SpaceManagerItem>, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(adminModerationRepositoryProvider).spaceManagers(id, cancelToken: cancelToken);
});