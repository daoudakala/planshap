// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserNotification _$UserNotificationFromJson(Map<String, dynamic> json) =>
    _UserNotification(
      id: json['id'] as String,
      type: $enumDecode(
        _$NotificationTypeEnumMap,
        json['type'],
        unknownValue: NotificationType.unknown,
      ),
      title: json['title'] as String,
      body: json['body'] as String,
      imageUrl: json['image_url'] as String?,
      data: json['data'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$UserNotificationToJson(_UserNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$NotificationTypeEnumMap[instance.type]!,
      'title': instance.title,
      'body': instance.body,
      'image_url': instance.imageUrl,
      'data': instance.data,
      'is_read': instance.isRead,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$NotificationTypeEnumMap = {
  NotificationType.newEvent: 'new_event',
  NotificationType.nearbyEvent: 'nearby_event',
  NotificationType.eventReminder: 'event_reminder',
  NotificationType.eventUpdated: 'event_updated',
  NotificationType.promotion: 'promotion',
  NotificationType.newSpace: 'new_space',
  NotificationType.ticketPurchased: 'ticket_purchased',
  NotificationType.paymentFailed: 'payment_failed',
  NotificationType.eventCancelled: 'event_cancelled',
  NotificationType.orderRefunded: 'order_refunded',
  NotificationType.spacePublished: 'space_published',
  NotificationType.unknown: 'unknown',
};

_NotificationPreferences _$NotificationPreferencesFromJson(
  Map<String, dynamic> json,
) => _NotificationPreferences(
  pushEnabled: json['push_enabled'] as bool? ?? true,
  newEvents: json['new_events'] as bool? ?? true,
  nearbyEvents: json['nearby_events'] as bool? ?? true,
  eventReminders: json['event_reminders'] as bool? ?? true,
  eventUpdates: json['event_updates'] as bool? ?? true,
  promotions: json['promotions'] as bool? ?? true,
  newSpaces: json['new_spaces'] as bool? ?? true,
);

Map<String, dynamic> _$NotificationPreferencesToJson(
  _NotificationPreferences instance,
) => <String, dynamic>{
  'push_enabled': instance.pushEnabled,
  'new_events': instance.newEvents,
  'nearby_events': instance.nearbyEvents,
  'event_reminders': instance.eventReminders,
  'event_updates': instance.eventUpdates,
  'promotions': instance.promotions,
  'new_spaces': instance.newSpaces,
};
