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
import 'admin_widgets.dart';

/// Relit tout ce qu'un remboursement modifie (files, compteurs, soldes).
void _refreshAfterRefund(WidgetRef ref) {
  ref.invalidate(adminRefundRequiredProvider);
  ref.invalidate(adminQueuesProvider);
  ref.invalidate(adminOverviewProvider);
  ref.invalidate(adminOrganizerBalanceProvider);
}

// ---------------------------------------------------------------------------
// Écran
// ---------------------------------------------------------------------------

/// /admin/finance/refunds : rembourser une commande (par référence) et paiements tardifs sans place.
class AdminRefundsScreen extends ConsumerWidget {
  const AdminRefundsScreen({super.key, required this.offset});

  final int offset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final lateOrders = PagedList<TicketOrderBusiness>(
      async: ref.watch(adminRefundRequiredProvider(offset)),
      offset: offset,
      pageSize: adminPageSize,
      rowBuilder: (_, order) => _OrderRow(order: order),
      empty: const EmptyState(
        icon: Icons.task_alt,
        title: 'Aucun paiement tardif à rembourser',
        message: 'Un paiement reçu après l’expiration d’une commande, sans place restante, apparaît ici.',
      ),
      onPage: (number) => context.go(Routes.adminRefundsWith(page: number)),
      onRetry: () => ref.invalidate(adminRefundRequiredProvider(offset)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Remboursements',
          subtitle: 'L’acheteur est remboursé à 100 % ; la commission PLAN SHAP est rendue à l’organisateur.',
        ),
                Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
          child: Align(
            alignment: Alignment.centerLeft,
            // ConstrainedBox n'a pas de constructeur const
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: const _OrderLookup()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.sm),
          child: Text(
            'Paiements tardifs sans place',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: lateOrders),
      ],
    );
  }
}

/// Recherche d'une commande par sa référence (CMD-2026-…), puis remboursement.
class _OrderLookup extends ConsumerStatefulWidget {
  const _OrderLookup();

  @override
  ConsumerState<_OrderLookup> createState() => _OrderLookupState();
}

class _OrderLookupState extends ConsumerState<_OrderLookup> {
  final _reference = TextEditingController();
  Future<Paginated<TicketOrderBusiness>>? _result;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  void _search() {
    final reference = _reference.text.trim();
    if (reference.isEmpty) return;
    setState(() => _result = ref.read(adminFinanceRepositoryProvider).orders(reference: reference));
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    return AdminCard(
      title: 'Rembourser une commande',
      children: [
        TextField(
          controller: _reference,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            labelText: 'Référence de la commande',
            hintText: 'CMD-2026-XXXXXX',
            suffixIcon: IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: _search),
          ),
        ),
        if (_result != null)
          FutureBuilder<Paginated<TicketOrderBusiness>>(
            future: _result,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                final error = snapshot.error;
                return Text(error is ApiException ? error.userMessage : 'Recherche impossible.');
              }
              final page = snapshot.data;
              if (page == null) return const LinearProgressIndicator();
              if (page.items.isEmpty) return Text('Aucune commande avec cette référence.', style: muted);
              return Column(
                children: [
                  for (final order in page.items)
                    _OrderRow(
                      order: order,
                      onRefunded: () => setState(() => _result = null),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

/// Commande : référence, acheteur, événement, montant, statut, bouton « Rembourser » (payée ou tardive).
class _OrderRow extends ConsumerWidget {
  const _OrderRow({required this.order, this.onRefunded});

  final TicketOrderBusiness order;
  final VoidCallback? onRefunded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final o = order.order;
    final refundable = o.status != OrderStatus.refunded && o.subtotal > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${o.reference} · ${order.buyerName}', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text('${o.event.title} · ${o.ticketCount} billet(s) · ${formatDateTime(o.createdAt)}', style: muted),
                Text([order.buyerPhone, ?order.buyerEmail].join(' · '), style: muted),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(fcfa(o.subtotal), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(width: AppSpacing.md),
          OrderStatusBadge(status: o.status),
          const SizedBox(width: AppSpacing.md),
          if (refundable)
            OutlinedButton(
              onPressed: () async {
                final done = await showOrderRefundDialog(context, order);
                if (done) onRefunded?.call();
              },
              child: const Text('Rembourser'),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dialogues de remboursement (commande, événement annulé)
// ---------------------------------------------------------------------------

/// Remboursement d'une commande ; vrai si effectué.
Future<bool> showOrderRefundDialog(BuildContext context, TicketOrderBusiness order) async =>
    await showDialog<bool>(context: context, builder: (_) => _RefundDialog(order: order)) ?? false;

/// Remboursement de toutes les commandes payées d'un événement annulé ; vrai si lancé.
Future<bool> showEventRefundDialog(BuildContext context, EventBusiness event) async =>
    await showDialog<bool>(context: context, builder: (_) => _RefundDialog(event: event)) ?? false;

class _RefundDialog extends ConsumerStatefulWidget {
  const _RefundDialog({this.order, this.event});

  final TicketOrderBusiness? order;
  final EventBusiness? event;

  @override
  ConsumerState<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends ConsumerState<_RefundDialog> {
  final _reason = TextEditingController();
  bool _manual = false;
  bool _busy = false;
  String? _error;
  String? _reasonError;

  /// Le prestataire a refusé : proposer la confirmation d'un remboursement fait à la main.
  bool _providerFailed = false;
  EventRefundResult? _eventResult;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason.text.trim();
    if (reason.length < 5) {
      setState(() => _reasonError = 'Motif obligatoire (5 caractères minimum)');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _reasonError = null;
    });
    final repository = ref.read(adminFinanceRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final order = widget.order;
      if (order != null) {
        final result = await repository.refundOrder(order.id, reason, manual: _manual);
        _refreshAfterRefund(ref);
        messenger.showSnackBar(
          SnackBar(content: Text('${result.orderReference} remboursée : ${fcfa(result.refundedAmount)}.')),
        );
        if (mounted) Navigator.of(context).pop(true);
      } else {
        final result = await repository.refundEvent(widget.event!.id, reason, manual: _manual);
        _refreshAfterRefund(ref);
        if (mounted) {
          setState(() {
            _busy = false;
            _eventResult = result;
          });
        }
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.userMessage;
          _providerFailed = error.code == 'provider_refund_failed';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final order = widget.order;
    final event = widget.event;
    final done = _eventResult;

    if (done != null) {
      return AlertDialog(
        title: const Text('Remboursement de l’événement'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text('${done.ordersRefunded} commande(s) remboursée(s) · ${fcfa(done.totalRefunded)}'),
              if (done.failures.isEmpty)
                Text('Aucun échec.', style: muted)
              else ...[
                Text(
                  'À reprendre une par une (Remboursements › référence) :',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
                ),
                for (final reference in done.failures) SelectableText(reference),
              ],
            ],
          ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Fermer'))],
      );
    }

    return AlertDialog(
      title: Text(order != null ? 'Rembourser ${order.order.reference} ?' : 'Rembourser tous les acheteurs ?'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            if (order != null) ...[
              Text('${order.buyerName} · ${order.buyerPhone}'),
              Text(
                '${fcfa(order.order.subtotal)} · ${order.order.ticketCount} billet(s) · ${order.order.event.title}',
                style: muted,
              ),
              Text('Les billets sont annulés et les places remises en vente.', style: muted),
            ] else
              Text(
                'Toutes les commandes payées de « ${event!.title} » sont remboursées. '
                'Celles qui échouent sont listées pour être reprises.',
                style: muted,
              ),
            TextField(
              controller: _reason,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(labelText: 'Motif', errorText: _reasonError),
            ),
            if (_providerFailed || _manual)
              CheckboxListTile(
                value: _manual,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) => setState(() => _manual = value ?? false),
                title: const Text('Remboursement déjà fait à la main'),
                subtitle: const Text('L’acheteur a été remboursé hors plateforme (ex. transfert Wave) : on l’enregistre.'),
              ),
            if (_error != null) Text(_error!, style: text.bodyMedium?.copyWith(color: AppColors.error)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: const Text('Retour')),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_manual ? 'Enregistrer le remboursement' : 'Rembourser'),
        ),
      ],
    );
  }
}