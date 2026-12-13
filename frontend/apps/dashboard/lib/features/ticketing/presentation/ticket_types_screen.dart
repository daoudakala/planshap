import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/formatting.dart';
import '../../events/presentation/event_page.dart';
import '../application/ticketing_editor.dart';
import 'ticket_type_dialog.dart';

/// /o/:orgId/events/:eventId/tickets : catégories de billets de l'événement.
class TicketTypesScreen extends StatelessWidget {
  const TicketTypesScreen({super.key, required this.organizerId, required this.eventId});

  final String organizerId;
  final String eventId;

  @override
  Widget build(BuildContext context) => EventTabPage(
    organizerId: organizerId,
    eventId: eventId,
    tab: EventTab.tickets,
    builder: (context, event) => _TicketTypes(organizerId: organizerId, event: event),
  );
}

class _TicketTypes extends ConsumerWidget {
  const _TicketTypes({required this.organizerId, required this.event});

  final String organizerId;
  final EventBusiness event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(eventTicketTypesProvider(event.id));
    final canSell = ref.watch(myOrganizerProvider(organizerId)).value?.canSellTickets ?? false;
    // Annulé ou clôturé : billetterie figée (refus invalid_status)
    final editable = event.status.isEditable;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.textSecondary);

    final types = async.value;
    if (types == null) {
      if (async.hasError) {
        final error = async.error;
        return ErrorState(
          message: error is ApiException ? error.userMessage : null,
          onRetry: () => ref.invalidate(eventTicketTypesProvider(event.id)),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    Future<void> add() => showTicketTypeDialog(
      context,
      eventId: event.id,
      canSell: canSell,
      nextSortOrder: types.isEmpty ? 0 : types.map((t) => t.sortOrder).reduce((a, b) => a > b ? a : b) + 1,
    );

    final capacity = event.capacity;
    final allocated = allocatedQuantity(types);

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (capacity != null)
              Text(
                '$allocated / $capacity places attribuées (jauge de l’événement)',
                style: text.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: allocated > capacity ? AppColors.error : null,
                ),
              )
            else
              Text('$allocated places attribuées · sans jauge', style: muted),
            if (!canSell) Text('Vente payante à partir du niveau 4 : billets gratuits seulement.', style: muted),
            if (editable)
              FilledButton.icon(onPressed: add, icon: const Icon(Icons.add), label: const Text('Ajouter une catégorie')),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (types.isEmpty)
          EmptyState(
            icon: Icons.confirmation_number_outlined,
            title: 'Aucune catégorie de billets',
            message: editable
                ? 'Ajoutez au moins une catégorie (gratuite sur inscription ou payante) pour ouvrir les réservations.'
                : 'Cet événement est figé.',
            actionLabel: editable ? 'Ajouter une catégorie' : null,
            onAction: editable ? add : null,
          )
        else
          for (final type in types) ...[
            _TicketTypeCard(type: type, editable: editable, canSell: canSell),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}

class _TicketTypeCard extends ConsumerWidget {
  const _TicketTypeCard({required this.type, required this.editable, required this.canSell});

  final TicketTypeBusiness type;
  final bool editable;
  final bool canSell;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(ticketTypeEditorProvider.notifier);
    if (type.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Retirer « ${type.name} » de la vente ?'),
          content: const Text('Les billets déjà vendus restent valables. Vous pourrez la remettre en vente.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Retirer')),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final saved = await controller.setActive(type, active: !type.isActive);
    if (!context.mounted) return;
    final message = saved == null
        ? ref.read(ticketTypeEditorProvider).message
        : (saved.isActive ? 'Catégorie remise en vente.' : 'Catégorie retirée de la vente.');
    if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(ticketTypeEditorProvider.select((s) => s.busy));
    final quantity = type.quantity < 1 ? 1 : type.quantity;
    final window = [
      if (type.salesStartAt case final start?) 'dès le ${formatDateTime(start)}',
      if (type.salesEndAt case final end?) 'jusqu’au ${formatDateTime(end)}',
    ];

    return Opacity(
      opacity: type.isActive ? 1 : 0.6,
      child: Container(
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
            Row(
              children: [
                Expanded(
                  child: Text(type.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Text(
                  type.isFree ? 'Gratuit' : fcfa(type.price),
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            if (type.description case final description?) Text(description, style: text.bodyMedium),
            ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    if (type.soldCount > 0) Expanded(flex: type.soldCount, child: const ColoredBox(color: AppColors.primary)),
                    if (type.reservedCount > 0)
                      Expanded(flex: type.reservedCount, child: const ColoredBox(color: AppColors.primarySoft)),
                    if (type.available > 0)
                      Expanded(flex: type.available, child: const ColoredBox(color: AppColors.divider)),
                    if (type.soldCount + type.reservedCount + type.available == 0)
                      const Expanded(child: ColoredBox(color: AppColors.divider)),
                  ],
                ),
              ),
            ),
            Text(
              '${type.soldCount} vendus · ${type.reservedCount} réservés · ${type.available} restants sur $quantity',
              style: text.bodyMedium,
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                type.availability.isOnSale && type.isActive
                    ? StatusBadge(label: type.availability.label, tone: BadgeTone.brand, dense: true)
                    : StatusBadge(label: type.isActive ? type.availability.label : 'Retirée de la vente', dense: true),
                Text(
                  [
                    'max ${type.maxPerOrder} par commande',
                    if (type.requiresAttendeeName) 'nom obligatoire',
                    if (window.isNotEmpty) 'vente ${window.join(' ')}',
                    if (type.isPriceLocked) 'prix figé',
                  ].join(' · '),
                  style: muted,
                ),
              ],
            ),
            if (editable)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: busy ? null : () => _toggle(context, ref),
                    child: Text(type.isActive ? 'Retirer de la vente' : 'Remettre en vente'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => showTicketTypeDialog(context, eventId: type.eventId, canSell: canSell, type: type),
                    child: const Text('Modifier'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}