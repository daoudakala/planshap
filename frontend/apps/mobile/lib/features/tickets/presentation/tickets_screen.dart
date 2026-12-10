import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';
import '../application/my_tickets.dart';

/// Onglet « Mes billets » : À venir · Passés.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: _TicketsAppBar(),
      body: TabBarView(
        children: [
          _TicketList(scope: TicketScope.upcoming),
          _TicketList(scope: TicketScope.past),
        ],
      ),
    ),
  );
}

class _TicketsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _TicketsAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('Mes billets'),
    bottom: const TabBar(
      tabs: [
        Tab(text: 'À venir'),
        Tab(text: 'Passés'),
      ],
    ),
  );
}

String offlineLabel(DateTime savedAt) =>
    'Hors ligne · billets enregistrés le ${formatDayMonth(savedAt)} à ${formatHour(savedAt)}';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.savedAt});

  final DateTime savedAt;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(color: AppColors.warningSoft, borderRadius: AppRadius.mdAll),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_rounded, size: AppSizes.iconMd, color: AppColors.warning),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(offlineLabel(savedAt), style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}

class _TicketList extends ConsumerWidget {
  const _TicketList({required this.scope});

  final TicketScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = myTicketsProvider(scope);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final offlineSince = scope == TicketScope.upcoming ? ref.watch(ticketsOfflineProvider) : null;
    final upcoming = scope == TicketScope.upcoming;

    if (state.isFirstLoad) return const LoadingState();
    if (state.hasFirstPageError) {
      return ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);
    }
    if (state.isEmpty) {
      return EmptyState(
        title: upcoming ? 'Aucun billet à venir' : 'Aucun billet passé',
        message: upcoming ? "Vos billets apparaîtront ici après l'achat." : null,
        icon: Icons.confirmation_number_outlined,
        actionLabel: upcoming ? 'Découvrir les événements' : null,
        onAction: upcoming ? () => context.go(Routes.exploreWith(tab: 'events')) : null,
      );
    }

    final items = state.items;
    return RefreshIndicator(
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
            if (offlineSince != null) ...[OfflineBanner(savedAt: offlineSince), const SizedBox(height: AppSpacing.md)],
            for (final ticket in items) _TicketTile(ticket: ticket),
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
}

class _TicketTile extends StatelessWidget {
  const _TicketTile({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final event = ticket.event;
    final valid = ticket.status == TicketStatus.valid;
    final holder = ticket.attendeeName;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () => context.push(Routes.ticket(ticket.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppNetworkImage(
                  url: event.coverUrl,
                  width: AppSizes.avatarLg,
                  height: AppSizes.avatarLg,
                  borderRadius: AppRadius.mdAll,
                  fallbackIcon: Icons.confirmation_number_outlined,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        formatEventWhen(event.startsAt, event.endsAt),
                        style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                      Text(event.venueName, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        holder == null ? ticket.ticketTypeName : '${ticket.ticketTypeName} · $holder',
                        style: text.labelMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StatusBadge(label: ticket.status.label, tone: valid ? BadgeTone.brand : BadgeTone.neutral, dense: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
