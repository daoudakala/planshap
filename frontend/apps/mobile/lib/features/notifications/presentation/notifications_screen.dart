import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';
import '../application/notifications_controller.dart';

/// Ouvre l'écran visé par une notification (liste, et plus tard notification push).
void openNotificationTarget(BuildContext context, NotificationTarget target) {
  switch (target) {
    case EventTarget(:final slug):
      context.push(Routes.event(slug));
    case SpaceTarget(:final slug):
      context.push(Routes.space(slug));
    case TicketsTarget():
      context.go(Routes.tickets);
    case OrderTarget(:final orderId):
      context.push(Routes.order(orderId));
    case OrdersTarget():
      context.push(Routes.profileOrders);
    case BusinessTarget():
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('À consulter sur le tableau de bord PLAN SHAP (Web).')));
    case NoTarget():
      break;
  }
}

String timeAgo(DateTime moment, {DateTime? now}) {
  final diff = (now ?? DateTime.now().toUtc()).difference(moment.toUtc());
  if (diff.inMinutes < 1) return "À l'instant";
  if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
  if (diff.inDays == 1) return 'Hier';
  return formatDayMonth(moment);
}

IconData notificationIcon(NotificationType type) => switch (type) {
  NotificationType.ticketPurchased => Icons.confirmation_number_outlined,
  NotificationType.paymentFailed => Icons.error_outline,
  NotificationType.eventCancelled => Icons.event_busy_outlined,
  NotificationType.orderRefunded => Icons.currency_exchange,
  NotificationType.eventReminder => Icons.alarm,
  NotificationType.eventUpdated => Icons.update,
  NotificationType.newEvent || NotificationType.nearbyEvent => Icons.event_outlined,
  NotificationType.promotion => Icons.local_offer_outlined,
  NotificationType.newSpace || NotificationType.spacePublished => Icons.storefront_outlined,
  NotificationType.unknown => Icons.notifications_none,
};

// ---------------------------------------------------------------------------
// Cloche (en-tête de l'Accueil)
// ---------------------------------------------------------------------------

/// Cloche + pastille de non-lues ; invisible sans compte. Relit le badge au retour au premier plan.
class NotificationBell extends ConsumerStatefulWidget {
  const NotificationBell({super.key});

  @override
  ConsumerState<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends ConsumerState<NotificationBell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.read(unreadCountProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    if (!signedIn) return const SizedBox.shrink();
    final unread = ref.watch(unreadCountProvider);

    return IconButton(
      tooltip: unread == 0
          ? 'Notifications'
          : '$unread notification${unread > 1 ? 's' : ''} non lue${unread > 1 ? 's' : ''}',
      onPressed: () => context.push(Routes.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Écran Notifications
// ---------------------------------------------------------------------------

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationListProvider);
    final notifier = ref.read(notificationListProvider.notifier);
    final actions = ref.read(notificationActionsProvider);
    final unread = ref.watch(unreadCountProvider);
    ref.watch(readLocallyProvider);

    final Widget body;
    if (state.isFirstLoad) {
      body = const LoadingState();
    } else if (state.hasFirstPageError) {
      body = ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);
    } else if (state.isEmpty) {
      body = const EmptyState(
        title: 'Aucune notification',
        message: 'Vos billets, rappels et nouveautés apparaîtront ici.',
        icon: Icons.notifications_none,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: actions.refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 600 && !state.hasMoreError) {
              notifier.loadMore();
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.items.length + 1,
            separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (context, index) {
              if (index < state.items.length) {
                final item = state.items[index];
                return _NotificationTile(
                  notification: item,
                  read: actions.isRead(item),
                  onTap: () {
                    actions.markRead(item);
                    openNotificationTarget(context, item.target);
                  },
                );
              }
              if (state.isLoadingMore) {
                return const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingState());
              }
              if (state.hasMoreError) {
                return Center(
                  child: TextButton.icon(
                    onPressed: notifier.loadMore,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                );
              }
              return const SizedBox(height: AppSpacing.xxl);
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Préférences',
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(Routes.notificationPreferences),
          ),
          if (unread > 0)
            TextButton(
              onPressed: () async {
                try {
                  await actions.markAllRead();
                } on ApiException catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.userMessage)));
                  }
                }
              },
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.read, required this.onTap});

  final UserNotification notification;
  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: read ? AppColors.surface : AppColors.primarySoft,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen, vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppSizes.avatarMd,
                height: AppSizes.avatarMd,
                decoration: BoxDecoration(
                  color: read ? AppColors.surfaceMuted : AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(notificationIcon(notification.type), size: AppSizes.iconMd, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: text.bodyMedium?.copyWith(fontWeight: read ? FontWeight.w500 : FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(notification.body, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      timeAgo(notification.createdAt),
                      style: text.labelSmall?.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              if (!read)
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.sm, top: AppSpacing.xs),
                  child: Icon(Icons.circle, size: AppSpacing.sm, color: AppColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
