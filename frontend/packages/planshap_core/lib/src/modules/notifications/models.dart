import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Familles de notifications : seules les « découverte » sont réglables par l'utilisateur.
enum NotificationGroup { discovery, transactional, professional, unknown }

// NotificationType (core/enums.py)
enum NotificationType {
  @JsonValue('new_event')
  newEvent('new_event', NotificationGroup.discovery),
  @JsonValue('nearby_event')
  nearbyEvent('nearby_event', NotificationGroup.discovery),
  @JsonValue('event_reminder')
  eventReminder('event_reminder', NotificationGroup.discovery),
  @JsonValue('event_updated')
  eventUpdated('event_updated', NotificationGroup.discovery),
  @JsonValue('promotion')
  promotion('promotion', NotificationGroup.discovery),
  @JsonValue('new_space')
  newSpace('new_space', NotificationGroup.discovery),
  @JsonValue('ticket_purchased')
  ticketPurchased('ticket_purchased', NotificationGroup.transactional),
  @JsonValue('payment_failed')
  paymentFailed('payment_failed', NotificationGroup.transactional),
  @JsonValue('event_cancelled')
  eventCancelled('event_cancelled', NotificationGroup.transactional),
  @JsonValue('order_refunded')
  orderRefunded('order_refunded', NotificationGroup.transactional),
  @JsonValue('space_published')
  spacePublished('space_published', NotificationGroup.professional),
  unknown('unknown', NotificationGroup.unknown);

  const NotificationType(this.wire, this.group);

  final String wire;
  final NotificationGroup group;
}

// DevicePlatform (core/enums.py)
enum DevicePlatform {
  android('android'),
  ios('ios'),
  web('web');

  const DevicePlatform(this.wire);

  final String wire;
}

/// Écran à ouvrir au toucher d'une notification (traduit en route par l'app).
sealed class NotificationTarget {
  const NotificationTarget();

  /// Lit `data` : {"screen": "event", "slug": "…"}, {"screen": "orders", "order_id": "…"}…
  factory NotificationTarget.fromData(Map<String, dynamic> data) {
    String? text(String key) {
      final value = data[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    final screen = text('screen');
    return switch (screen) {
      'event' when text('slug') != null => EventTarget(text('slug')!),
      'space' when text('slug') != null => SpaceTarget(text('slug')!),
      'tickets' => const TicketsTarget(),
      'orders' when text('order_id') != null => OrderTarget(text('order_id')!),
      'orders' => const OrdersTarget(),
      final String s when s.startsWith('business_') => BusinessTarget(s),
      _ => const NoTarget(),
    };
  }
}

final class EventTarget extends NotificationTarget {
  const EventTarget(this.slug);
  final String slug;
}

final class SpaceTarget extends NotificationTarget {
  const SpaceTarget(this.slug);
  final String slug;
}

final class TicketsTarget extends NotificationTarget {
  const TicketsTarget();
}

final class OrderTarget extends NotificationTarget {
  const OrderTarget(this.orderId);
  final String orderId;
}

final class OrdersTarget extends NotificationTarget {
  const OrdersTarget();
}

/// Écran de l'espace pro (dashboard Web) : pas d'équivalent dans l'app mobile.
final class BusinessTarget extends NotificationTarget {
  const BusinessTarget(this.screen);
  final String screen;
}

final class NoTarget extends NotificationTarget {
  const NoTarget();
}

// NotificationOut
@freezed
abstract class UserNotification with _$UserNotification {
  const UserNotification._();

  const factory UserNotification({
    required String id,
    @JsonKey(unknownEnumValue: NotificationType.unknown) required NotificationType type,
    required String title,
    required String body,
    String? imageUrl,
    @Default(<String, dynamic>{}) Map<String, dynamic> data,
    @Default(false) bool isRead,
    required DateTime createdAt,
  }) = _UserNotification;

  factory UserNotification.fromJson(Map<String, dynamic> json) => _$UserNotificationFromJson(json);

  NotificationTarget get target => NotificationTarget.fromData(data);
}

// NotificationPreferencesOut
@freezed
abstract class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    /// Interrupteur général des notifications push.
    @Default(true) bool pushEnabled,
    @Default(true) bool newEvents,
    @Default(true) bool nearbyEvents,
    @Default(true) bool eventReminders,
    @Default(true) bool eventUpdates,
    @Default(true) bool promotions,
    @Default(true) bool newSpaces,
  }) = _NotificationPreferences;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) => _$NotificationPreferencesFromJson(json);
}

/// NotificationPreferencesUpdate — PATCH : seuls les champs fournis sont envoyés.
class NotificationPreferencesChange {
  const NotificationPreferencesChange({
    this.pushEnabled,
    this.newEvents,
    this.nearbyEvents,
    this.eventReminders,
    this.eventUpdates,
    this.promotions,
    this.newSpaces,
  });

  final bool? pushEnabled;
  final bool? newEvents;
  final bool? nearbyEvents;
  final bool? eventReminders;
  final bool? eventUpdates;
  final bool? promotions;
  final bool? newSpaces;

  Map<String, Object?> toJson() => {
    'push_enabled': ?pushEnabled,
    'new_events': ?newEvents,
    'nearby_events': ?nearbyEvents,
    'event_reminders': ?eventReminders,
    'event_updates': ?eventUpdates,
    'promotions': ?promotions,
    'new_spaces': ?newSpaces,
  };
}