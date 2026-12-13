import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

/// Billetterie d'un événement côté organisateur (/business/…). Propriétaires et gestionnaires ;
/// événement annulé ou clôturé : écritures refusées (invalid_status).
class BusinessTicketingRepository {
  BusinessTicketingRepository(this._api);

  final ApiClient _api;

  static String _event(String eventId) => '/business/events/${Uri.encodeComponent(eventId)}';

  static String _type(String id) => '/business/ticket-types/${Uri.encodeComponent(id)}';

  static TicketTypeBusiness _parseType(Object? json) => TicketTypeBusiness.fromJson(json! as Map<String, dynamic>);

  /// Catégories de l'événement (actives et retirées), dans l'ordre d'affichage.
  Future<List<TicketTypeBusiness>> ticketTypes(String eventId, {CancelToken? cancelToken}) => _api.get(
    '${_event(eventId)}/ticket-types',
    parse: (data) => [for (final item in data! as List) TicketTypeBusiness.fromJson(item as Map<String, dynamic>)],
    cancelToken: cancelToken,
  );

  /// Refus : organizer_not_verified (prix > 0 sous le niveau 4), capacity_exceeded, invalid_period.
  Future<TicketTypeBusiness> createTicketType(String eventId, TicketTypeInput input) =>
      _api.post('${_event(eventId)}/ticket-types', body: input.toJson(), parse: _parseType);

  /// Refus : price_locked, quantity_too_low, capacity_exceeded, organizer_not_verified, invalid_period.
  Future<TicketTypeBusiness> updateTicketType(String id, TicketTypeInput input) =>
      _api.patch(_type(id), body: input.toJson(), parse: _parseType);

  /// Retrait de la vente / remise en vente (jauge contrôlée : capacity_exceeded).
  Future<TicketTypeBusiness> setActive(String id, {required bool active}) =>
      _api.patch(_type(id), body: {'is_active': active}, parse: _parseType);

  /// Commandes de l'événement (décomposition financière), les plus récentes d'abord.
  Future<Paginated<TicketOrderBusiness>> orders(
    String eventId, {
    OrderStatus? status,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '${_event(eventId)}/orders',
    item: TicketOrderBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire},
    cancelToken: cancelToken,
  );

  /// Billets émis ; `q` : code, participant ou acheteur.
  Future<Paginated<TicketBusiness>> tickets(
    String eventId, {
    TicketStatus? status,
    String? q,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '${_event(eventId)}/tickets',
    item: TicketBusiness.fromJson,
    page: page,
    query: {'status_filter': status?.wire, 'q': q},
    cancelToken: cancelToken,
  );
}

final businessTicketingRepositoryProvider = Provider<BusinessTicketingRepository>(
  (ref) => BusinessTicketingRepository(ref.watch(apiClientProvider)),
);

/// Catégories de billets d'un événement.
final eventTicketTypesProvider = FutureProvider.autoDispose.family<List<TicketTypeBusiness>, String>((ref, eventId) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(businessTicketingRepositoryProvider).ticketTypes(eventId, cancelToken: cancelToken);
});

/// Taille d'une page des tableaux commandes / participants.
const eventSalesPageSize = 20;

/// Critères du tableau des commandes (valeur : clé du provider).
typedef EventOrdersQuery = ({String eventId, OrderStatus? status, int offset});

final eventOrdersProvider = FutureProvider.autoDispose.family<Paginated<TicketOrderBusiness>, EventOrdersQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessTicketingRepositoryProvider)
      .orders(
        query.eventId,
        status: query.status,
        page: PageRequest(limit: eventSalesPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});

/// Critères du tableau des participants (valeur : clé du provider).
typedef EventTicketsQuery = ({String eventId, TicketStatus? status, String? q, int offset});

final eventTicketsProvider = FutureProvider.autoDispose.family<Paginated<TicketBusiness>, EventTicketsQuery>((
  ref,
  query,
) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref
      .watch(businessTicketingRepositoryProvider)
      .tickets(
        query.eventId,
        status: query.status,
        q: query.q,
        page: PageRequest(limit: eventSalesPageSize, offset: query.offset),
        cancelToken: cancelToken,
      );
});