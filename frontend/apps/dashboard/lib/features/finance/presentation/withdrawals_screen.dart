import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../application/finance_editor.dart';
import 'finance_page.dart';
import 'withdrawal_dialog.dart';

/// /o/:orgId/finance/withdrawals : historique des retraits ; demande et annulation (propriétaire).
class WithdrawalsScreen extends ConsumerWidget {
  const WithdrawalsScreen({super.key, required this.query});

  final WithdrawalsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizerId = query.organizerId;
    final owner = isFinanceOwner(ref, organizerId);
    return FinanceTabPage(
      organizerId: organizerId,
      tab: FinanceTab.withdrawals,
      actions: [
        if (owner)
          FilledButton.icon(
            onPressed: () => showWithdrawalDialog(context, organizerId: organizerId),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Demander un retrait'),
          ),
      ],
      child: PagedList<Withdrawal>(
        async: ref.watch(withdrawalsProvider(query)),
        offset: query.offset,
        pageSize: financePageSize,
        rowBuilder: (_, withdrawal) => _WithdrawalRow(organizerId: organizerId, withdrawal: withdrawal, owner: owner),
        empty: const EmptyState(
          icon: Icons.payments_outlined,
          title: 'Aucun retrait pour l’instant',
          message: 'Les fonds deviennent disponibles après la fin de chaque événement.',
        ),
        onPage: (page) => context.go(Routes.organizerFinanceWithdrawals(organizerId, page: page)),
        onRetry: () => ref.invalidate(withdrawalsProvider(query)),
      ),
    );
  }
}

/// Badge du statut d'un retrait (couleur de marque une fois effectué).
class WithdrawalStatusBadge extends StatelessWidget {
  const WithdrawalStatusBadge({super.key, required this.status});

  final WithdrawalStatus status;

  @override
  Widget build(BuildContext context) => status == WithdrawalStatus.completed
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

class _WithdrawalRow extends ConsumerWidget {
  const _WithdrawalRow({required this.organizerId, required this.withdrawal, required this.owner});

  final String organizerId;
  final Withdrawal withdrawal;
  final bool owner;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Annuler le retrait ${withdrawal.reference} ?'),
        content: Text('${fcfa(withdrawal.amount)} seront restitués sur votre solde disponible.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Retour')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Annuler le retrait')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(financeEditorProvider.notifier).cancelWithdrawal(organizerId, withdrawal.id);
    final message = result != null ? 'Retrait annulé : montant restitué.' : ref.read(financeEditorProvider).message;
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(financeEditorProvider.select((s) => s.busy));
    final dates = [
      'Demandé le ${formatDateTime(withdrawal.createdAt)}',
      if (withdrawal.completedAt case final done?) 'effectué le ${formatDateTime(done)}',
      if (withdrawal.closedAt case final closed?) 'clôturé le ${formatDateTime(closed)}',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${withdrawal.reference} · ${fcfa(withdrawal.amount)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text('Vers ${withdrawal.payoutMethod.label}', style: muted),
                Text(dates.join(' · '), style: muted),
                if (withdrawal.externalReference case final reference?)
                  Text('Référence du transfert : $reference', style: muted),
                if (withdrawal.failureReason case final reason? when withdrawal.status != WithdrawalStatus.completed)
                  Text('Motif : $reason', style: muted),
                if (withdrawal.note case final note?) Text('Note : $note', style: muted),
              ],
            ),
          ),
          SizedBox(
            width: 160,
            child: Align(alignment: Alignment.centerLeft, child: WithdrawalStatusBadge(status: withdrawal.status)),
          ),
          SizedBox(
            width: 120,
            child: owner && withdrawal.status.canCancel
                ? TextButton(onPressed: busy ? null : () => _cancel(context, ref), child: const Text('Annuler'))
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}