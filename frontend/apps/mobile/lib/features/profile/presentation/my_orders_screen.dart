import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';

/// Historique des commandes (GET /me/orders).
class MyOrders extends PagedNotifier<TicketOrder> {
  @override
  PagedState<TicketOrder> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<TicketOrder>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(ticketingRepositoryProvider).myOrders(page: request, cancelToken: cancelToken);
}

final myOrdersProvider = NotifierProvider.autoDispose<MyOrders, PagedState<TicketOrder>>(MyOrders.new);

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myOrdersProvider);
    final notifier = ref.read(myOrdersProvider.notifier);

    final Widget body;
    if (state.isFirstLoad) {
      body = const LoadingState();
    } else if (state.hasFirstPageError) {
      body = ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);
    } else if (state.isEmpty) {
      body = EmptyState(
        title: 'Aucune commande',
        message: 'Vos achats de billets apparaîtront ici.',
        icon: Icons.receipt_long_outlined,
        actionLabel: 'Découvrir les événements',
        onAction: () => context.go(Routes.exploreWith(tab: 'events')),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: notifier.refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 600 && !state.hasMoreError) {
              notifier.loadMore();
            }
            return false;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
            children: [
              for (final order in state.items) _OrderTile(order: order),
              if (state.isLoadingMore) const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingState()),
              if (state.hasMoreError)
                Center(
                  child: TextButton.icon(
                    onPressed: notifier.loadMore,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: body,
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final TicketOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final amount = order.isFree || order.subtotal == 0 ? 'Gratuit' : formatFcfa(order.subtotal);
    final count = order.ticketCount;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: order.isPending ? AppColors.warning : AppColors.border),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () => context.push(Routes.order(order.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      label: order.status.label,
                      tone: order.isPaid ? BadgeTone.brand : BadgeTone.neutral,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatEventWhen(order.event.startsAt, order.event.endsAt),
                  style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${order.reference} · $count billet${count > 1 ? 's' : ''}',
                        style: text.labelMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    Text(amount, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
                if (order.isPending) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'En attente de paiement · touchez pour payer ou annuler',
                    style: text.labelSmall?.copyWith(color: AppColors.warning),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
