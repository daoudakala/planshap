import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import 'finance_page.dart';
import 'withdrawal_dialog.dart';

/// /o/:orgId/finance : soldes, décomposition, bilan par événement (page dans l'URL).
class FinanceOverviewScreen extends ConsumerWidget {
  const FinanceOverviewScreen({super.key, required this.query});

  final EventFinancesQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizerId = query.organizerId;
    final owner = isFinanceOwner(ref, organizerId);
    final balance = ref.watch(financeBalanceProvider(organizerId));

    return FinanceTabPage(
      organizerId: organizerId,
      tab: FinanceTab.overview,
      actions: [
        if (owner)
          FilledButton.icon(
            onPressed: balance.value == null ? null : () => showWithdrawalDialog(context, organizerId: organizerId),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Demander un retrait'),
          ),
      ],
      child: asyncBody(
        balance,
        (value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
              child: _Balance(balance: value),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.sm),
              child: Text(
                'Par événement',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: PagedList<EventFinance>(
                async: ref.watch(eventFinancesProvider(query)),
                offset: query.offset,
                pageSize: financePageSize,
                rowBuilder: (_, finance) => _EventFinanceRow(organizerId: organizerId, finance: finance),
                empty: const EmptyState(
                  icon: Icons.event_outlined,
                  title: 'Aucune vente pour l’instant',
                  message: 'Le bilan de chaque événement apparaît dès sa première vente payante.',
                ),
                onPage: (page) => context.go(Routes.organizerFinanceWith(organizerId, page: page)),
                onRetry: () => ref.invalidate(eventFinancesProvider(query)),
              ),
            ),
          ],
        ),
        onRetry: () => ref.invalidate(financeBalanceProvider(organizerId)),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.balance});

  final FinanceBalance balance;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final hold = balance.fundsHoldHours;

    Widget card(String label, int amount, String help, {bool highlight = false}) => Container(
      width: 230,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primarySoft : Theme.of(context).colorScheme.surface,
        border: Border.all(color: highlight ? AppColors.primary : AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            fcfa(amount),
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primary : null,
            ),
          ),
          Text(help, style: muted),
        ],
      ),
    );

    Widget line(String label, int amount, {bool negative = false, bool strong = false}) => Row(
      children: [
        Expanded(child: Text(label, style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null)),
        Text(
          amount == 0 ? fcfa(0) : '${negative ? '− ' : ''}${fcfa(amount)}',
          style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null,
        ),
      ],
    );

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            card('Disponible', balance.available, 'Peut être retiré maintenant', highlight: true),
            card(
              'En attente',
              balance.pending,
              hold == 0 ? 'Disponible à la fin de l’événement' : 'Disponible $hold h après la fin de l’événement',
            ),
            card('Retraits en cours', balance.withdrawalsInProgress, 'Demandés, en traitement'),
            card('Déjà retiré', balance.withdrawn, 'Transferts effectués'),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider),
              borderRadius: AppRadius.mdAll,
            ),
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                line('Ventes brutes', balance.grossSales),
                line('Commission PLAN SHAP', balance.commission, negative: true),
                line('Frais de paiement', balance.paymentFees, negative: true),
                line('Remboursements', balance.refunds, negative: true),
                if (balance.adjustments != 0)
                  line('Ajustements', balance.adjustments.abs(), negative: balance.adjustments < 0),
                const Divider(color: AppColors.divider),
                line('Gains nets', balance.netEarned, strong: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EventFinanceRow extends StatelessWidget {
  const _EventFinanceRow({required this.organizerId, required this.finance});

  final String organizerId;
  final EventFinance finance;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    return InkWell(
      onTap: () => context.go(Routes.organizerEventOrders(organizerId, finance.eventId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        finance.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${formatPeriod(finance.startsAt, finance.endsAt)} · '
                        '${finance.ticketsSold} billet${finance.ticketsSold > 1 ? 's' : ''} payant${finance.ticketsSold > 1 ? 's' : ''}',
                        style: muted,
                      ),
                      if (!wide)
                        Text('${fcfa(finance.grossSales)} · net ${fcfa(finance.net)}', style: muted),
                    ],
                  ),
                ),
                if (wide) ...[
                  SizedBox(width: 120, child: Text(fcfa(finance.grossSales), textAlign: TextAlign.end)),
                  SizedBox(width: 110, child: Text('− ${fcfa(finance.commission)}', textAlign: TextAlign.end, style: muted)),
                  SizedBox(width: 100, child: Text('− ${fcfa(finance.paymentFees)}', textAlign: TextAlign.end, style: muted)),
                  if (finance.refunds > 0)
                    SizedBox(width: 110, child: Text('− ${fcfa(finance.refunds)}', textAlign: TextAlign.end, style: muted)),
                  SizedBox(
                    width: 120,
                    child: Text(
                      fcfa(finance.net),
                      textAlign: TextAlign.end,
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                ],
                SizedBox(
                  width: 190,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: finance.isAvailable
                        ? const StatusBadge(label: 'Disponible', tone: BadgeTone.brand, dense: true)
                        : StatusBadge(label: 'Le ${formatDateTime(finance.fundsAvailableAt)}', dense: true),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}