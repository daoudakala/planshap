import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../../ticketing/presentation/orders_screen.dart' show OrderStatusBadge;
import '../application/admin_supervision.dart';
import 'admin_payments_screen.dart' show PaymentStatusBadge;
import 'admin_refunds_screen.dart' show showOrderRefundDialog;
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// Liste
// ---------------------------------------------------------------------------

/// /admin/orders : toutes les commandes de la plateforme.
class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key, required this.query});

  final AdminOrdersQuery query;

  void _go(BuildContext context, AdminOrdersQuery next, {int page = 1}) =>
      context.go(adminOrdersLocation(next, page: page));

  AdminOrdersQuery _with({
    OrderStatus? status,
    String? eventId,
    String? reference,
    bool? refundRequired,
    bool clearStatus = false,
    bool clearEvent = false,
    bool clearReference = false,
  }) => (
    status: clearStatus ? null : status ?? query.status,
    eventId: clearEvent ? null : eventId ?? query.eventId,
    reference: clearReference ? null : reference ?? query.reference,
    refundRequired: refundRequired ?? query.refundRequired,
    offset: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminOrdersProvider(query));
    final filtered = query.status != null || query.eventId != null || query.reference != null || query.refundRequired;
    final eventId = query.eventId;
    final eventTitle = async.value?.items.firstOrNull?.order.event.title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(title: 'Commandes', subtitle: 'Toutes les commandes de billets de la plateforme.'),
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
                  initial: query.reference,
                  hint: 'Référence (PSH-…)',
                  onSearch: (value) => _go(context, _with(reference: value, clearReference: value == null)),
                ),
              ),
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<OrderStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    for (final status in OrderStatus.values)
                      if (status != OrderStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                  ],
                  onChanged: (value) => _go(context, _with(status: value, clearStatus: value == null)),
                ),
              ),
              FilterChip(
                label: const Text('À rembourser'),
                tooltip: 'Paiements reçus après expiration, sans place',
                selected: query.refundRequired,
                onSelected: (value) => _go(context, _with(refundRequired: value)),
              ),
              if (eventId != null)
                InputChip(
                  avatar: const Icon(Icons.event_outlined, size: 18),
                  label: Text('Événement : ${eventTitle ?? '…'}'),
                  onPressed: () => context.go(Routes.adminEvent(eventId)),
                  onDeleted: () => _go(context, _with(clearEvent: true)),
                  deleteButtonTooltipMessage: 'Tous les événements',
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: PagedList<TicketOrderBusiness>(
            async: async,
            offset: query.offset,
            pageSize: adminPageSize,
            rowBuilder: (_, order) => _OrderRow(item: order),
            empty: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: filtered ? 'Aucune commande ne correspond' : 'Aucune commande',
              message: query.refundRequired
                  ? 'Aucun paiement tardif à rembourser.'
                  : 'Changez de référence, de statut ou d’événement.',
              actionLabel: filtered ? 'Retirer les filtres' : 'Actualiser',
              onAction: filtered
                  ? () => _go(context, (status: null, eventId: null, reference: null, refundRequired: false, offset: 0))
                  : () => ref.invalidate(adminOrdersProvider(query)),
            ),
            onPage: (number) => _go(context, query, page: number),
            onRetry: () => ref.invalidate(adminOrdersProvider(query)),
          ),
        ),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.item});

  final TicketOrderBusiness item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final order = item.order;
    return InkWell(
      onTap: () => context.go(Routes.adminOrder(item.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  SelectableText(order.reference, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    '${item.buyerName} · ${order.event.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  Text(
                    '${order.ticketCount} billet${order.ticketCount > 1 ? 's' : ''} · ${formatDateTime(order.createdAt)}',
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(order.isFree ? 'Gratuit' : fcfa(order.subtotal), style: text.titleSmall),
            const SizedBox(width: AppSpacing.md),
            OrderStatusBadge(status: order.status),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fiche
// ---------------------------------------------------------------------------

/// /admin/orders/:orderId : acheteur, lignes, décomposition, paiements, remboursement.
class AdminOrderScreen extends ConsumerWidget {
  const AdminOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminOrderProvider(orderId));
    final item = async.value;

    Widget header(String title, {String? subtitle}) => PageHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.go(auditOfTarget(orderId)),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
        TextButton.icon(
          onPressed: () => context.go(Routes.adminOrders),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Commandes'),
        ),
      ],
    );

    if (item == null) {
      final error = async.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header('Commande'),
          Expanded(
            child: async.hasError
                ? (error is ApiException && error.statusCode == 404
                      ? const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Commande introuvable',
                          message: 'Le lien est peut-être incorrect.',
                        )
                      : ErrorState(
                          message: error is ApiException ? error.userMessage : null,
                          onRetry: () => ref.invalidate(adminOrderProvider(orderId)),
                        ))
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    final order = item.order;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(order.reference, subtitle: '${order.status.label} · ${formatDateTime(order.createdAt)}'),
        Expanded(
          child: AdminReviewLayout(
            preview: [_OrderDetails(item: item), _OrderPayments(reference: order.reference)],
            actions: [_Amounts(item: item), _RefundCard(item: item)],
          ),
        ),
      ],
    );
  }
}

class _OrderDetails extends StatelessWidget {
  const _OrderDetails({required this.item});

  final TicketOrderBusiness item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final order = item.order;
    final event = order.event;
    final paidAt = order.paidAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AdminCard(
          title: 'Acheteur',
          children: [
            AdminInfoLine(label: 'Nom', value: item.buyerName),
            AdminInfoLine(label: 'Téléphone', value: item.buyerPhone),
            AdminInfoLine(label: 'E-mail', value: item.buyerEmail),
          ],
        ),
        AdminCard(
          title: 'Commande',
          trailing: TextButton(
            onPressed: () => context.go(Routes.adminEvent(event.id)),
            child: const Text('Voir l’événement'),
          ),
          children: [
            AdminInfoLine(label: 'Événement', value: event.title),
            AdminInfoLine(label: 'Date', value: formatPeriod(event.startsAt, event.endsAt)),
            AdminInfoLine(label: 'Lieu', value: event.venueName),
            AdminInfoLine(label: 'Créée le', value: formatDateTime(order.createdAt)),
            if (paidAt != null) AdminInfoLine(label: 'Payée le', value: formatDateTime(paidAt)),
            const Divider(color: AppColors.divider),
            for (final line in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${line.quantity} × ${line.ticketTypeName}',
                            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(line.lineTotal == 0 ? 'Gratuit' : fcfa(line.lineTotal)),
                      ],
                    ),
                    if (line.attendeeNames?.isNotEmpty ?? false)
                      Text(line.attendeeNames!.join(', '), style: muted),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Paiements de la commande (une commande peut avoir plusieurs tentatives).
class _OrderPayments extends ConsumerWidget {
  const _OrderPayments({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final async = ref.watch(adminOrderPaymentsProvider(reference));
    final payments = async.value;

    return AdminCard(
      title: 'Paiements',
      trailing: TextButton(
        onPressed: () => context.go(Routes.adminPaymentsWith(reference: reference)),
        child: const Text('Ouvrir dans Paiements'),
      ),
      children: [
        if (payments == null && async.hasError)
          Text('Paiements indisponibles.', style: muted)
        else if (payments == null)
          const LinearProgressIndicator()
        else if (payments.isEmpty)
          Text('Aucun paiement (commande gratuite ou jamais payée).', style: muted)
        else
          for (final payment in payments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [payment.provider, ?payment.method, ?payment.externalReference].join(' · '),
                          style: text.bodyMedium,
                        ),
                        Text(
                          [
                            formatDateTime(payment.createdAt),
                            if (payment.completedAt != null) 'terminé ${formatDateTime(payment.completedAt!)}',
                            ?payment.failureReason,
                          ].join(' · '),
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  Text(fcfa(payment.amount)),
                  const SizedBox(width: AppSpacing.sm),
                  PaymentStatusBadge(status: payment.status),
                ],
              ),
            ),
      ],
    );
  }
}

class _Amounts extends StatelessWidget {
  const _Amounts({required this.item});

  final TicketOrderBusiness item;

  @override
  Widget build(BuildContext context) {
    final order = item.order;
    return AdminCard(
      title: 'Montants',
      children: [
        AdminInfoLine(label: 'Total payé', value: order.isFree ? 'Gratuit' : fcfa(order.subtotal)),
        AdminInfoLine(label: 'Commission PLAN SHAP', value: fcfa(item.commissionAmount)),
        AdminInfoLine(label: 'Frais du prestataire', value: fcfa(item.paymentFeeAmount)),
        AdminInfoLine(label: 'Net organisateur', value: fcfa(item.netAmount)),
      ],
    );
  }
}

/// Rembourser : proposé dès qu'un paiement a réussi et que la commande n'est pas remboursée
/// (paiements tardifs compris) ; le backend reste juge (billet utilisé, commande gratuite…).
class _RefundCard extends ConsumerWidget {
  const _RefundCard({required this.item});

  final TicketOrderBusiness item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final order = item.order;
    final payments = ref.watch(adminOrderPaymentsProvider(order.reference)).value ?? const <PaymentAdmin>[];
    final paid = payments.any((p) => p.status == PaymentStatus.succeeded);
    final refunded = order.status == OrderStatus.refunded;

    Future<void> refund() async {
      final done = await showOrderRefundDialog(context, item);
      if (!done) return;
      ref
        ..invalidate(adminOrderProvider(item.id))
        ..invalidate(adminOrdersProvider)
        ..invalidate(adminOrderPaymentsProvider(order.reference))
        ..invalidate(adminPaymentsProvider)
        ..invalidate(adminRefundRequiredProvider)
        ..invalidate(adminQueuesProvider);
    }

    return AdminCard(
      title: 'Remboursement',
      children: [
        if (refunded)
          Text('Commande remboursée.', style: text.bodyMedium)
        else if (!paid)
          Text('Aucun paiement réussi : rien à rembourser.', style: muted)
        else ...[
          Text('Rembourse l’acheteur chez le prestataire et annule ses billets.', style: muted),
          FilledButton.icon(onPressed: refund, icon: const Icon(Icons.undo), label: const Text('Rembourser')),
        ],
      ],
    );
  }
}