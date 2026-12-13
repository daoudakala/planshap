import 'package:freezed_annotation/freezed_annotation.dart';

import '../../json_helpers.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ---------------------------------------------------------------------------
// Enums (core/enums.py)
// ---------------------------------------------------------------------------

// Availability (ticketing/schemas.py)
enum TicketAvailability {
  @JsonValue('available')
  available('available', 'En vente'),
  @JsonValue('low')
  low('low', 'Dernières places'),
  @JsonValue('sold_out')
  soldOut('sold_out', 'Complet'),
  @JsonValue('not_started')
  notStarted('not_started', 'Bientôt en vente'),
  @JsonValue('ended')
  ended('ended', 'Vente terminée'),
  unknown('unknown', 'Indisponible');

  const TicketAvailability(this.wire, this.label);

  final String wire;
  final String label;

  /// Achat possible (le serveur reste juge au moment de la commande).
  bool get isOnSale => this == available || this == low;
}

// OrderStatus
enum OrderStatus {
  @JsonValue('pending')
  pending('pending', 'En attente de paiement'),
  @JsonValue('paid')
  paid('paid', 'Payée'),
  @JsonValue('expired')
  expired('expired', 'Expirée'),
  @JsonValue('failed')
  failed('failed', 'Paiement échoué'),
  @JsonValue('cancelled')
  cancelled('cancelled', 'Annulée'),
  @JsonValue('refunded')
  refunded('refunded', 'Remboursée'),
  unknown('unknown', 'Inconnu');

  const OrderStatus(this.wire, this.label);

  final String wire;
  final String label;

  /// Plus rien ne bougera sans action de l'acheteur.
  bool get isFinal => this != pending;
}

// TicketStatus (cahier des charges §20)
enum TicketStatus {
  @JsonValue('valid')
  valid('valid', 'Valide'),
  @JsonValue('used')
  used('used', 'Utilisé'),
  @JsonValue('cancelled')
  cancelled('cancelled', 'Annulé'),
  @JsonValue('refunded')
  refunded('refunded', 'Remboursé'),
  @JsonValue('expired')
  expired('expired', 'Expiré'),
  unknown('unknown', 'Indisponible');

  const TicketStatus(this.wire, this.label);

  final String wire;
  final String label;
}

// PaymentStatus
enum PaymentStatus {
  @JsonValue('initiated')
  initiated('initiated', 'En cours'),
  @JsonValue('succeeded')
  succeeded('succeeded', 'Confirmé'),
  @JsonValue('failed')
  failed('failed', 'Refusé'),
  @JsonValue('refunded')
  refunded('refunded', 'Remboursé'),
  unknown('unknown', 'Inconnu');

  const PaymentStatus(this.wire, this.label);

  final String wire;
  final String label;
}

// TicketScope (ticketing/router.py) — paramètre `scope` de /me/tickets.
enum TicketScope {
  upcoming('upcoming'),
  past('past'),
  all('all');

  const TicketScope(this.wire);

  final String wire;
}

/// Codes d'erreur métier de la billetterie (ApiException.code).
abstract final class TicketingErrorCodes {
  static const tooManyPendingOrders = 'too_many_pending_orders';
  static const idempotencyConflict = 'idempotency_conflict';
}

// ---------------------------------------------------------------------------
// Types de billets (public)
// ---------------------------------------------------------------------------

// TicketTypePublicOut — écran « Choisir les billets » et fiche événement.
@freezed
abstract class TicketTypeSummary with _$TicketTypeSummary {
  const TicketTypeSummary._();

  const factory TicketTypeSummary({
    required String id,
    required String name,
    String? description,
    required int price,
    @JsonKey(unknownEnumValue: TicketAvailability.unknown)
    @Default(TicketAvailability.unknown)
    TicketAvailability availability,

    /// Renseigné seulement quand il reste peu de places.
    int? remaining,
    @Default(1) int maxPerOrder,
    @Default(false) bool requiresAttendeeName,
    DateTime? salesStartAt,
    DateTime? salesEndAt,
  }) = _TicketTypeSummary;

  factory TicketTypeSummary.fromJson(Map<String, dynamic> json) => _$TicketTypeSummaryFromJson(json);

  bool get isFree => price == 0;

  /// Quantité maximale sélectionnable (max_per_order, places restantes, plafond backend 50).
  int get maxSelectable {
    if (!availability.isOnSale) return 0;
    var max = maxPerOrder < 50 ? maxPerOrder : 50;
    final left = remaining;
    if (left != null && left < max) max = left;
    return max < 0 ? 0 : max;
  }
}

/// Prix le plus bas parmi les billets encore en vente (null si aucun).
int? lowestOnSalePrice(List<TicketTypeSummary> types) {
  final prices = [
    for (final t in types)
      if (t.availability.isOnSale) t.price,
  ];
  if (prices.isEmpty) return null;
  return prices.reduce((a, b) => a < b ? a : b);
}

// ---------------------------------------------------------------------------
// Commandes
// ---------------------------------------------------------------------------

/// OrderItemIn — une ligne du panier envoyée à POST /orders.
class OrderItemRequest {
  const OrderItemRequest({required this.ticketTypeId, required this.quantity, this.attendeeNames});

  final String ticketTypeId;
  final int quantity;

  /// Un nom par billet, seulement si la catégorie l'exige.
  final List<String>? attendeeNames;

  Map<String, Object?> toJson() => {
    'ticket_type_id': ticketTypeId,
    'quantity': quantity,
    'attendee_names': ?attendeeNames,
  };
}

// OrderEventOut
@freezed
abstract class TicketOrderEvent with _$TicketOrderEvent {
  const factory TicketOrderEvent({
    required String id,
    required String slug,
    required String title,
    String? coverUrl,
    required DateTime startsAt,
    required DateTime endsAt,
    required String venueName,
  }) = _TicketOrderEvent;

  factory TicketOrderEvent.fromJson(Map<String, dynamic> json) => _$TicketOrderEventFromJson(json);
}

// OrderItemOut
@freezed
abstract class TicketOrderItem with _$TicketOrderItem {
  const factory TicketOrderItem({
    required String ticketTypeId,
    required String ticketTypeName,
    required int quantity,
    required int unitPrice,
    required int lineTotal,
    List<String>? attendeeNames,
  }) = _TicketOrderItem;

  factory TicketOrderItem.fromJson(Map<String, dynamic> json) => _$TicketOrderItemFromJson(json);
}

// OrderOut — récapitulatif (avant paiement) et confirmation (après).
@freezed
abstract class TicketOrder with _$TicketOrder {
  const TicketOrder._();

  const factory TicketOrder({
    required String id,
    required String reference,
    @JsonKey(unknownEnumValue: OrderStatus.unknown) required OrderStatus status,
    required TicketOrderEvent event,
    @Default(<TicketOrderItem>[]) List<TicketOrderItem> items,

    /// Montant à payer.
    required int subtotal,
    @Default('XOF') String currency,

    /// Aucun paiement nécessaire.
    @Default(false) bool isFree,

    /// Compte à rebours du paiement.
    DateTime? expiresAt,
    DateTime? paidAt,
    required DateTime createdAt,
  }) = _TicketOrder;

  factory TicketOrder.fromJson(Map<String, dynamic> json) => _$TicketOrderFromJson(json);

  bool get isPending => status == OrderStatus.pending;
  bool get isPaid => status == OrderStatus.paid;
  int get ticketCount => items.fold(0, (sum, item) => sum + item.quantity);
}

// ---------------------------------------------------------------------------
// Paiement
// ---------------------------------------------------------------------------

// PaymentInitOut — réponse de « Payer » : l'app ouvre checkoutUrl.
@freezed
abstract class PaymentInit with _$PaymentInit {
  const factory PaymentInit({
    required String paymentId,
    required String orderId,
    required String orderReference,
    required String provider,
    required int amount,
    @Default('XOF') String currency,
    required String checkoutUrl,
    DateTime? orderExpiresAt,
  }) = _PaymentInit;

  factory PaymentInit.fromJson(Map<String, dynamic> json) => _$PaymentInitFromJson(json);
}

// PaymentStatusOut — interrogé au retour de la page de paiement.
@freezed
abstract class PaymentState with _$PaymentState {
  const PaymentState._();

  const factory PaymentState({
    required String orderId,
    required String orderReference,
    @JsonKey(unknownEnumValue: OrderStatus.unknown) required OrderStatus orderStatus,
    @JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus? paymentStatus,
    String? failureReason,

    /// Paiement tardif sans places restantes : remboursement à venir.
    @Default(false) bool refundRequired,
  }) = _PaymentState;

  factory PaymentState.fromJson(Map<String, dynamic> json) => _$PaymentStateFromJson(json);

  bool get isSettled => orderStatus.isFinal || refundRequired;
}

// ---------------------------------------------------------------------------
// Billets
// ---------------------------------------------------------------------------

// TicketEventOut (OrderEventOut + lieu)
@freezed
abstract class TicketEvent with _$TicketEvent {
  const TicketEvent._();

  const factory TicketEvent({
    required String id,
    required String slug,
    required String title,
    String? coverUrl,
    required DateTime startsAt,
    required DateTime endsAt,
    required String venueName,
    String? address,
    required String cityName,
    String? communeName,
  }) = _TicketEvent;

  factory TicketEvent.fromJson(Map<String, dynamic> json) => _$TicketEventFromJson(json);

  String get locationLabel => communeName == null ? cityName : '$communeName, $cityName';
}

// TicketOut — billet numérique (§20).
@freezed
abstract class Ticket with _$Ticket {
  const Ticket._();

  const factory Ticket({
    required String id,

    /// PSH-2026-X7A93K
    required String code,
    @JsonKey(unknownEnumValue: TicketStatus.unknown) required TicketStatus status,
    required String ticketTypeName,
    required int price,
    String? attendeeName,
    required TicketEvent event,
    required String orderReference,

    /// Présent uniquement si le billet est valide.
    String? qrToken,
    DateTime? usedAt,
    required DateTime createdAt,
  }) = _Ticket;

  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);

  bool get canShowQr => status == TicketStatus.valid && qrToken != null;
}
// ---------------------------------------------------------------------------
// Espace organisateur (/business/events/{id}/ticket-types, /orders, /tickets)
// ---------------------------------------------------------------------------

// TicketTypeBusinessOut — catégorie de billets vue par l'équipe organisatrice.
@freezed
abstract class TicketTypeBusiness with _$TicketTypeBusiness {
  const TicketTypeBusiness._();

  const factory TicketTypeBusiness({
    required String id,
    required String eventId,
    required String name,
    String? description,
    required int price,
    required int quantity,
    @Default(0) int soldCount,
    @Default(0) int reservedCount,

    /// Places encore disponibles (quantité − vendus − réservés).
    @Default(0) int available,
    @JsonKey(unknownEnumValue: TicketAvailability.unknown)
    @Default(TicketAvailability.unknown)
    TicketAvailability availability,
    DateTime? salesStartAt,
    DateTime? salesEndAt,
    @Default(10) int maxPerOrder,
    @Default(false) bool requiresAttendeeName,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
    required DateTime createdAt,
  }) = _TicketTypeBusiness;

  factory TicketTypeBusiness.fromJson(Map<String, dynamic> json) => _$TicketTypeBusinessFromJson(json);

  bool get isFree => price == 0;

  /// Billets vendus ou réservés : le prix ne change plus (refus price_locked).
  bool get isPriceLocked => soldCount + reservedCount > 0;

  /// Quantité minimale acceptée (refus quantity_too_low en dessous).
  int get minQuantity => soldCount + reservedCount;
}

/// Places attribuées par les catégories actives (comparées à la jauge de l'événement).
int allocatedQuantity(List<TicketTypeBusiness> types) =>
    types.where((t) => t.isActive).fold(0, (sum, t) => sum + t.quantity);

/// Corps de POST /business/events/{id}/ticket-types (TicketTypeCreate) et
/// PATCH /business/ticket-types/{id} (TicketTypeUpdate). Fenêtre de vente vide → null (effacée).
class TicketTypeInput {
  const TicketTypeInput({
    required this.name,
    required this.price,
    required this.quantity,
    this.description,
    this.salesStartAt,
    this.salesEndAt,
    this.maxPerOrder = 10,
    this.requiresAttendeeName = false,
    this.sortOrder = 0,
  });

  factory TicketTypeInput.fromBusiness(TicketTypeBusiness type) => TicketTypeInput(
    name: type.name,
    price: type.price,
    quantity: type.quantity,
    description: type.description,
    salesStartAt: type.salesStartAt,
    salesEndAt: type.salesEndAt,
    maxPerOrder: type.maxPerOrder,
    requiresAttendeeName: type.requiresAttendeeName,
    sortOrder: type.sortOrder,
  );

  final String name;
  final int price;
  final int quantity;
  final String? description;
  final DateTime? salesStartAt;
  final DateTime? salesEndAt;
  final int maxPerOrder;
  final bool requiresAttendeeName;
  final int sortOrder;

  Map<String, Object?> toJson() {
    final text = description?.trim();
    return {
      'name': name.trim(),
      'description': (text == null || text.isEmpty) ? null : text,
      'price': price,
      'quantity': quantity,
      'sales_start_at': salesStartAt?.toUtc().toIso8601String(),
      'sales_end_at': salesEndAt?.toUtc().toIso8601String(),
      'max_per_order': maxPerOrder,
      'requires_attendee_name': requiresAttendeeName,
      'sort_order': sortOrder,
    };
  }
}

// OrderBusinessOut (hérite d'OrderOut → order) : commande vue par l'équipe organisatrice.
@freezed
abstract class TicketOrderBusiness with _$TicketOrderBusiness {
  const TicketOrderBusiness._();

  const factory TicketOrderBusiness({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required TicketOrder order,
    required String buyerName,
    required String buyerPhone,
    String? buyerEmail,

    /// subtotal = commission + frais du prestataire + net organisateur.
    @Default(0) int commissionAmount,
    @Default(0) int paymentFeeAmount,
    @Default(0) int netAmount,
  }) = _TicketOrderBusiness;

  factory TicketOrderBusiness.fromJson(Map<String, dynamic> json) => _$TicketOrderBusinessFromJson(json);

  String get id => order.id;
}

// TicketBusinessOut — billet émis, liste des participants.
@freezed
abstract class TicketBusiness with _$TicketBusiness {
  const factory TicketBusiness({
    required String id,
    required String code,
    @JsonKey(unknownEnumValue: TicketStatus.unknown) required TicketStatus status,
    required String ticketTypeName,
    required int price,
    String? attendeeName,
    required String buyerName,
    required String orderReference,
    DateTime? usedAt,
    required DateTime createdAt,
  }) = _TicketBusiness;

  factory TicketBusiness.fromJson(Map<String, dynamic> json) => _$TicketBusinessFromJson(json);
}