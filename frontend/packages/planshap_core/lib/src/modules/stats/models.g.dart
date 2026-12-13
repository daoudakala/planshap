// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyPoint _$DailyPointFromJson(Map<String, dynamic> json) => _DailyPoint(
  day: DateTime.parse(json['day'] as String),
  views: (json['views'] as num?)?.toInt() ?? 0,
  visitors: (json['visitors'] as num?)?.toInt() ?? 0,
  ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
  revenue: (json['revenue'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DailyPointToJson(_DailyPoint instance) =>
    <String, dynamic>{
      'day': instance.day.toIso8601String(),
      'views': instance.views,
      'visitors': instance.visitors,
      'tickets_sold': instance.ticketsSold,
      'revenue': instance.revenue,
    };

_TicketTypeSales _$TicketTypeSalesFromJson(Map<String, dynamic> json) =>
    _TicketTypeSales(
      ticketTypeId: json['ticket_type_id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      sold: (json['sold'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      fillRate: (json['fill_rate'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$TicketTypeSalesToJson(_TicketTypeSales instance) =>
    <String, dynamic>{
      'ticket_type_id': instance.ticketTypeId,
      'name': instance.name,
      'price': instance.price,
      'quantity': instance.quantity,
      'sold': instance.sold,
      'revenue': instance.revenue,
      'fill_rate': instance.fillRate,
    };

_EventStats _$EventStatsFromJson(Map<String, dynamic> json) => _EventStats(
  eventId: json['event_id'] as String,
  title: json['title'] as String,
  status: $enumDecode(
    _$EventStatusEnumMap,
    json['status'],
    unknownValue: EventStatus.unknown,
  ),
  periodDays: (json['period_days'] as num).toInt(),
  views: (json['views'] as num?)?.toInt() ?? 0,
  visitors: (json['visitors'] as num?)?.toInt() ?? 0,
  paidOrders: (json['paid_orders'] as num?)?.toInt() ?? 0,
  ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
  revenue: (json['revenue'] as num?)?.toInt() ?? 0,
  conversionRate: (json['conversion_rate'] as num?)?.toDouble(),
  totalTicketsSold: (json['total_tickets_sold'] as num?)?.toInt() ?? 0,
  totalRevenue: (json['total_revenue'] as num?)?.toInt() ?? 0,
  capacity: (json['capacity'] as num?)?.toInt(),
  byTicketType:
      (json['by_ticket_type'] as List<dynamic>?)
          ?.map((e) => TicketTypeSales.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TicketTypeSales>[],
  daily:
      (json['daily'] as List<dynamic>?)
          ?.map((e) => DailyPoint.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DailyPoint>[],
);

Map<String, dynamic> _$EventStatsToJson(_EventStats instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'title': instance.title,
      'status': _$EventStatusEnumMap[instance.status]!,
      'period_days': instance.periodDays,
      'views': instance.views,
      'visitors': instance.visitors,
      'paid_orders': instance.paidOrders,
      'tickets_sold': instance.ticketsSold,
      'revenue': instance.revenue,
      'conversion_rate': instance.conversionRate,
      'total_tickets_sold': instance.totalTicketsSold,
      'total_revenue': instance.totalRevenue,
      'capacity': instance.capacity,
      'by_ticket_type': instance.byTicketType.map((e) => e.toJson()).toList(),
      'daily': instance.daily.map((e) => e.toJson()).toList(),
    };

const _$EventStatusEnumMap = {
  EventStatus.draft: 'draft',
  EventStatus.pendingReview: 'pending_review',
  EventStatus.published: 'published',
  EventStatus.rejected: 'rejected',
  EventStatus.suspended: 'suspended',
  EventStatus.closed: 'closed',
  EventStatus.cancelled: 'cancelled',
  EventStatus.unknown: 'unknown',
};

_SpaceStats _$SpaceStatsFromJson(Map<String, dynamic> json) => _SpaceStats(
  spaceId: json['space_id'] as String,
  name: json['name'] as String,
  periodDays: (json['period_days'] as num).toInt(),
  views: (json['views'] as num?)?.toInt() ?? 0,
  visitors: (json['visitors'] as num?)?.toInt() ?? 0,
  favorites: (json['favorites'] as num?)?.toInt() ?? 0,
  ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0,
  ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
  newReviews: (json['new_reviews'] as num?)?.toInt() ?? 0,
  announcementViews: (json['announcement_views'] as num?)?.toInt() ?? 0,
  daily:
      (json['daily'] as List<dynamic>?)
          ?.map((e) => DailyPoint.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DailyPoint>[],
);

Map<String, dynamic> _$SpaceStatsToJson(_SpaceStats instance) =>
    <String, dynamic>{
      'space_id': instance.spaceId,
      'name': instance.name,
      'period_days': instance.periodDays,
      'views': instance.views,
      'visitors': instance.visitors,
      'favorites': instance.favorites,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'new_reviews': instance.newReviews,
      'announcement_views': instance.announcementViews,
      'daily': instance.daily.map((e) => e.toJson()).toList(),
    };

_UpcomingEventStat _$UpcomingEventStatFromJson(Map<String, dynamic> json) =>
    _UpcomingEventStat(
      id: json['id'] as String,
      title: json['title'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      status: $enumDecode(
        _$EventStatusEnumMap,
        json['status'],
        unknownValue: EventStatus.unknown,
      ),
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      capacity: (json['capacity'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UpcomingEventStatToJson(_UpcomingEventStat instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'starts_at': instance.startsAt.toIso8601String(),
      'status': _$EventStatusEnumMap[instance.status]!,
      'tickets_sold': instance.ticketsSold,
      'capacity': instance.capacity,
    };

_OrganizerDashboard _$OrganizerDashboardFromJson(Map<String, dynamic> json) =>
    _OrganizerDashboard(
      organizerId: json['organizer_id'] as String,
      periodDays: (json['period_days'] as num).toInt(),
      activeEvents: (json['active_events'] as num?)?.toInt() ?? 0,
      upcomingEvents:
          (json['upcoming_events'] as List<dynamic>?)
              ?.map(
                (e) => UpcomingEventStat.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <UpcomingEventStat>[],
      totalTicketsSold: (json['total_tickets_sold'] as num?)?.toInt() ?? 0,
      views: (json['views'] as num?)?.toInt() ?? 0,
      visitors: (json['visitors'] as num?)?.toInt() ?? 0,
      paidOrders: (json['paid_orders'] as num?)?.toInt() ?? 0,
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      conversionRate: (json['conversion_rate'] as num?)?.toDouble(),
      balance: FinanceBalance.fromJson(json['balance'] as Map<String, dynamic>),
      daily:
          (json['daily'] as List<dynamic>?)
              ?.map((e) => DailyPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DailyPoint>[],
    );

Map<String, dynamic> _$OrganizerDashboardToJson(
  _OrganizerDashboard instance,
) => <String, dynamic>{
  'organizer_id': instance.organizerId,
  'period_days': instance.periodDays,
  'active_events': instance.activeEvents,
  'upcoming_events': instance.upcomingEvents.map((e) => e.toJson()).toList(),
  'total_tickets_sold': instance.totalTicketsSold,
  'views': instance.views,
  'visitors': instance.visitors,
  'paid_orders': instance.paidOrders,
  'tickets_sold': instance.ticketsSold,
  'revenue': instance.revenue,
  'conversion_rate': instance.conversionRate,
  'balance': instance.balance.toJson(),
  'daily': instance.daily.map((e) => e.toJson()).toList(),
};
