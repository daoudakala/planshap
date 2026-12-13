import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/csv_export_button.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../application/finance_editor.dart';
import 'finance_page.dart';

/// /o/:orgId/finance/ledger : grand livre, filtre de type dans l'URL, export CSV.
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key, required this.query});

  final LedgerQuery query;

  void _go(BuildContext context, {LedgerEntryType? type, int page = 1}) =>
      context.go(Routes.organizerFinanceLedger(query.organizerId, type: type?.wire, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.type != null;
    return FinanceTabPage(
      organizerId: query.organizerId,
      tab: FinanceTab.ledger,
      actions: [
        CsvExportButton(
          fileName: 'grand-livre${query.type == null ? '' : '-${query.type!.wire}'}.csv',
          unit: 'écriture',
          build: () async {
            final entries = await fetchAllLedger(ref.read(businessFinanceRepositoryProvider), query);
            return (content: ledgerCsv(entries), rows: entries.length);
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: DropdownButtonFormField<LedgerEntryType?>(
                  key: ValueKey('type|${query.type}'),
                  initialValue: query.type,
                  decoration: const InputDecoration(labelText: 'Type de mouvement'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous les mouvements')),
                    for (final type in LedgerEntryType.values)
                      if (type != LedgerEntryType.unknown) DropdownMenuItem(value: type, child: Text(type.label)),
                  ],
                  onChanged: (value) => _go(context, type: value),
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: PagedList<LedgerEntryItem>(
              async: ref.watch(ledgerProvider(query)),
              offset: query.offset,
              pageSize: financePageSize,
              rowBuilder: (_, entry) => _EntryRow(organizerId: query.organizerId, entry: entry),
              empty: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: filtered ? 'Aucun mouvement de ce type' : 'Aucun mouvement pour l’instant',
                message: filtered
                    ? 'Choisissez un autre type.'
                    : 'Ventes, commissions, frais, remboursements et retraits apparaîtront ici.',
                actionLabel: filtered ? 'Tous les mouvements' : null,
                onAction: filtered ? () => _go(context) : null,
              ),
              onPage: (page) => _go(context, type: query.type, page: page),
              onRetry: () => ref.invalidate(ledgerProvider(query)),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.organizerId, required this.entry});

  final String organizerId;
  final LedgerEntryItem entry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final eventId = entry.eventId;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(width: 160, child: Text(formatDateTime(entry.createdAt), style: muted)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.type.label, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(entry.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
              ],
            ),
          ),
          if (eventId != null)
            TextButton(
              onPressed: () => context.go(Routes.organizerEventOrders(organizerId, eventId)),
              child: const Text('Événement'),
            ),
          SizedBox(
            width: 140,
            child: Text(
              '${entry.isCredit ? '+' : '−'} ${fcfa(entry.amount.abs())}',
              textAlign: TextAlign.end,
              style: text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: entry.isCredit ? AppColors.primary : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}