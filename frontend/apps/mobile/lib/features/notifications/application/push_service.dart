import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../location/application/zone_controller.dart';
import 'notifications_controller.dart';

/// Push actif : Android avec Firebase initialisé (iOS attend une clé APNs).
bool get pushSupported => defaultTargetPlatform == TargetPlatform.android && Firebase.apps.isNotEmpty;

typedef NotificationRoute = ({String location, bool switchTab});

/// Emplacement go_router visé par une notification (null : rien à ouvrir dans l'app).
NotificationRoute? notificationRoute(NotificationTarget target) => switch (target) {
  EventTarget(:final slug) => (location: Routes.event(slug), switchTab: false),
  SpaceTarget(:final slug) => (location: Routes.space(slug), switchTab: false),
  TicketsTarget() => (location: Routes.tickets, switchTab: true),
  OrderTarget(:final orderId) => (location: Routes.order(orderId), switchTab: false),
  OrdersTarget() => (location: Routes.profileOrders, switchTab: false),
  BusinessTarget() || NoTarget() => null,
};

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

class PushService {
  PushService(this._ref);

  final Ref _ref;

  static const _tokenKey = 'planshap.push.token';
  static const _askedKey = 'planshap.push.asked';

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  Future<bool> isAuthorized() async {
    if (!pushSupported) return false;
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Demande système (Android 13+) puis enregistrement du token si accordé.
  Future<bool> requestPermission() async {
    if (!pushSupported) return false;
    final settings = await _messaging.requestPermission();
    final granted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    if (granted) await syncToken();
    return granted;
  }

  /// Envoie le token au backend (connecté + permission accordée).
  Future<void> syncToken([String? fresh]) async {
    if (!pushSupported || _ref.read(sessionProvider) is! SessionSignedIn) return;
    if (!await isAuthorized()) return;
    // ignore: deprecated_member_use — API à tokens conservée tant que le backend envoie aux tokens FCM
    final token = fresh ?? await _messaging.getToken();
    if (token == null) return;
    try {
      await _ref.read(notificationsRepositoryProvider).registerDevice(token: token, platform: DevicePlatform.android);
      await _ref.read(sharedPreferencesProvider).setString(_tokenKey, token);
    } on ApiException {
      // Réessayé au prochain démarrage connecté
    }
  }

  /// Avant la déconnexion (le compte doit encore être authentifié) : plus aucune alerte pour ce compte.
  Future<void> unregister() async {
    if (!pushSupported) return;
    final prefs = _ref.read(sharedPreferencesProvider);
    final token = prefs.getString(_tokenKey);
    if (token != null) {
      try {
        await _ref.read(notificationsRepositoryProvider).unregisterDevice(token);
      } on ApiException {
        // Hors-ligne : le token est supprimé côté Firebase juste après
      }
      await prefs.remove(_tokenKey);
    }
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } on Object {
      // Sans effet si Firebase est indisponible
    }
  }

  bool get alreadyAsked => _ref.read(sharedPreferencesProvider).getBool(_askedKey) ?? false;

  Future<void> markAsked() => _ref.read(sharedPreferencesProvider).setBool(_askedKey, true);
}

final pushServiceProvider = Provider<PushService>(PushService.new);

// ---------------------------------------------------------------------------
// Liaison dans l'arbre de l'app (MaterialApp.router › builder)
// ---------------------------------------------------------------------------

class PushBinding extends ConsumerStatefulWidget {
  const PushBinding({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushBinding> createState() => _PushBindingState();
}

class _PushBindingState extends ConsumerState<PushBinding> {
  final _subscriptions = <StreamSubscription<Object?>>[];
  NotificationRoute? _pending;

  PushService get _push => ref.read(pushServiceProvider);

  @override
  void initState() {
    super.initState();
    if (!pushSupported) return;
    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_onForeground))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_onOpened))
      ..add(_messagingTokenRefresh().listen(_push.syncToken));
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) _onOpened(message);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _push.syncToken());
  }

  // ignore: deprecated_member_use
  Stream<String> _messagingTokenRefresh() => FirebaseMessaging.instance.onTokenRefresh;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _onOpened(RemoteMessage message) {
    _pending = notificationRoute(NotificationTarget.fromData(message.data));
    _flushPending();
  }

  /// Navigation différée tant que la session se restaure (sinon la redirection l'annulerait).
  void _flushPending() {
    final route = _pending;
    if (route == null || ref.read(sessionProvider) is SessionRestoring) return;
    _pending = null;
    _navigate(route);
    ref.read(unreadCountProvider.notifier).refresh();
  }

  void _navigate(NotificationRoute route) {
    final router = ref.read(routerProvider);
    route.switchTab ? router.go(route.location) : router.push(route.location);
  }

  void _onForeground(RemoteMessage message) {
    ref.read(unreadCountProvider.notifier).refresh();
    ref.invalidate(notificationListProvider);
    final title = message.notification?.title;
    if (title == null) return;
    final route = notificationRoute(NotificationTarget.fromData(message.data));
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(title),
        action: route == null ? null : SnackBarAction(label: 'Voir', onPressed: () => _navigate(route)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (pushSupported) {
      ref.listen(sessionProvider, (previous, next) {
        if (next is SessionSignedIn && previous is! SessionSignedIn) _push.syncToken();
        _flushPending();
      });
    }
    return widget.child;
  }
}

// ---------------------------------------------------------------------------
// Permission
// ---------------------------------------------------------------------------

/// Proposée une seule fois, à un moment utile (après le premier achat).
Future<void> askPushPermissionOnce(BuildContext context, WidgetRef ref) async {
  final push = ref.read(pushServiceProvider);
  if (!pushSupported || push.alreadyAsked || await push.isAuthorized()) return;
  await push.markAsked();
  if (!context.mounted) return;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Être prévenu ?'),
      content: const Text(
        'Recevez une alerte quand vos billets sont prêts, la veille de vos événements '
        'et en cas de changement d\'horaire ou d\'annulation.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Plus tard')),
        FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Activer')),
      ],
    ),
  );
  if (accepted == true) await push.requestPermission();
}

/// Tuile des préférences : état des alertes sur ce téléphone + bouton d'activation.
class PushPermissionTile extends ConsumerStatefulWidget {
  const PushPermissionTile({super.key});

  @override
  ConsumerState<PushPermissionTile> createState() => _PushPermissionTileState();
}

class _PushPermissionTileState extends ConsumerState<PushPermissionTile> {
  bool? _authorized;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final authorized = await ref.read(pushServiceProvider).isAuthorized();
    if (mounted) setState(() => _authorized = authorized);
  }

  Future<void> _enable() async {
    final granted = await ref.read(pushServiceProvider).requestPermission();
    if (!mounted) return;
    setState(() => _authorized = granted);
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Autorisez les notifications de PLAN SHAP dans les réglages du téléphone.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!pushSupported) {
      return const ListTile(
        contentPadding: AppSpacing.screenPadding,
        leading: Icon(Icons.notifications_off_outlined),
        title: Text('Alertes sur ce téléphone'),
        subtitle: Text('Bientôt disponibles sur cet appareil. Vos notifications restent visibles dans l\'application.'),
      );
    }
    final authorized = _authorized;
    return ListTile(
      contentPadding: AppSpacing.screenPadding,
      leading: Icon(
        authorized == true ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
        color: authorized == true ? AppColors.success : AppColors.textSecondary,
      ),
      title: const Text('Alertes sur ce téléphone'),
      subtitle: Text(authorized == true ? 'Activées' : 'Désactivées'),
      trailing: authorized == false ? FilledButton(onPressed: _enable, child: const Text('Activer')) : null,
    );
  }
}
