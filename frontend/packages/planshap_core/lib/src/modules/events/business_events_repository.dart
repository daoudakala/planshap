import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Événements de mes organisateurs (/business/events). Propriétaires et gestionnaires ;
/// le backend vérifie le rôle à chaque appel (403 insufficient_organizer_role, not_organizer_member).
class BusinessEventsRepository {
  BusinessEventsRepository(this._api);

  final ApiClient _api;

  static const _base = '/business/events';

  static String _one(String id) => '$_base/${Uri.encodeComponent(id)}';

  static EventBusiness _parse(Object? json) => EventBusiness.fromJson(json! as Map<String, dynamic>);

  /// Événements d'un organisateur (ou de tous), les plus tardifs d'abord.
  Future<Paginated<EventBusiness>> list({
    String? organizerId,
    EventStatus? status,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _base,
    item: EventBusiness.fromJson,
    page: page,
    query: {'organizer_id': organizerId, 'status_filter': status?.wire},
    cancelToken: cancelToken,
  );

  Future<EventBusiness> get(String id, {CancelToken? cancelToken}) =>
      _api.get(_one(id), parse: _parse, cancelToken: cancelToken);

  /// Brouillon. Refus : organizer_suspended, invalid_venue, 404 lieu PLAN SHAP non publié, validation_error.
  Future<EventBusiness> create(String organizerId, EventInput input) =>
      _api.post(_base, body: input.toCreateJson(organizerId), parse: _parse);

  /// Refus : invalid_status (annulé / clôturé), invalid_period, invalid_venue,
  /// event_incomplete (publié ou en attente qui perdrait une information exigée).
  Future<EventBusiness> update(String id, EventInput input, {required EventInput original}) =>
      _api.patch(_one(id), body: input.toUpdateJson(original), parse: _parse);

  /// Depuis brouillon ou refusé. Refus : invalid_status, organizer_suspended, event_incomplete (details.missing).
  Future<EventBusiness> submit(String id) => _api.post('${_one(id)}/submit', parse: _parse);

  /// Propriétaire seulement (remboursements). Motif ≥ 5 caractères.
  Future<EventBusiness> cancel(String id, String reason) =>
      _api.post('${_one(id)}/cancel', body: {'reason': reason.trim()}, parse: _parse);

  /// Publié et terminé. Refus : invalid_status, event_not_ended.
  Future<EventBusiness> close(String id) => _api.post('${_one(id)}/close', parse: _parse);
}

final businessEventsRepositoryProvider = Provider<BusinessEventsRepository>(
  (ref) => BusinessEventsRepository(ref.watch(apiClientProvider)),
);

/// Critères de la liste (valeur : sert de clé au provider).
typedef MyEventsQuery = ({String organizerId, EventStatus? status, int offset});

/// Taille d'une page du tableau des événements.
const myEventsPageSize = 20;

/// Une page des événements d'un organisateur. Relue à la connexion / déconnexion.
final myEventsProvider = FutureProvider.autoDispose.family<Paginated<EventBusiness>, MyEventsQuery>((ref, query) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessEventsRepositoryProvider)
      .list(
        organizerId: query.organizerId,
        status: query.status,
        page: PageRequest(limit: myEventsPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

/// Un de mes événements, par identifiant.
final myEventProvider = FutureProvider.autoDispose.family<EventBusiness, String>((ref, id) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessEventsRepositoryProvider).get(id, cancelToken: cancelToken);
});