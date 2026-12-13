import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../application/admin_supervision.dart';
import 'admin_widgets.dart';

/// Badge du statut d'un paiement (confirmé = couleur de marque).
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({super.key, required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) => status == PaymentStatus.succeeded
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

/// /admin/payments : transactions chez les prestataires, plus récentes d'abord.
class AdminPaymentsScreen extends ConsumerWidget {
  const AdminPaymentsScreen({super.key, required this.query});

  final AdminPaymentsQuery query;

  void _go(BuildContext context, AdminPaymentsQuery next, {int page = 1}) =>
      context.go(adminPaymentsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.status != null || query.provider != null || query.orderReference != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(title: 'Paiements', subtitle: 'Transactions chez les prestataires de paiement.'),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: AdminSearchField(
                  initial: query.orderReference,
                  hint: 'Référence de commande',
                  onSearch: (value) => _go(
                    context,
                    (status: query.status, provider: query.provider, orderReference: value, offset: 0),
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<PaymentStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    for (final status in PaymentStatus.values)
                      if (status != PaymentStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                  ],
                  onChanged: (value) => _go(
                    context,
                    (status: value, provider: query.provider, orderReference: query.orderReference, offset: 0),
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                child: AdminSearchField(
                  initial: query.provider,
                  hint: 'Prestataire (ex. mock)',
                  onSearch: (value) => _go(
                    context,
                    (status: query.status, provider: value, orderReference: query.orderReference, offset: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: PagedList<PaymentAdmin>(
            async: ref.watch(adminPaymentsProvider(query)),
            offset: query.offset,
            pageSize: adminPageSize,
            rowBuilder: (_, payment) => _PaymentRow(payment: payment),
            empty: EmptyState(
              icon: Icons.payments_outlined,
              title: filtered ? 'Aucun paiement ne correspond' : 'Aucun paiement',
              message: 'Les paiements apparaissent dès qu’un acheteur clique sur « Payer ».',
              actionLabel: filtered ? 'Retirer les filtres' : 'Actualiser',
              onAction: filtered
                  ? () => _go(context, (status: null, provider: null, orderReference: null, offset: 0))
                  : () => ref.invalidate(adminPaymentsProvider(query)),
            ),
            onPage: (number) => _go(context, query, page: number),
            onRetry: () => ref.invalidate(adminPaymentsProvider(query)),
          ),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final PaymentAdmin payment;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final completed = payment.completedAt;
    final fee = payment.feeAmount;
    final failure = payment.failureReason;

    return InkWell(
      onTap: () => context.go(Routes.adminOrder(payment.orderId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(payment.orderReference, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    [payment.provider, ?payment.method, ?payment.externalReference].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  Text(
                    [
                      'Créé le ${formatDateTime(payment.createdAt)}',
                      if (completed != null) 'terminé le ${formatDateTime(completed)}',
                    ].join(' · '),
                    style: muted,
                  ),
                  if (failure != null) Text(failure, style: text.bodySmall?.copyWith(color: AppColors.error)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fcfa(payment.amount), style: text.titleSmall),
                if (fee != null && fee > 0) Text('frais ${fcfa(fee)}', style: muted),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            PaymentStatusBadge(status: payment.status),
          ],
        ),
      ),
    );
  }
}