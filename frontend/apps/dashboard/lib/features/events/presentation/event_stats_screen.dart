import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/stats_widgets.dart';
import 'event_page.dart';

/// /o/:orgId/events/:eventId/stats?days=… : statistiques d'un événement.
class EventStatsScreen extends StatelessWidget {
  const EventStatsScreen({super.key, required this.organizerId, required this.eventId, required this.days});

  final String organizerId;
  final String eventId;
  final int days;

  @override
  Widget build(BuildContext context) => EventTabPage(
    organizerId: organizerId,
    eventId: eventId,
    tab: EventTab.stats,
    actions: (context, _) => [
      StatsPeriodSelector(
        days: days,
        onChanged: (value) => context.go(withStatsDays(Routes.organizerEventStats(organizerId, eventId), value)),
      ),
    ],
    builder: (context, _) => _EventStats(query: (id: eventId, days: days)),
  );
}

class _EventStats extends ConsumerWidget {
  const _EventStats({required this.query});

  final StatsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(eventStatsProvider(query));
    final stats = async.value;
    if (stats == null) {
      if (async.hasError) {
        final error = async.error;
        return ErrorState(
          message: error is ApiException ? error.userMessage : null,
          onRetry: () => ref.invalidate(eventStatsProvider(query)),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final period = statsPeriodLabel(stats.periodDays);
    final capacity = stats.capacity;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            StatTile(label: 'Vues', value: '${stats.views}', help: '${stats.visitors} visiteurs · $period'),
            StatTile(label: 'Billets vendus', value: '${stats.ticketsSold}', help: '${stats.paidOrders} commandes · $period'),
            StatTile(label: 'Chiffre d’affaires', value: fcfa(stats.revenue), help: 'Ventes brutes · $period'),
            StatTile(
              label: 'Conversion',
              value: formatPercent(stats.conversionRate),
              help: 'Commandes payées / visiteurs',
            ),
            StatTile(
              label: 'Depuis le début',
              value: capacity == null ? '${stats.totalTicketsSold} billets' : '${stats.totalTicketsSold} / $capacity',
              help: fcfa(stats.totalRevenue),
              highlight: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final charts = [TrafficChart(daily: stats.daily), TicketSalesChart(daily: stats.daily)];
            if (constraints.maxWidth < 900) return Column(spacing: AppSpacing.md, children: charts);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [for (final chart in charts) Expanded(child: chart)],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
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
              Text('Par catégorie de billets', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              Text('Depuis le début des ventes', style: muted),
              if (stats.byTicketType.isEmpty)
                Text('Aucune catégorie de billets.', style: muted)
              else
                for (final type in stats.byTicketType)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Text(
                                '${type.name} · ${type.price == 0 ? 'Gratuit' : fcfa(type.price)}',
                                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              FillBar(ratio: (type.fillRate / 100).clamp(0, 1).toDouble()),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        SizedBox(
                          width: 220,
                          child: Text(
                            '${type.sold} / ${type.quantity} · ${formatPercent(type.fillRate)}\n${fcfa(type.revenue)}',
                            textAlign: TextAlign.end,
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}