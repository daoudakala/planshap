import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

/// Badge de la cloche : nombre de notifications non lues (0 sans compte).
class UnreadCount extends Notifier<int> {
  @override
  int build() {
    final signedIn = ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    if (signedIn) Future.microtask(refresh);
    return 0;
  }

  Future<void> refresh() async {
    if (ref.read(sessionProvider) is! SessionSignedIn) return;
    try {
      final unread = await ref.read(notificationsRepositoryProvider).unreadCount();
      if (ref.mounted) state = unread;
    } on ApiException {
      // Hors-ligne : on garde la dernière valeur
    }
  }

  void set(int unread) => state = unread;
}

final unreadCountProvider = NotifierProvider<UnreadCount, int>(UnreadCount.new);

/// Notifications marquées lues pendant la session (la liste n'est pas rechargée).
class ReadLocally extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return const {};
  }

  void add(String id) => state = {...state, id};

  void clear() => state = const {};
}

final readLocallyProvider = NotifierProvider<ReadLocally, Set<String>>(ReadLocally.new);

/// Liste paginée des notifications (récentes d'abord).
class NotificationList extends PagedNotifier<UserNotification> {
  @override
  PagedState<UserNotification> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<UserNotification>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(notificationsRepositoryProvider).list(page: request, cancelToken: cancelToken);
}

final notificationListProvider = NotifierProvider<NotificationList, PagedState<UserNotification>>(NotificationList.new);

class NotificationActions {
  NotificationActions(this._ref);

  final Ref _ref;

  NotificationsRepository get _repository => _ref.read(notificationsRepositoryProvider);

  bool isRead(UserNotification notification) =>
      notification.isRead || _ref.read(readLocallyProvider).contains(notification.id);

  /// Marque lue en arrière-plan (la navigation n'attend pas le serveur).
  void markRead(UserNotification notification) {
    if (isRead(notification)) return;
    _ref.read(readLocallyProvider.notifier).add(notification.id);
    unawaited(() async {
      try {
        _ref.read(unreadCountProvider.notifier).set(await _repository.markRead(notification.id));
      } on ApiException {
        // Hors-ligne : le badge sera corrigé au prochain rafraîchissement
      }
    }());
  }

  Future<void> markAllRead() async {
    _ref.read(unreadCountProvider.notifier).set(await _repository.markAllRead());
    _ref.read(readLocallyProvider.notifier).clear();
    _ref.invalidate(notificationListProvider);
  }

  Future<void> refresh() async {
    _ref.read(readLocallyProvider.notifier).clear();
    await Future.wait([
      _ref.read(notificationListProvider.notifier).refresh(),
      _ref.read(unreadCountProvider.notifier).refresh(),
    ]);
  }
}

final notificationActionsProvider = Provider<NotificationActions>(NotificationActions.new);
