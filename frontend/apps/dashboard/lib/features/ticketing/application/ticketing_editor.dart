import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../../shared/csv.dart';
import '../../../shared/paged_list.dart';

// ---------------------------------------------------------------------------
// Filtres des tableaux, lus depuis l'URL (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// …/orders?status=…&page=…
EventOrdersQuery ordersQueryFromUri(String eventId, Uri uri) {
  final params = uri.queryParameters;
  final status = OrderStatus.values
      .where((s) => s != OrderStatus.unknown && s.wire == params['status'])
      .firstOrNull;
  return (eventId: eventId, status: status, offset: offsetOfPage(params['page'], eventSalesPageSize));
}

/// …/attendees?status=…&q=…&page=…
EventTicketsQuery ticketsQueryFromUri(String eventId, Uri uri) {
  final params = uri.queryParameters;
  final status = TicketStatus.values
      .where((s) => s != TicketStatus.unknown && s.wire == params['status'])
      .firstOrNull;
  final q = params['q']?.trim();
  return (
    eventId: eventId,
    status: status,
    q: (q == null || q.isEmpty) ? null : q,
    offset: offsetOfPage(params['page'], eventSalesPageSize),
  );
}

// ---------------------------------------------------------------------------
// Exports CSV (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// Participants : un billet par ligne.
String attendeesCsv(List<TicketBusiness> tickets) => toCsv([
  ['Code', 'Participant', 'Catégorie', 'Prix (FCFA)', 'Acheteur', 'Commande', 'Statut', 'Émis le', 'Utilisé le'],
  for (final ticket in tickets)
    [
      ticket.code,
      ticket.attendeeName,
      ticket.ticketTypeName,
      '${ticket.price}',
      ticket.buyerName,
      ticket.orderReference,
      ticket.status.label,
      csvDate(ticket.createdAt),
      ticket.usedAt == null ? null : csvDate(ticket.usedAt!),
    ],
]);

/// Commandes : une commande par ligne, avec la décomposition du total.
String ordersCsv(List<TicketOrderBusiness> orders) => toCsv([
  [
    'Référence',
    'Acheteur',
    'Téléphone',
    'E-mail',
    'Billets',
    'Détail',
    'Total (FCFA)',
    'Commission (FCFA)',
    'Frais (FCFA)',
    'Net (FCFA)',
    'Statut',
    'Créée le',
    'Payée le',
  ],
  for (final order in orders)
    [
      order.order.reference,
      order.buyerName,
      order.buyerPhone,
      order.buyerEmail,
      '${order.order.ticketCount}',
      order.order.items.map((item) => '${item.quantity} × ${item.ticketTypeName}').join(', '),
      '${order.order.subtotal}',
      '${order.commissionAmount}',
      '${order.paymentFeeAmount}',
      '${order.netAmount}',
      order.order.status.label,
      csvDate(order.order.createdAt),
      order.order.paidAt == null ? null : csvDate(order.order.paidAt!),
    ],
]);

/// Nom du fichier exporté : `commandes-<slug>.csv`.
String ordersFileName(EventBusiness event) => 'commandes-${event.summary.slug}.csv';

/// Nom du fichier exporté : `participants-<slug>.csv`.
String attendeesFileName(EventBusiness event) => 'participants-${event.summary.slug}.csv';

/// Toutes les commandes du filtre en cours.
Future<List<TicketOrderBusiness>> fetchAllOrders(BusinessTicketingRepository repository, EventOrdersQuery query) =>
    fetchAllPages((page) => repository.orders(query.eventId, status: query.status, page: page));

/// Tous les billets du filtre en cours, page après page.
Future<List<TicketBusiness>> fetchAllTickets(BusinessTicketingRepository repository, EventTicketsQuery query) =>
    fetchAllPages((page) => repository.tickets(query.eventId, status: query.status, q: query.q, page: page));

// ---------------------------------------------------------------------------
// Écritures des catégories de billets
// ---------------------------------------------------------------------------

class TicketTypeEditorState {
  const TicketTypeEditorState({this.busy = false, this.error, this.fieldErrors = const {}});

  final bool busy;
  final ApiException? error;
  final Map<String, String> fieldErrors;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

class TicketTypeEditorController extends Notifier<TicketTypeEditorState> {
  @override
  TicketTypeEditorState build() => const TicketTypeEditorState();

  BusinessTicketingRepository get _repository => ref.read(businessTicketingRepositoryProvider);

  Future<TicketTypeBusiness?> _run(String eventId, Future<TicketTypeBusiness> Function() action) async {
    if (state.busy) return null;
    state = const TicketTypeEditorState(busy: true);
    try {
      final result = await action();
      ref.invalidate(eventTicketTypesProvider(eventId));
      // Prix « À partir de » et « gratuit » recalculés par le backend
      ref.invalidate(myEventProvider(eventId));
      ref.invalidate(myEventsProvider);
      if (ref.mounted) state = const TicketTypeEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) state = TicketTypeEditorState(error: error, fieldErrors: error.fieldErrors);
      return null;
    }
  }

  Future<TicketTypeBusiness?> create(String eventId, TicketTypeInput input) =>
      _run(eventId, () => _repository.createTicketType(eventId, input));

  Future<TicketTypeBusiness?> update(TicketTypeBusiness type, TicketTypeInput input) =>
      _run(type.eventId, () => _repository.updateTicketType(type.id, input));

  Future<TicketTypeBusiness?> setActive(TicketTypeBusiness type, {required bool active}) =>
      _run(type.eventId, () => _repository.setActive(type.id, active: active));

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = TicketTypeEditorState(error: state.error, fieldErrors: {...state.fieldErrors}..remove(field));
  }

  void reset() => state = const TicketTypeEditorState();
}

final ticketTypeEditorProvider = NotifierProvider.autoDispose<TicketTypeEditorController, TicketTypeEditorState>(
  TicketTypeEditorController.new,
);