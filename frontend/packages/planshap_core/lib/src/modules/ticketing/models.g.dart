// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TicketTypeSummary _$TicketTypeSummaryFromJson(Map<String, dynamic> json) =>
    _TicketTypeSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toInt(),
      availability:
          $enumDecodeNullable(
            _$TicketAvailabilityEnumMap,
            json['availability'],
            unknownValue: TicketAvailability.unknown,
          ) ??
          TicketAvailability.unknown,
      remaining: (json['remaining'] as num?)?.toInt(),
      maxPerOrder: (json['max_per_order'] as num?)?.toInt() ?? 1,
      requiresAttendeeName: json['requires_attendee_name'] as bool? ?? false,
      salesStartAt: json['sales_start_at'] == null
          ? null
          : DateTime.parse(json['sales_start_at'] as String),
      salesEndAt: json['sales_end_at'] == null
          ? null
          : DateTime.parse(json['sales_end_at'] as String),
    );

Map<String, dynamic> _$TicketTypeSummaryToJson(_TicketTypeSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'availability': _$TicketAvailabilityEnumMap[instance.availability]!,
      'remaining': instance.remaining,
      'max_per_order': instance.maxPerOrder,
      'requires_attendee_name': instance.requiresAttendeeName,
      'sales_start_at': instance.salesStartAt?.toIso8601String(),
      'sales_end_at': instance.salesEndAt?.toIso8601String(),
    };

const _$TicketAvailabilityEnumMap = {
  TicketAvailability.available: 'available',
  TicketAvailability.low: 'low',
  TicketAvailability.soldOut: 'sold_out',
  TicketAvailability.notStarted: 'not_started',
  TicketAvailability.ended: 'ended',
  TicketAvailability.unknown: 'unknown',
};

_TicketOrderEvent _$TicketOrderEventFromJson(Map<String, dynamic> json) =>
    _TicketOrderEvent(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      coverUrl: json['cover_url'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      venueName: json['venue_name'] as String,
    );

Map<String, dynamic> _$TicketOrderEventToJson(_TicketOrderEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'cover_url': instance.coverUrl,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'venue_name': instance.venueName,
    };

_TicketOrderItem _$TicketOrderItemFromJson(Map<String, dynamic> json) =>
    _TicketOrderItem(
      ticketTypeId: json['ticket_type_id'] as String,
      ticketTypeName: json['ticket_type_name'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unit_price'] as num).toInt(),
      lineTotal: (json['line_total'] as num).toInt(),
      attendeeNames: (json['attendee_names'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$TicketOrderItemToJson(_TicketOrderItem instance) =>
    <String, dynamic>{
      'ticket_type_id': instance.ticketTypeId,
      'ticket_type_name': instance.ticketTypeName,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
      'attendee_names': instance.attendeeNames,
    };

_TicketOrder _$TicketOrderFromJson(Map<String, dynamic> json) => _TicketOrder(
  id: json['id'] as String,
  reference: json['reference'] as String,
  status: $enumDecode(
    _$OrderStatusEnumMap,
    json['status'],
    unknownValue: OrderStatus.unknown,
  ),
  event: TicketOrderEvent.fromJson(json['event'] as Map<String, dynamic>),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => TicketOrderItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TicketOrderItem>[],
  subtotal: (json['subtotal'] as num).toInt(),
  currency: json['currency'] as String? ?? 'XOF',
  isFree: json['is_free'] as bool? ?? false,
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$TicketOrderToJson(_TicketOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'status': _$OrderStatusEnumMap[instance.status]!,
      'event': instance.event.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'subtotal': instance.subtotal,
      'currency': instance.currency,
      'is_free': instance.isFree,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'paid_at': instance.paidAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.paid: 'paid',
  OrderStatus.expired: 'expired',
  OrderStatus.failed: 'failed',
  OrderStatus.cancelled: 'cancelled',
  OrderStatus.refunded: 'refunded',
  OrderStatus.unknown: 'unknown',
};

_PaymentInit _$PaymentInitFromJson(Map<String, dynamic> json) => _PaymentInit(
  paymentId: json['payment_id'] as String,
  orderId: json['order_id'] as String,
  orderReference: json['order_reference'] as String,
  provider: json['provider'] as String,
  amount: (json['amount'] as num).toInt(),
  currency: json['currency'] as String? ?? 'XOF',
  checkoutUrl: json['checkout_url'] as String,
  orderExpiresAt: json['order_expires_at'] == null
      ? null
      : DateTime.parse(json['order_expires_at'] as String),
);

Map<String, dynamic> _$PaymentInitToJson(_PaymentInit instance) =>
    <String, dynamic>{
      'payment_id': instance.paymentId,
      'order_id': instance.orderId,
      'order_reference': instance.orderReference,
      'provider': instance.provider,
      'amount': instance.amount,
      'currency': instance.currency,
      'checkout_url': instance.checkoutUrl,
      'order_expires_at': instance.orderExpiresAt?.toIso8601String(),
    };

_PaymentState _$PaymentStateFromJson(Map<String, dynamic> json) =>
    _PaymentState(
      orderId: json['order_id'] as String,
      orderReference: json['order_reference'] as String,
      orderStatus: $enumDecode(
        _$OrderStatusEnumMap,
        json['order_status'],
        unknownValue: OrderStatus.unknown,
      ),
      paymentStatus: $enumDecodeNullable(
        _$PaymentStatusEnumMap,
        json['payment_status'],
        unknownValue: PaymentStatus.unknown,
      ),
      failureReason: json['failure_reason'] as String?,
      refundRequired: json['refund_required'] as bool? ?? false,
    );

Map<String, dynamic> _$PaymentStateToJson(_PaymentState instance) =>
    <String, dynamic>{
      'order_id': instance.orderId,
      'order_reference': instance.orderReference,
      'order_status': _$OrderStatusEnumMap[instance.orderStatus]!,
      'payment_status': _$PaymentStatusEnumMap[instance.paymentStatus],
      'failure_reason': instance.failureReason,
      'refund_required': instance.refundRequired,
    };

const _$PaymentStatusEnumMap = {
  PaymentStatus.initiated: 'initiated',
  PaymentStatus.succeeded: 'succeeded',
  PaymentStatus.failed: 'failed',
  PaymentStatus.refunded: 'refunded',
  PaymentStatus.unknown: 'unknown',
};

_TicketEvent _$TicketEventFromJson(Map<String, dynamic> json) => _TicketEvent(
  id: json['id'] as String,
  slug: json['slug'] as String,
  title: json['title'] as String,
  coverUrl: json['cover_url'] as String?,
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  venueName: json['venue_name'] as String,
  address: json['address'] as String?,
  cityName: json['city_name'] as String,
  communeName: json['commune_name'] as String?,
);

Map<String, dynamic> _$TicketEventToJson(_TicketEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'cover_url': instance.coverUrl,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'venue_name': instance.venueName,
      'address': instance.address,
      'city_name': instance.cityName,
      'commune_name': instance.communeName,
    };

_Ticket _$TicketFromJson(Map<String, dynamic> json) => _Ticket(
  id: json['id'] as String,
  code: json['code'] as String,
  status: $enumDecode(
    _$TicketStatusEnumMap,
    json['status'],
    unknownValue: TicketStatus.unknown,
  ),
  ticketTypeName: json['ticket_type_name'] as String,
  price: (json['price'] as num).toInt(),
  attendeeName: json['attendee_name'] as String?,
  event: TicketEvent.fromJson(json['event'] as Map<String, dynamic>),
  orderReference: json['order_reference'] as String,
  qrToken: json['qr_token'] as String?,
  usedAt: json['used_at'] == null
      ? null
      : DateTime.parse(json['used_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$TicketToJson(_Ticket instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'status': _$TicketStatusEnumMap[instance.status]!,
  'ticket_type_name': instance.ticketTypeName,
  'price': instance.price,
  'attendee_name': instance.attendeeName,
  'event': instance.event.toJson(),
  'order_reference': instance.orderReference,
  'qr_token': instance.qrToken,
  'used_at': instance.usedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$TicketStatusEnumMap = {
  TicketStatus.valid: 'valid',
  TicketStatus.used: 'used',
  TicketStatus.cancelled: 'cancelled',
  TicketStatus.refunded: 'refunded',
  TicketStatus.expired: 'expired',
  TicketStatus.unknown: 'unknown',
};

_TicketTypeBusiness _$TicketTypeBusinessFromJson(Map<String, dynamic> json) =>
    _TicketTypeBusiness(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
      reservedCount: (json['reserved_count'] as num?)?.toInt() ?? 0,
      available: (json['available'] as num?)?.toInt() ?? 0,
      availability:
          $enumDecodeNullable(
            _$TicketAvailabilityEnumMap,
            json['availability'],
            unknownValue: TicketAvailability.unknown,
          ) ??
          TicketAvailability.unknown,
      salesStartAt: json['sales_start_at'] == null
          ? null
          : DateTime.parse(json['sales_start_at'] as String),
      salesEndAt: json['sales_end_at'] == null
          ? null
          : DateTime.parse(json['sales_end_at'] as String),
      maxPerOrder: (json['max_per_order'] as num?)?.toInt() ?? 10,
      requiresAttendeeName: json['requires_attendee_name'] as bool? ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TicketTypeBusinessToJson(_TicketTypeBusiness instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'quantity': instance.quantity,
      'sold_count': instance.soldCount,
      'reserved_count': instance.reservedCount,
      'available': instance.available,
      'availability': _$TicketAvailabilityEnumMap[instance.availability]!,
      'sales_start_at': instance.salesStartAt?.toIso8601String(),
      'sales_end_at': instance.salesEndAt?.toIso8601String(),
      'max_per_order': instance.maxPerOrder,
      'requires_attendee_name': instance.requiresAttendeeName,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
      'created_at': instance.createdAt.toIso8601String(),
    };

_TicketOrderBusiness _$TicketOrderBusinessFromJson(Map<String, dynamic> json) =>
    _TicketOrderBusiness(
      order: TicketOrder.fromJson(
        readSelf(json, 'order') as Map<String, dynamic>,
      ),
      buyerName: json['buyer_name'] as String,
      buyerPhone: json['buyer_phone'] as String,
      buyerEmail: json['buyer_email'] as String?,
      commissionAmount: (json['commission_amount'] as num?)?.toInt() ?? 0,
      paymentFeeAmount: (json['payment_fee_amount'] as num?)?.toInt() ?? 0,
      netAmount: (json['net_amount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$TicketOrderBusinessToJson(
  _TicketOrderBusiness instance,
) => <String, dynamic>{
  'buyer_name': instance.buyerName,
  'buyer_phone': instance.buyerPhone,
  'buyer_email': instance.buyerEmail,
  'commission_amount': instance.commissionAmount,
  'payment_fee_amount': instance.paymentFeeAmount,
  'net_amount': instance.netAmount,
};

_TicketBusiness _$TicketBusinessFromJson(Map<String, dynamic> json) =>
    _TicketBusiness(
      id: json['id'] as String,
      code: json['code'] as String,
      status: $enumDecode(
        _$TicketStatusEnumMap,
        json['status'],
        unknownValue: TicketStatus.unknown,
      ),
      ticketTypeName: json['ticket_type_name'] as String,
      price: (json['price'] as num).toInt(),
      attendeeName: json['attendee_name'] as String?,
      buyerName: json['buyer_name'] as String,
      orderReference: json['order_reference'] as String,
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TicketBusinessToJson(_TicketBusiness instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'ticket_type_name': instance.ticketTypeName,
      'price': instance.price,
      'attendee_name': instance.attendeeName,
      'buyer_name': instance.buyerName,
      'order_reference': instance.orderReference,
      'used_at': instance.usedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };
