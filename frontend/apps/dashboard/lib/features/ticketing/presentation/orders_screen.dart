import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/csv_export_button.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../events/presentation/event_page.dart';
import '../application/ticketing_editor.dart';

/// /o/:orgId/events/:eventId/orders : commandes de l'événement, filtrées par statut (dans l'URL).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.organizerId, required this.query});

  final String organizerId;
  final EventOrdersQuery query;

  @override
  Widget build(BuildContext context) => EventTabPage(
    organizerId: organizerId,
    eventId: query.eventId,
    tab: EventTab.orders,
    actions: (context, event) => [
      Consumer(
        builder: (context, ref, _) => CsvExportButton(
          fileName: ordersFileName(event),
          unit: 'commande',
          build: () async {
            final orders = await fetchAllOrders(ref.read(businessTicketingRepositoryProvider), query);
            return (content: ordersCsv(orders), rows: orders.length);
          },
        ),
      ),
    ],
    builder: (context, _) => _Orders(organizerId: organizerId, query: query),
  );
}

class _Orders extends ConsumerWidget {
  const _Orders({required this.organizerId, required this.query});

  final String organizerId;
  final EventOrdersQuery query;

  void _go(BuildContext context, {OrderStatus? status, int page = 1}) =>
      context.go(Routes.organizerEventOrders(organizerId, query.eventId, status: status?.wire, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.status != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DropdownButtonFormField<OrderStatus?>(
                key: ValueKey('status|${query.status}'),
                initialValue: query.status,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                  for (final status in OrderStatus.values)
                    if (status != OrderStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) => _go(context, status: value),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.sm),
          child: Text(
            'Montants : total payé · commission PLAN SHAP · frais de paiement · net pour vous. Cliquez une commande pour le détail.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: PagedList<TicketOrderBusiness>(
            async: ref.watch(eventOrdersProvider(query)),
            offset: query.offset,
            pageSize: eventSalesPageSize,
            rowBuilder: (_, order) => _OrderRow(order: order),
            empty: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: filtered ? 'Aucune commande ne correspond' : 'Aucune commande pour l’instant',
              message: filtered ? 'Choisissez un autre statut.' : 'Les commandes apparaissent dès la première réservation.',
              actionLabel: filtered ? 'Tous les statuts' : null,
              onAction: filtered ? () => _go(context) : null,
            ),
            onPage: (number) => _go(context, status: query.status, page: number),
            onRetry: () => ref.invalidate(eventOrdersProvider(query)),
          ),
        ),
      ],
    );
  }
}

/// Badge de statut d'une commande (couleur de marque une fois payée).
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) => status == OrderStatus.paid
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

/// Ligne : référence et acheteur, billets, montants, statut ; clic → détail.
class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final TicketOrderBusiness order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final o = order.order;

    return InkWell(
      onTap: () => showDialog<void>(context: context, builder: (_) => _OrderDialog(order: order)),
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
                        '${o.reference} · ${order.buyerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${o.ticketCount} billet${o.ticketCount > 1 ? 's' : ''} · ${formatDateTime(o.createdAt)}',
                        style: muted,
                      ),
                      if (!wide) Text('${fcfa(o.subtotal)} · net ${fcfa(order.netAmount)}', style: muted),
                    ],
                  ),
                ),
                if (wide) ...[
                  SizedBox(width: 120, child: Text(fcfa(o.subtotal), textAlign: TextAlign.end, style: text.bodyMedium)),
                  SizedBox(width: 110, child: Text(fcfa(order.commissionAmount), textAlign: TextAlign.end, style: muted)),
                  SizedBox(width: 100, child: Text(fcfa(order.paymentFeeAmount), textAlign: TextAlign.end, style: muted)),
                  SizedBox(
                    width: 120,
                    child: Text(
                      fcfa(order.netAmount),
                      textAlign: TextAlign.end,
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                ],
                SizedBox(
                  width: 170,
                  child: Align(alignment: Alignment.centerLeft, child: OrderStatusBadge(status: o.status)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderDialog extends StatelessWidget {
  const _OrderDialog({required this.order});

  final TicketOrderBusiness order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final o = order.order;

    Widget amount(String label, int value, {bool strong = false}) => Row(
      children: [
        Expanded(child: Text(label, style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null)),
        Text(fcfa(value), style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null),
      ],
    );

    return AlertDialog(
      title: Text('Commande ${o.reference}'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Align(alignment: Alignment.centerLeft, child: OrderStatusBadge(status: o.status)),
              Text(order.buyerName, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              Text([order.buyerPhone, ?order.buyerEmail].join(' · '), style: muted),
              Text(
                [
                  'Créée le ${formatDateTime(o.createdAt)}',
                  if (o.paidAt case final paid?) 'payée le ${formatDateTime(paid)}',
                ].join(' · '),
                style: muted,
              ),
              const Divider(color: AppColors.divider),
              for (final item in o.items) ...[
                Row(
                  children: [
                    Expanded(child: Text('${item.quantity} × ${item.ticketTypeName}')),
                    Text(item.lineTotal == 0 ? 'Gratuit' : fcfa(item.lineTotal)),
                  ],
                ),
                if (item.attendeeNames case final names? when names.isNotEmpty)
                  Text('Participants : ${names.join(', ')}', style: muted),
              ],
              const Divider(color: AppColors.divider),
              amount('Total payé par l’acheteur', o.subtotal, strong: true),
              amount('Commission PLAN SHAP', order.commissionAmount),
              amount('Frais de paiement', order.paymentFeeAmount),
              amount('Net pour l’organisateur', order.netAmount, strong: true),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer'))],
    );
  }
}