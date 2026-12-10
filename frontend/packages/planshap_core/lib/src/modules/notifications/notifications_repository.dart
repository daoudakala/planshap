import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../pagination/paginated.dart';
import '../../providers.dart';
import 'models.dart';

Map<String, dynamic> _map(Object? json) => Map<String, dynamic>.from(json! as Map);

int _unread(Object? json) => (_map(json)['unread'] as num?)?.toInt() ?? 0;

/// Notifications de l'utilisateur connecté (/me/notifications).
class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  static const _base = '/me/notifications';

  Future<Paginated<UserNotification>> list({
    bool unreadOnly = false,
    PageRequest page = const PageRequest(),
    CancelToken? cancelToken,
  }) => _api.getPage(
    _base,
    item: UserNotification.fromJson,
    page: page,
    query: {if (unreadOnly) 'unread_only': true},
    cancelToken: cancelToken,
  );

  /// Badge de la cloche.
  Future<int> unreadCount({CancelToken? cancelToken}) =>
      _api.get('$_base/unread-count', cancelToken: cancelToken, parse: _unread);

  /// Renvoie le nouveau nombre de non-lues.
  Future<int> markRead(String notificationId) =>
      _api.post('$_base/${Uri.encodeComponent(notificationId)}/read', parse: _unread);

  Future<int> markAllRead() => _api.post('$_base/read-all', parse: _unread);

  // --- Appareils (push) ---

  /// Au démarrage connecté et à chaque renouvellement du jeton Firebase.
  Future<void> registerDevice({required String token, required DevicePlatform platform}) => _api.put<void>(
    '$_base/devices',
    body: {'token': token, 'platform': platform.wire},
    parse: ApiClient.noContent,
  );

  /// À la déconnexion : l'appareil ne reçoit plus les notifications du compte.
  Future<void> unregisterDevice(String token) =>
      _api.post<void>('$_base/devices/remove', body: {'token': token}, parse: ApiClient.noContent);

  // --- Préférences ---

  Future<NotificationPreferences> preferences() =>
      _api.get('$_base/preferences', parse: (json) => NotificationPreferences.fromJson(_map(json)));

  Future<NotificationPreferences> updatePreferences(NotificationPreferencesChange change) => _api.patch(
    '$_base/preferences',
    body: change.toJson(),
    parse: (json) => NotificationPreferences.fromJson(_map(json)),
  );
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);