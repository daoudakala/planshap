// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RankedItem _$RankedItemFromJson(Map<String, dynamic> json) => _RankedItem(
  id: json['id'] as String?,
  label: json['label'] as String,
  value: (json['value'] as num?)?.toInt() ?? 0,
  secondary: (json['secondary'] as num?)?.toInt(),
);

Map<String, dynamic> _$RankedItemToJson(_RankedItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'value': instance.value,
      'secondary': instance.secondary,
    };

_AdminDailyPoint _$AdminDailyPointFromJson(Map<String, dynamic> json) =>
    _AdminDailyPoint(
      day: DateTime.parse(json['day'] as String),
      signups: (json['signups'] as num?)?.toInt() ?? 0,
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AdminDailyPointToJson(_AdminDailyPoint instance) =>
    <String, dynamic>{
      'day': instance.day.toIso8601String(),
      'signups': instance.signups,
      'tickets_sold': instance.ticketsSold,
      'revenue': instance.revenue,
    };

_AdminOverview _$AdminOverviewFromJson(Map<String, dynamic> json) =>
    _AdminOverview(
      periodDays: (json['period_days'] as num).toInt(),
      usersTotal: (json['users_total'] as num?)?.toInt() ?? 0,
      usersNew: (json['users_new'] as num?)?.toInt() ?? 0,
      usersActive: (json['users_active'] as num?)?.toInt() ?? 0,
      organizersTotal: (json['organizers_total'] as num?)?.toInt() ?? 0,
      organizersSelling: (json['organizers_selling'] as num?)?.toInt() ?? 0,
      spacesPublished: (json['spaces_published'] as num?)?.toInt() ?? 0,
      eventsUpcoming: (json['events_upcoming'] as num?)?.toInt() ?? 0,
      citiesCovered: (json['cities_covered'] as num?)?.toInt() ?? 0,
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      grossSales: (json['gross_sales'] as num?)?.toInt() ?? 0,
      commissions: (json['commissions'] as num?)?.toInt() ?? 0,
      successfulPayments: (json['successful_payments'] as num?)?.toInt() ?? 0,
      withdrawalsCompleted:
          (json['withdrawals_completed'] as num?)?.toInt() ?? 0,
      withdrawalsPending: (json['withdrawals_pending'] as num?)?.toInt() ?? 0,
      topCategories:
          (json['top_categories'] as List<dynamic>?)
              ?.map((e) => RankedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RankedItem>[],
      topSpaces:
          (json['top_spaces'] as List<dynamic>?)
              ?.map((e) => RankedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RankedItem>[],
      topEvents:
          (json['top_events'] as List<dynamic>?)
              ?.map((e) => RankedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RankedItem>[],
      popularSearches:
          (json['popular_searches'] as List<dynamic>?)
              ?.map((e) => RankedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RankedItem>[],
      daily:
          (json['daily'] as List<dynamic>?)
              ?.map((e) => AdminDailyPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AdminDailyPoint>[],
    );

Map<String, dynamic> _$AdminOverviewToJson(
  _AdminOverview instance,
) => <String, dynamic>{
  'period_days': instance.periodDays,
  'users_total': instance.usersTotal,
  'users_new': instance.usersNew,
  'users_active': instance.usersActive,
  'organizers_total': instance.organizersTotal,
  'organizers_selling': instance.organizersSelling,
  'spaces_published': instance.spacesPublished,
  'events_upcoming': instance.eventsUpcoming,
  'cities_covered': instance.citiesCovered,
  'tickets_sold': instance.ticketsSold,
  'gross_sales': instance.grossSales,
  'commissions': instance.commissions,
  'successful_payments': instance.successfulPayments,
  'withdrawals_completed': instance.withdrawalsCompleted,
  'withdrawals_pending': instance.withdrawalsPending,
  'top_categories': instance.topCategories.map((e) => e.toJson()).toList(),
  'top_spaces': instance.topSpaces.map((e) => e.toJson()).toList(),
  'top_events': instance.topEvents.map((e) => e.toJson()).toList(),
  'popular_searches': instance.popularSearches.map((e) => e.toJson()).toList(),
  'daily': instance.daily.map((e) => e.toJson()).toList(),
};

_SpaceManagerItem _$SpaceManagerItemFromJson(Map<String, dynamic> json) =>
    _SpaceManagerItem(
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      userStatus: $enumDecode(
        _$UserStatusEnumMap,
        json['user_status'],
        unknownValue: UserStatus.unknown,
      ),
      role: $enumDecode(
        _$SpaceManagerRoleEnumMap,
        json['role'],
        unknownValue: SpaceManagerRole.unknown,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$SpaceManagerItemToJson(_SpaceManagerItem instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'full_name': instance.fullName,
      'phone': instance.phone,
      'email': instance.email,
      'user_status': _$UserStatusEnumMap[instance.userStatus]!,
      'role': _$SpaceManagerRoleEnumMap[instance.role]!,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$UserStatusEnumMap = {
  UserStatus.active: 'active',
  UserStatus.suspended: 'suspended',
  UserStatus.deactivated: 'deactivated',
  UserStatus.unknown: 'unknown',
};

const _$SpaceManagerRoleEnumMap = {
  SpaceManagerRole.owner: 'owner',
  SpaceManagerRole.editor: 'editor',
  SpaceManagerRole.unknown: 'unknown',
};

_PayoutDetails _$PayoutDetailsFromJson(Map<String, dynamic> json) =>
    _PayoutDetails(
      type: json['type'] as String?,
      providerName: json['provider_name'] as String?,
      accountHolder: json['account_holder'] as String?,
      phone: json['phone'] as String?,
      accountNumber: json['account_number'] as String?,
      masked: json['masked'] as String?,
    );

Map<String, dynamic> _$PayoutDetailsToJson(_PayoutDetails instance) =>
    <String, dynamic>{
      'type': instance.type,
      'provider_name': instance.providerName,
      'account_holder': instance.accountHolder,
      'phone': instance.phone,
      'account_number': instance.accountNumber,
      'masked': instance.masked,
    };

_WithdrawalAdmin _$WithdrawalAdminFromJson(Map<String, dynamic> json) =>
    _WithdrawalAdmin(
      withdrawal: Withdrawal.fromJson(
        readSelf(json, 'withdrawal') as Map<String, dynamic>,
      ),
      organizerId: json['organizer_id'] as String,
      organizerName: json['organizer_name'] as String? ?? '',
      payoutDetails: json['payout_details'] == null
          ? const PayoutDetails()
          : PayoutDetails.fromJson(
              json['payout_details'] as Map<String, dynamic>,
            ),
      requestedByName: json['requested_by_name'] as String? ?? '',
    );

Map<String, dynamic> _$WithdrawalAdminToJson(_WithdrawalAdmin instance) =>
    <String, dynamic>{
      'organizer_id': instance.organizerId,
      'organizer_name': instance.organizerName,
      'payout_details': instance.payoutDetails.toJson(),
      'requested_by_name': instance.requestedByName,
    };

_PayoutMethodAdmin _$PayoutMethodAdminFromJson(Map<String, dynamic> json) =>
    _PayoutMethodAdmin(
      method: PayoutMethod.fromJson(
        readSelf(json, 'method') as Map<String, dynamic>,
      ),
      organizerId: json['organizer_id'] as String,
      organizerName: json['organizer_name'] as String? ?? '',
      phone: json['phone'] as String?,
      accountNumber: json['account_number'] as String?,
    );

Map<String, dynamic> _$PayoutMethodAdminToJson(_PayoutMethodAdmin instance) =>
    <String, dynamic>{
      'organizer_id': instance.organizerId,
      'organizer_name': instance.organizerName,
      'phone': instance.phone,
      'account_number': instance.accountNumber,
    };

_CommissionRule _$CommissionRuleFromJson(Map<String, dynamic> json) =>
    _CommissionRule(
      id: json['id'] as String,
      scope: $enumDecode(
        _$CommissionScopeEnumMap,
        json['scope'],
        unknownValue: CommissionScope.unknown,
      ),
      organizerId: json['organizer_id'] as String?,
      eventId: json['event_id'] as String?,
      percent: _decimalText(json['percent']),
      fixedPerTicket: (json['fixed_per_ticket'] as num?)?.toInt() ?? 0,
      validFrom: json['valid_from'] == null
          ? null
          : DateTime.parse(json['valid_from'] as String),
      validUntil: json['valid_until'] == null
          ? null
          : DateTime.parse(json['valid_until'] as String),
      isActive: json['is_active'] as bool? ?? true,
      label: json['label'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      organizerName: json['organizer_name'] as String?,
      eventTitle: json['event_title'] as String?,
    );

Map<String, dynamic> _$CommissionRuleToJson(_CommissionRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scope': _$CommissionScopeEnumMap[instance.scope]!,
      'organizer_id': instance.organizerId,
      'event_id': instance.eventId,
      'percent': instance.percent,
      'fixed_per_ticket': instance.fixedPerTicket,
      'valid_from': instance.validFrom?.toIso8601String(),
      'valid_until': instance.validUntil?.toIso8601String(),
      'is_active': instance.isActive,
      'label': instance.label,
      'created_at': instance.createdAt.toIso8601String(),
      'organizer_name': instance.organizerName,
      'event_title': instance.eventTitle,
    };

const _$CommissionScopeEnumMap = {
  CommissionScope.global: 'global',
  CommissionScope.organizer: 'organizer',
  CommissionScope.event: 'event',
  CommissionScope.unknown: 'unknown',
};

_RefundResult _$RefundResultFromJson(Map<String, dynamic> json) =>
    _RefundResult(
      orderId: json['order_id'] as String,
      orderReference: json['order_reference'] as String,
      refundedAmount: (json['refunded_amount'] as num?)?.toInt() ?? 0,
      ticketsRefunded: (json['tickets_refunded'] as num?)?.toInt() ?? 0,
      providerReference: json['provider_reference'] as String?,
    );

Map<String, dynamic> _$RefundResultToJson(_RefundResult instance) =>
    <String, dynamic>{
      'order_id': instance.orderId,
      'order_reference': instance.orderReference,
      'refunded_amount': instance.refundedAmount,
      'tickets_refunded': instance.ticketsRefunded,
      'provider_reference': instance.providerReference,
    };

_EventRefundResult _$EventRefundResultFromJson(Map<String, dynamic> json) =>
    _EventRefundResult(
      eventId: json['event_id'] as String,
      ordersRefunded: (json['orders_refunded'] as num?)?.toInt() ?? 0,
      totalRefunded: (json['total_refunded'] as num?)?.toInt() ?? 0,
      failures:
          (json['failures'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$EventRefundResultToJson(_EventRefundResult instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'orders_refunded': instance.ordersRefunded,
      'total_refunded': instance.totalRefunded,
      'failures': instance.failures,
    };

_ReviewAdmin _$ReviewAdminFromJson(Map<String, dynamic> json) => _ReviewAdmin(
  review: Review.fromJson(readSelf(json, 'review') as Map<String, dynamic>),
  spaceId: json['space_id'] as String,
  spaceName: json['space_name'] as String? ?? '',
  spaceSlug: json['space_slug'] as String?,
  status: $enumDecode(
    _$ReviewModerationStatusEnumMap,
    json['status'],
    unknownValue: ReviewModerationStatus.unknown,
  ),
  openReportCount: (json['open_report_count'] as num?)?.toInt() ?? 0,
  hiddenReason: json['hidden_reason'] as String?,
  hiddenAt: json['hidden_at'] == null
      ? null
      : DateTime.parse(json['hidden_at'] as String),
);

Map<String, dynamic> _$ReviewAdminToJson(_ReviewAdmin instance) =>
    <String, dynamic>{
      'space_id': instance.spaceId,
      'space_name': instance.spaceName,
      'space_slug': instance.spaceSlug,
      'status': _$ReviewModerationStatusEnumMap[instance.status]!,
      'open_report_count': instance.openReportCount,
      'hidden_reason': instance.hiddenReason,
      'hidden_at': instance.hiddenAt?.toIso8601String(),
    };

const _$ReviewModerationStatusEnumMap = {
  ReviewModerationStatus.published: 'published',
  ReviewModerationStatus.hidden: 'hidden',
  ReviewModerationStatus.unknown: 'unknown',
};

_ReviewReportAdmin _$ReviewReportAdminFromJson(Map<String, dynamic> json) =>
    _ReviewReportAdmin(
      id: json['id'] as String,
      reason: json['reason'] as String,
      comment: json['comment'] as String?,
      status: $enumDecode(
        _$ReportStatusEnumMap,
        json['status'],
        unknownValue: ReportStatus.unknown,
      ),
      reporterId: json['reporter_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      review: ReviewAdmin.fromJson(json['review'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ReviewReportAdminToJson(_ReviewReportAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reason': instance.reason,
      'comment': instance.comment,
      'status': _$ReportStatusEnumMap[instance.status]!,
      'reporter_id': instance.reporterId,
      'created_at': instance.createdAt.toIso8601String(),
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'review': instance.review.toJson(),
    };

const _$ReportStatusEnumMap = {
  ReportStatus.open: 'open',
  ReportStatus.resolved: 'resolved',
  ReportStatus.dismissed: 'dismissed',
  ReportStatus.unknown: 'unknown',
};

_UserAdmin _$UserAdminFromJson(Map<String, dynamic> json) => _UserAdmin(
  user: User.fromJson(readSelf(json, 'user') as Map<String, dynamic>),
  lastLoginAt: json['last_login_at'] == null
      ? null
      : DateTime.parse(json['last_login_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  hasPassword: json['has_password'] as bool? ?? false,
  googleLinked: json['google_linked'] as bool? ?? false,
);

Map<String, dynamic> _$UserAdminToJson(_UserAdmin instance) =>
    <String, dynamic>{
      'last_login_at': instance.lastLoginAt?.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'has_password': instance.hasPassword,
      'google_linked': instance.googleLinked,
    };
