import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:uuid/uuid.dart';

/// Panier d'un événement : quantités par type de billet et noms des participants.
class TicketCartState {
  const TicketCartState({this.quantities = const {}, this.names = const {}, this.isSubmitting = false, this.error});

  final Map<String, int> quantities;

  /// Un nom par billet (positionnel), pour les types qui l'exigent.
  final Map<String, List<String>> names;
  final bool isSubmitting;
  final ApiException? error;

  int quantityOf(String typeId) => quantities[typeId] ?? 0;

  int get ticketCount => quantities.values.fold(0, (sum, q) => sum + q);

  int total(List<TicketTypeSummary> types) => types.fold(0, (sum, type) => sum + type.price * quantityOf(type.id));

  /// Tous les noms exigés sont saisis (2 caractères minimum, comme le backend).
  bool namesComplete(List<TicketTypeSummary> types) {
    for (final type in types) {
      final quantity = quantityOf(type.id);
      if (!type.requiresAttendeeName || quantity == 0) continue;
      final list = names[type.id] ?? const [];
      if (list.length != quantity || list.any((n) => n.trim().length < 2)) return false;
    }
    return true;
  }

  bool canSubmit(List<TicketTypeSummary> types) => !isSubmitting && ticketCount > 0 && namesComplete(types);

  TicketCartState copyWith({
    Map<String, int>? quantities,
    Map<String, List<String>>? names,
    bool? isSubmitting,
    ApiException? error,
    bool clearError = false,
  }) => TicketCartState(
    quantities: quantities ?? this.quantities,
    names: names ?? this.names,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: clearError ? null : (error ?? this.error),
  );
}

class TicketCart extends Notifier<TicketCartState> {
  TicketCart(this.eventId);

  final String eventId;

  /// Clé d'idempotence de la tentative en cours ; effacée dès que le panier change.
  String? _idempotencyKey;

  static const _uuid = Uuid();

  @override
  TicketCartState build() => const TicketCartState();

  void setQuantity(TicketTypeSummary type, int quantity) {
    final value = quantity.clamp(0, type.maxSelectable);
    final quantities = {...state.quantities, type.id: value}..removeWhere((_, q) => q == 0);

    final names = {...state.names};
    if (type.requiresAttendeeName) {
      final current = [...?names[type.id]];
      while (current.length < value) {
        current.add('');
      }
      names[type.id] = current.take(value).toList();
    }

    _idempotencyKey = null;
    state = state.copyWith(quantities: quantities, names: names, clearError: true);
  }

  void setName(String typeId, int index, String value) {
    final list = [...?state.names[typeId]];
    if (index >= list.length) return;
    list[index] = value;
    _idempotencyKey = null;
    state = state.copyWith(names: {...state.names, typeId: list}, clearError: true);
  }

  /// Crée la commande. null si refusée (erreur dans `state.error`).
  Future<TicketOrder?> submit(List<TicketTypeSummary> types) async {
    if (!state.canSubmit(types)) return null;

    final items = [
      for (final type in types)
        if (state.quantityOf(type.id) > 0)
          OrderItemRequest(
            ticketTypeId: type.id,
            quantity: state.quantityOf(type.id),
            attendeeNames: type.requiresAttendeeName
                ? [for (final name in state.names[type.id] ?? const <String>[]) name.trim()]
                : null,
          ),
    ];

    _idempotencyKey ??= _uuid.v4();
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final order = await _create(items);
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      return order;
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(isSubmitting: false, error: error);
      return null;
    }
  }

  Future<TicketOrder> _create(List<OrderItemRequest> items) async {
    final repository = ref.read(ticketingRepositoryProvider);
    try {
      return await repository.createOrder(eventId: eventId, items: items, idempotencyKey: _idempotencyKey!);
    } on ApiException catch (error) {
      if (error.code != TicketingErrorCodes.idempotencyConflict) rethrow;
      // Clé déjà utilisée pour un autre panier : nouvelle clé, un seul nouvel essai.
      _idempotencyKey = _uuid.v4();
      return repository.createOrder(eventId: eventId, items: items, idempotencyKey: _idempotencyKey!);
    }
  }
}

final ticketCartProvider = NotifierProvider.autoDispose.family<TicketCart, TicketCartState, String>(TicketCart.new);
