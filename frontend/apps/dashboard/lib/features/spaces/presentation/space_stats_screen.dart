import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/stats_widgets.dart';
import '../../../shared/system_screens.dart';

/// /spaces/:spaceId/stats?days=… : statistiques d'un lieu (gestionnaires du lieu).
class SpaceStatsScreen extends ConsumerWidget {
  const SpaceStatsScreen({super.key, required this.spaceId, required this.days});

  final String spaceId;
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (id: spaceId, days: days);
    final async = ref.watch(spaceStatsProvider(query));
    final stats = async.value;

    Widget body;
    if (stats != null) {
      final period = statsPeriodLabel(stats.periodDays);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              StatTile(label: 'Vues de la fiche', value: '${stats.views}', help: period, highlight: true),
              StatTile(label: 'Visiteurs uniques', value: '${stats.visitors}', help: period),
              StatTile(label: 'Favoris', value: '${stats.favorites}', help: 'Total actuel'),
              StatTile(
                label: 'Note',
                value: stats.ratingCount == 0
                    ? '—'
                    : '${stats.ratingAvg.toStringAsFixed(1).replaceAll('.', ',')} / 5',
                help: '${stats.ratingCount} avis · ${stats.newReviews} nouveaux',
              ),
              StatTile(label: 'Vues des annonces', value: '${stats.announcementViews}', help: period),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: TrafficChart(daily: stats.daily),
          ),
        ],
      );
    } else if (async.hasError) {
      final error = async.error;
      final missing = error is ApiException && (error.isNotFound || error.isForbidden);
      body = missing
          ? EmptyState(
              icon: Icons.storefront_outlined,
              title: 'Lieu introuvable',
              message: 'Ce lieu n’existe pas ou vous ne le gérez pas.',
              actionLabel: 'Mes lieux',
              onAction: () => context.go(Routes.spaces),
            )
          : ErrorState(
              message: error is ApiException ? error.userMessage : null,
              onRetry: () => ref.invalidate(spaceStatsProvider(query)),
            );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: stats == null ? 'Statistiques' : 'Statistiques · ${stats.name}',
          subtitle: 'Fréquentation de la fiche dans l’application.',
          actions: [
            StatsPeriodSelector(
              days: days,
              onChanged: (value) => context.go(withStatsDays(Routes.spaceStats(spaceId), value)),
            ),
            TextButton.icon(
              onPressed: () => context.go(Routes.space(spaceId)),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Fiche du lieu'),
            ),
          ],
        ),
        Expanded(child: body),
      ],
    );
  }
}