import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/stats_widgets.dart';
import '../../../shared/system_screens.dart';

// ---------------------------------------------------------------------------
// Contenu (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// Une file de travail de l'équipe ; `path` : écran de la file (null tant qu'il n'existe pas).
typedef QueueItem = ({String label, String help, int count, String? path});

/// Les six files, dans l'ordre de priorité (ce qui bloque un lancement ou de l'argent d'abord).
List<QueueItem> adminQueueItems(AdminQueues queues) => [
  (label: 'Événements à valider', help: 'En attente de publication', count: queues.eventsToReview, path: Routes.adminEvents),
  (label: 'Lieux à valider', help: 'En attente de publication', count: queues.spacesToReview, path: Routes.adminSpaces),
  (label: 'Retraits à traiter', help: 'Demandes en attente', count: queues.pendingWithdrawals, path: Routes.adminWithdrawals),
  (label: 'Moyens de retrait', help: 'À vérifier avant usage', count: queues.payoutMethodsToVerify, path: Routes.adminPayoutMethods),
  (label: 'Remboursements', help: 'Paiements tardifs sans place', count: queues.refundsRequired, path: Routes.adminOrdersWith(refund: true)),
  (label: 'Avis signalés', help: 'Signalements ouverts', count: queues.openReports, path: Routes.adminReports),
];

/// Valeur affichée d'une ligne de classement.
String categoryRanking(RankedItem item) => '${item.value} vues · ${item.secondary ?? 0} lieux';
String spaceRanking(RankedItem item) => '${item.value} vues';
String eventRanking(RankedItem item) => '${item.value} commandes · ${fcfa(item.secondary ?? 0)}';
String searchRanking(RankedItem item) => '${item.value} recherches';

// ---------------------------------------------------------------------------
// Écran
// ---------------------------------------------------------------------------

/// /admin?days=… : vue d'ensemble de la plateforme (administrateurs).
class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: "Vue d'ensemble",
          subtitle: 'Activité de la plateforme et travail en attente.',
          actions: [
            StatsPeriodSelector(days: days, onChanged: (value) => context.go(withStatsDays(Routes.admin, value))),
            IconButton(
              tooltip: 'Actualiser',
              icon: const Icon(Icons.refresh),
              onPressed: () {
                ref.invalidate(adminQueuesProvider);
                ref.invalidate(adminOverviewProvider(days));
              },
            ),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
            children: [
              const _QueuesSection(),
              const SizedBox(height: AppSpacing.xl),
              _OverviewSection(days: days),
            ],
          ),
        ),
      ],
    );
  }
}

/// Encadré « À traiter » : six compteurs, mis en avant quand il reste du travail.
class _QueuesSection extends ConsumerWidget {
  const _QueuesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(adminQueuesProvider);
    final queues = async.value;

    Widget body;
    if (queues != null) {
      body = Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final item in adminQueueItems(queues))
            _QueueTile(item: item),
        ],
      );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(adminQueuesProvider),
      );
    } else {
      body = const SizedBox(height: 96, child: Center(child: CircularProgressIndicator()));
    }

    final total = queues?.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          total == null ? 'À traiter' : (total == 0 ? 'À traiter · tout est à jour' : 'À traiter · $total'),
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        body,
      ],
    );
  }
}

/// Compteur d'une file ; cliquable quand l'écran de la file existe.
class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.item});

  final QueueItem item;

  @override
  Widget build(BuildContext context) {
    final tile = StatTile(label: item.label, value: '${item.count}', help: item.help, highlight: item.count > 0);
    final path = item.path;
    if (path == null) return tile;
    return Tooltip(
      message: 'Ouvrir la file',
      child: InkWell(borderRadius: AppRadius.mdAll, onTap: () => context.go(path), child: tile),
    );
  }
}

/// Indicateurs, courbes et classements de la période.
class _OverviewSection extends ConsumerWidget {
  const _OverviewSection({required this.days});

  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminOverviewProvider(days));
    final overview = async.value;

    if (overview != null) return _Overview(overview: overview);
    if (async.hasError) {
      final error = async.error;
      return ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(adminOverviewProvider(days)),
      );
    }
    return const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()));
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final period = statsPeriodLabel(overview.periodDays);
    TextStyle? heading() => text.titleLarge?.copyWith(fontWeight: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text('Plateforme', style: heading()),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            StatTile(
              label: 'Utilisateurs',
              value: '${overview.usersTotal}',
              help: '+${overview.usersNew} nouveaux · $period',
            ),
            StatTile(label: 'Utilisateurs actifs', value: '${overview.usersActive}', help: 'Connectés · $period'),
            StatTile(
              label: 'Organisateurs vendeurs',
              value: '${overview.organizersSelling} / ${overview.organizersTotal}',
              help: 'Autorisés à vendre des billets',
            ),
            StatTile(label: 'Lieux publiés', value: '${overview.spacesPublished}'),
            StatTile(label: 'Événements à venir', value: '${overview.eventsUpcoming}', help: 'Publiés'),
            StatTile(label: 'Villes couvertes', value: '${overview.citiesCovered}', help: 'Avec au moins un lieu'),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Argent · $period', style: heading()),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            StatTile(label: 'Ventes brutes', value: fcfa(overview.grossSales), highlight: true),
            StatTile(label: 'Commissions', value: fcfa(overview.commissions), help: 'Revenu PLAN SHAP'),
            StatTile(label: 'Billets vendus', value: '${overview.ticketsSold}', help: 'Payants et gratuits'),
            StatTile(label: 'Paiements réussis', value: '${overview.successfulPayments}'),
            StatTile(
              label: 'Retraits effectués',
              value: fcfa(overview.withdrawalsCompleted),
              help: '${overview.withdrawalsPending} en cours',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final charts = [AdminSalesChart(daily: overview.daily), AdminActivityChart(daily: overview.daily)];
            if (constraints.maxWidth < 900) return Column(spacing: AppSpacing.md, children: charts);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [for (final chart in charts) Expanded(child: chart)],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Classements · $period', style: heading()),
        LayoutBuilder(
          builder: (context, constraints) {
            final cards = [
              _RankingCard(title: 'Catégories', items: overview.topCategories, line: categoryRanking),
              _RankingCard(title: 'Lieux les plus vus', items: overview.topSpaces, line: spaceRanking),
              _RankingCard(title: 'Événements', items: overview.topEvents, line: eventRanking),
              _RankingCard(title: 'Recherches', items: overview.popularSearches, line: searchRanking),
            ];
            final columns = constraints.maxWidth >= 900 ? 2 : 1;
            final width = (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [for (final card in cards) SizedBox(width: width, child: card)],
            );
          },
        ),
      ],
    );
  }
}

/// Classement : rang, libellé, valeur.
class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.title, required this.items, required this.line});

  final String title;
  final List<RankedItem> items;
  final String Function(RankedItem item) line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return Container(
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
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (items.isEmpty)
            Text('Aucune donnée sur la période.', style: muted)
          else
            for (final (index, item) in items.indexed)
              Row(
                children: [
                  SizedBox(width: 28, child: Text('${index + 1}.', style: muted)),
                  Expanded(child: Text(item.label, overflow: TextOverflow.ellipsis, style: text.bodyMedium)),
                  const SizedBox(width: AppSpacing.md),
                  Text(line(item), style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
        ],
      ),
    );
  }
}