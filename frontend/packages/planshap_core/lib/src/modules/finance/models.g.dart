// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FinanceBalance _$FinanceBalanceFromJson(Map<String, dynamic> json) =>
    _FinanceBalance(
      grossSales: (json['gross_sales'] as num?)?.toInt() ?? 0,
      commission: (json['commission'] as num?)?.toInt() ?? 0,
      paymentFees: (json['payment_fees'] as num?)?.toInt() ?? 0,
      refunds: (json['refunds'] as num?)?.toInt() ?? 0,
      adjustments: (json['adjustments'] as num?)?.toInt() ?? 0,
      netEarned: (json['net_earned'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      available: (json['available'] as num?)?.toInt() ?? 0,
      withdrawn: (json['withdrawn'] as num?)?.toInt() ?? 0,
      withdrawalsInProgress:
          (json['withdrawals_in_progress'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'XOF',
      fundsHoldHours: (json['funds_hold_hours'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$FinanceBalanceToJson(_FinanceBalance instance) =>
    <String, dynamic>{
      'gross_sales': instance.grossSales,
      'commission': instance.commission,
      'payment_fees': instance.paymentFees,
      'refunds': instance.refunds,
      'adjustments': instance.adjustments,
      'net_earned': instance.netEarned,
      'pending': instance.pending,
      'available': instance.available,
      'withdrawn': instance.withdrawn,
      'withdrawals_in_progress': instance.withdrawalsInProgress,
      'currency': instance.currency,
      'funds_hold_hours': instance.fundsHoldHours,
    };

_EventFinance _$EventFinanceFromJson(Map<String, dynamic> json) =>
    _EventFinance(
      eventId: json['event_id'] as String,
      title: json['title'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      grossSales: (json['gross_sales'] as num?)?.toInt() ?? 0,
      commission: (json['commission'] as num?)?.toInt() ?? 0,
      paymentFees: (json['payment_fees'] as num?)?.toInt() ?? 0,
      refunds: (json['refunds'] as num?)?.toInt() ?? 0,
      net: (json['net'] as num?)?.toInt() ?? 0,
      fundsAvailableAt: DateTime.parse(json['funds_available_at'] as String),
      isAvailable: json['is_available'] as bool? ?? false,
    );

Map<String, dynamic> _$EventFinanceToJson(_EventFinance instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'title': instance.title,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'tickets_sold': instance.ticketsSold,
      'gross_sales': instance.grossSales,
      'commission': instance.commission,
      'payment_fees': instance.paymentFees,
      'refunds': instance.refunds,
      'net': instance.net,
      'funds_available_at': instance.fundsAvailableAt.toIso8601String(),
      'is_available': instance.isAvailable,
    };

_LedgerEntryItem _$LedgerEntryItemFromJson(Map<String, dynamic> json) =>
    _LedgerEntryItem(
      id: json['id'] as String,
      type: $enumDecode(
        _$LedgerEntryTypeEnumMap,
        json['type'],
        unknownValue: LedgerEntryType.unknown,
      ),
      amount: (json['amount'] as num).toInt(),
      description: json['description'] as String,
      eventId: json['event_id'] as String?,
      orderId: json['order_id'] as String?,
      withdrawalId: json['withdrawal_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$LedgerEntryItemToJson(_LedgerEntryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$LedgerEntryTypeEnumMap[instance.type]!,
      'amount': instance.amount,
      'description': instance.description,
      'event_id': instance.eventId,
      'order_id': instance.orderId,
      'withdrawal_id': instance.withdrawalId,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$LedgerEntryTypeEnumMap = {
  LedgerEntryType.sale: 'sale',
  LedgerEntryType.commission: 'commission',
  LedgerEntryType.paymentFee: 'payment_fee',
  LedgerEntryType.refund: 'refund',
  LedgerEntryType.commissionRefund: 'commission_refund',
  LedgerEntryType.withdrawal: 'withdrawal',
  LedgerEntryType.withdrawalReversal: 'withdrawal_reversal',
  LedgerEntryType.adjustment: 'adjustment',
  LedgerEntryType.unknown: 'unknown',
};

_PayoutMethod _$PayoutMethodFromJson(Map<String, dynamic> json) =>
    _PayoutMethod(
      id: json['id'] as String,
      type: $enumDecode(
        _$PayoutMethodTypeEnumMap,
        json['type'],
        unknownValue: PayoutMethodType.unknown,
      ),
      providerName: json['provider_name'] as String,
      accountHolder: json['account_holder'] as String,
      maskedDetails: json['masked_details'] as String,
      status: $enumDecode(
        _$PayoutMethodStatusEnumMap,
        json['status'],
        unknownValue: PayoutMethodStatus.unknown,
      ),
      isDefault: json['is_default'] as bool? ?? false,
      verifiedAt: json['verified_at'] == null
          ? null
          : DateTime.parse(json['verified_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PayoutMethodToJson(_PayoutMethod instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$PayoutMethodTypeEnumMap[instance.type]!,
      'provider_name': instance.providerName,
      'account_holder': instance.accountHolder,
      'masked_details': instance.maskedDetails,
      'status': _$PayoutMethodStatusEnumMap[instance.status]!,
      'is_default': instance.isDefault,
      'verified_at': instance.verifiedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$PayoutMethodTypeEnumMap = {
  PayoutMethodType.mobileMoney: 'mobile_money',
  PayoutMethodType.bankTransfer: 'bank_transfer',
  PayoutMethodType.unknown: 'unknown',
};

const _$PayoutMethodStatusEnumMap = {
  PayoutMethodStatus.pendingVerification: 'pending_verification',
  PayoutMethodStatus.verified: 'verified',
  PayoutMethodStatus.disabled: 'disabled',
  PayoutMethodStatus.unknown: 'unknown',
};

_WithdrawalPayout _$WithdrawalPayoutFromJson(Map<String, dynamic> json) =>
    _WithdrawalPayout(
      type: json['type'] as String?,
      providerName: json['provider_name'] as String?,
      accountHolder: json['account_holder'] as String?,
      maskedDetails: json['masked_details'] as String?,
    );

Map<String, dynamic> _$WithdrawalPayoutToJson(_WithdrawalPayout instance) =>
    <String, dynamic>{
      'type': instance.type,
      'provider_name': instance.providerName,
      'account_holder': instance.accountHolder,
      'masked_details': instance.maskedDetails,
    };

_Withdrawal _$WithdrawalFromJson(Map<String, dynamic> json) => _Withdrawal(
  id: json['id'] as String,
  reference: json['reference'] as String,
  amount: (json['amount'] as num).toInt(),
  status: $enumDecode(
    _$WithdrawalStatusEnumMap,
    json['status'],
    unknownValue: WithdrawalStatus.unknown,
  ),
  payoutMethod: json['payout_method'] == null
      ? const WithdrawalPayout()
      : WithdrawalPayout.fromJson(
          json['payout_method'] as Map<String, dynamic>,
        ),
  externalReference: json['external_reference'] as String?,
  failureReason: json['failure_reason'] as String?,
  note: json['note'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  processingAt: json['processing_at'] == null
      ? null
      : DateTime.parse(json['processing_at'] as String),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  closedAt: json['closed_at'] == null
      ? null
      : DateTime.parse(json['closed_at'] as String),
);

Map<String, dynamic> _$WithdrawalToJson(_Withdrawal instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'amount': instance.amount,
      'status': _$WithdrawalStatusEnumMap[instance.status]!,
      'payout_method': instance.payoutMethod.toJson(),
      'external_reference': instance.externalReference,
      'failure_reason': instance.failureReason,
      'note': instance.note,
      'created_at': instance.createdAt.toIso8601String(),
      'processing_at': instance.processingAt?.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
      'closed_at': instance.closedAt?.toIso8601String(),
    };

const _$WithdrawalStatusEnumMap = {
  WithdrawalStatus.pending: 'pending',
  WithdrawalStatus.processing: 'processing',
  WithdrawalStatus.completed: 'completed',
  WithdrawalStatus.failed: 'failed',
  WithdrawalStatus.cancelled: 'cancelled',
  WithdrawalStatus.unknown: 'unknown',
};
