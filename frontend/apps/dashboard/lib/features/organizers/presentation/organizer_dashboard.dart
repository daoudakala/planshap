import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/stats_widgets.dart';

/// Statistiques du tableau de bord de l'organisateur (propriétaires et gestionnaires).
class OrganizerDashboardSection extends ConsumerWidget {
  const OrganizerDashboardSection({super.key, required this.organizerId, required this.days});

  final String organizerId;
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final query = (id: organizerId, days: days);
    final async = ref.watch(organizerDashboardProvider(query));
    final dashboard = async.value;

    Widget body;
    if (dashboard != null) {
      body = _Dashboard(organizerId: organizerId, dashboard: dashboard);
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(organizerDashboardProvider(query)),
      );
    } else {
      body = const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('Activité', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              StatsPeriodSelector(
                days: days,
                onChanged: (value) => context.go(withStatsDays(Routes.organizer(organizerId), value)),
              ),
            ],
          ),
          body,
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.organizerId, required this.dashboard});

  final String organizerId;
  final OrganizerDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final period = statsPeriodLabel(dashboard.periodDays);
    final balance = dashboard.balance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            StatTile(label: 'Vues', value: '${dashboard.views}', help: '${dashboard.visitors} visiteurs · $period'),
            StatTile(
              label: 'Billets vendus',
              value: '${dashboard.ticketsSold}',
              help: '${dashboard.totalTicketsSold} depuis le début',
            ),
            StatTile(label: 'Chiffre d\'affaires', value: fcfa(dashboard.revenue), help: 'Ventes brutes · $period'),
            StatTile(
              label: 'Conversion',
              value: formatPercent(dashboard.conversionRate),
              help: '${dashboard.paidOrders} commandes / ${dashboard.visitors} visiteurs',
            ),
            StatTile(
              label: 'Disponible',
              value: fcfa(balance.available),
              help: '${fcfa(balance.pending)} en attente',
              highlight: true,
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go(Routes.organizerFinance(organizerId)),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: const Text('Voir la finance'),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final charts = [TrafficChart(daily: dashboard.daily), TicketSalesChart(daily: dashboard.daily)];
            if (constraints.maxWidth < 900) {
              return Column(spacing: AppSpacing.md, children: charts);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [for (final chart in charts) Expanded(child: chart)],
            );
          },
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: AppColors.divider),
            borderRadius: AppRadius.mdAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                'Prochains événements · ${dashboard.activeEvents} en ligne',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (dashboard.upcomingEvents.isEmpty)
                Text('Aucun événement à venir.', style: muted)
              else
                for (final event in dashboard.upcomingEvents)
                  InkWell(
                    onTap: () => context.go(Routes.organizerEvent(organizerId, event.id)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(event.title, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                Text(
                                  '${formatDateTime(event.startsAt)} · ${event.status.label}',
                                  style: muted,
                                ),
                                FillBar(ratio: event.fillRatio),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          SizedBox(
                            width: 140,
                            child: Text(
                              event.capacity == null
                                  ? '${event.ticketsSold} billets'
                                  : '${event.ticketsSold} / ${event.capacity}',
                              textAlign: TextAlign.end,
                              style: text.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}