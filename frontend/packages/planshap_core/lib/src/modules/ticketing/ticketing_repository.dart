import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

Map<String, dynamic> _map(Object? json) => Map<String, dynamic>.from(json! as Map);

/// Billetterie : types de billets (public), commandes, paiement, billets (compte requis).
class TicketingRepository {
  TicketingRepository(this._api);

  final ApiClient _api;

  String _id(String id) => Uri.encodeComponent(id);

  // --- Public ---

  /// GET /events/{event_id}/ticket-types. Liste vide = pas de billetterie en ligne.
  Future<List<TicketTypeSummary>> ticketTypes(String eventId, {CancelToken? cancelToken}) =>
      _api.get<List<TicketTypeSummary>>(
        '/events/${_id(eventId)}/ticket-types',
        parse: (data) => [for (final item in data as List<Object?>) TicketTypeSummary.fromJson(_map(item))],
        cancelToken: cancelToken,
      );

  // --- Commandes ---

  /// POST /orders : réserve les places (expiration) ou émet directement les billets (gratuit).
  /// Même [idempotencyKey] → même commande (double appui, nouvel essai après coupure).
  Future<TicketOrder> createOrder({
    required String eventId,
    required List<OrderItemRequest> items,
    required String idempotencyKey,
  }) => _api.post(
    '/orders',
    body: {
      'event_id': eventId,
      'items': [for (final item in items) item.toJson()],
      'idempotency_key': idempotencyKey,
    },
    parse: (json) => TicketOrder.fromJson(_map(json)),
  );

  Future<Paginated<TicketOrder>> myOrders({PageRequest page = const PageRequest(), CancelToken? cancelToken}) =>
      _api.getPage('/me/orders', item: TicketOrder.fromJson, page: page, cancelToken: cancelToken);

  Future<TicketOrder> order(String orderId, {CancelToken? cancelToken}) =>
      _api.get('/me/orders/${_id(orderId)}', cancelToken: cancelToken, parse: (json) => TicketOrder.fromJson(_map(json)));

  /// Annulation avant paiement : places libérées immédiatement.
  Future<TicketOrder> cancelOrder(String orderId) =>
      _api.post('/me/orders/${_id(orderId)}/cancel', parse: (json) => TicketOrder.fromJson(_map(json)));

  // --- Paiement ---

  /// POST /me/orders/{id}/pay : renvoie checkout_url à ouvrir.
  Future<PaymentInit> pay(String orderId) =>
      _api.post('/me/orders/${_id(orderId)}/pay', parse: (json) => PaymentInit.fromJson(_map(json)));

  /// GET /me/orders/{id}/payment : au retour de la page de paiement, puis toutes les quelques secondes.
  Future<PaymentState> paymentStatus(String orderId, {CancelToken? cancelToken}) => _api.get(
    '/me/orders/${_id(orderId)}/payment',
    cancelToken: cancelToken,
    parse: (json) => PaymentState.fromJson(_map(json)),
  );

  // --- Billets ---

  Future<Paginated<Ticket>> myTickets({
    TicketScope scope = TicketScope.upcoming,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    '/me/tickets',
    item: Ticket.fromJson,
    page: page,
    query: {'scope': scope.wire},
    cancelToken: cancelToken,
  );

  Future<Ticket> ticket(String ticketId, {CancelToken? cancelToken}) =>
      _api.get('/me/tickets/${_id(ticketId)}', cancelToken: cancelToken, parse: (json) => Ticket.fromJson(_map(json)));
}

final ticketingRepositoryProvider = Provider<TicketingRepository>(
  (ref) => TicketingRepository(ref.watch(apiClientProvider)),
);

/// Types de billets d'un événement, par id. Chargés à part de la fiche :
/// un échec ici n'empêche pas l'affichage de l'événement.
final ticketTypesProvider = FutureProvider.autoDispose.family<List<TicketTypeSummary>, String>((ref, eventId) {
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(ticketingRepositoryProvider).ticketTypes(eventId, cancelToken: cancelToken);
});