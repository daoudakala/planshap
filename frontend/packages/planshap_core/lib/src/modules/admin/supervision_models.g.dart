// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supervision_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentAdmin _$PaymentAdminFromJson(Map<String, dynamic> json) =>
    _PaymentAdmin(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      orderReference: json['order_reference'] as String,
      provider: json['provider'] as String,
      externalReference: json['external_reference'] as String?,
      amount: (json['amount'] as num).toInt(),
      feeAmount: (json['fee_amount'] as num?)?.toInt(),
      currency: json['currency'] as String? ?? 'XOF',
      method: json['method'] as String?,
      status: $enumDecode(
        _$PaymentStatusEnumMap,
        json['status'],
        unknownValue: PaymentStatus.unknown,
      ),
      failureReason: json['failure_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$PaymentAdminToJson(_PaymentAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_id': instance.orderId,
      'order_reference': instance.orderReference,
      'provider': instance.provider,
      'external_reference': instance.externalReference,
      'amount': instance.amount,
      'fee_amount': instance.feeAmount,
      'currency': instance.currency,
      'method': instance.method,
      'status': _$PaymentStatusEnumMap[instance.status]!,
      'failure_reason': instance.failureReason,
      'created_at': instance.createdAt.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
    };

const _$PaymentStatusEnumMap = {
  PaymentStatus.initiated: 'initiated',
  PaymentStatus.succeeded: 'succeeded',
  PaymentStatus.failed: 'failed',
  PaymentStatus.refunded: 'refunded',
  PaymentStatus.unknown: 'unknown',
};

_AuditLogEntry _$AuditLogEntryFromJson(Map<String, dynamic> json) =>
    _AuditLogEntry(
      id: json['id'] as String,
      actorId: json['actor_id'] as String?,
      actorName: json['actor_name'] as String? ?? '',
      actorRoles:
          (json['actor_roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      action: json['action'] as String,
      resource: json['resource'] as String,
      targetId: json['target_id'] as String?,
      pathParams:
          json['path_params'] as Map<String, dynamic>? ??
          const <String, dynamic>{},
      payload: json['payload'] as Map<String, dynamic>?,
      outcome: json['outcome'] as String,
      errorCode: json['error_code'] as String?,
      ipAddress: json['ip_address'] as String?,
      userAgent: json['user_agent'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$AuditLogEntryToJson(_AuditLogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'actor_id': instance.actorId,
      'actor_name': instance.actorName,
      'actor_roles': instance.actorRoles,
      'action': instance.action,
      'resource': instance.resource,
      'target_id': instance.targetId,
      'path_params': instance.pathParams,
      'payload': instance.payload,
      'outcome': instance.outcome,
      'error_code': instance.errorCode,
      'ip_address': instance.ipAddress,
      'user_agent': instance.userAgent,
      'created_at': instance.createdAt.toIso8601String(),
    };
