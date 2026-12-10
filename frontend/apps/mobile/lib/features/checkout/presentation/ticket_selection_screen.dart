import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/account_prompt.dart';
import '../../../shared/formatting.dart';
import '../application/ticket_cart.dart';

/// « Choisir vos billets » (/events/:slug/tickets).
class TicketSelectionScreen extends ConsumerWidget {
  const TicketSelectionScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(eventDetailProvider(slug));
    final event = detail.value?.summary;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Choisir vos billets')),
        body: detail.hasError
            ? ErrorState(onRetry: () => ref.invalidate(eventDetailProvider(slug)))
            : const LoadingState(),
      );
    }

    final types = ref.watch(ticketTypesProvider(event.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir vos billets')),
      body: switch (types) {
        AsyncValue(:final value?) => _SelectionBody(event: event, types: value),
        AsyncValue(:final error?) => ErrorState(
          message: error is ApiException ? error.userMessage : null,
          onRetry: () => ref.invalidate(ticketTypesProvider(event.id)),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _SelectionBody extends ConsumerWidget {
  const _SelectionBody({required this.event, required this.types});

  final EventSummary event;
  final List<TicketTypeSummary> types;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ticketCartProvider(event.id);
    final cart = ref.watch(provider);
    final text = Theme.of(context).textTheme;

    if (types.isEmpty) {
      return const EmptyState(
        title: 'Pas de billetterie en ligne',
        message: "Cet événement ne vend pas de billets dans l'application.",
        icon: Icons.confirmation_number_outlined,
      );
    }

    Future<void> submit() async {
      if (!await ensureSignedIn(
        context,
        ref,
        message: 'Connectez-vous pour réserver vos billets.',
        icon: Icons.confirmation_number_outlined,
      )) {
        return;
      }
      final order = await ref.read(provider.notifier).submit(types);
      if (!context.mounted) return;
      if (order != null) {
        context.pushReplacement(Routes.order(order.id));
        return;
      }
      // Refus autre que « trop de commandes » : la disponibilité a pu changer.
      if (ref.read(provider).error?.code != TicketingErrorCodes.tooManyPendingOrders) {
        ref.invalidate(ticketTypesProvider(event.id));
      }
    }

    final total = cart.total(types);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
            children: [
              Text(event.title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${formatEventWhen(event.startsAt, event.endsAt)} · ${event.venue.name}',
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              if (cart.error case final error?) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: const BoxDecoration(color: AppColors.errorSoft, borderRadius: AppRadius.mdAll),
                  child: Text(error.userMessage, style: text.bodyMedium?.copyWith(color: AppColors.error)),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              for (final type in types) _TicketTypeRow(eventId: event.id, type: type),
            ],
          ),
        ),
        DetailActionBar(
          leading: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cart.ticketCount == 0 ? 'Aucun billet' : '${cart.ticketCount} billet${cart.ticketCount > 1 ? 's' : ''}',
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                cart.ticketCount > 0 && total == 0 ? 'Gratuit' : formatFcfa(total),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: cart.canSubmit(types) ? submit : null,
              child: cart.isSubmitting
                  ? const SizedBox.square(dimension: AppSizes.iconMd, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Continuer'),
            ),
          ],
        ),
      ],
    );
  }
}

class _TicketTypeRow extends ConsumerWidget {
  const _TicketTypeRow({required this.eventId, required this.type});

  final String eventId;
  final TicketTypeSummary type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ticketCartProvider(eventId);
    final cart = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final quantity = cart.quantityOf(type.id);
    final max = type.maxSelectable;
    final onSale = max > 0;
    final text = Theme.of(context).textTheme;

    final status = switch (type.availability) {
      TicketAvailability.available => null,
      TicketAvailability.low when type.remaining != null => 'Plus que ${type.remaining}',
      _ => type.availability.label,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: quantity > 0 ? AppColors.primary : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.name,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: onSale ? AppColors.textPrimary : AppColors.textTertiary,
                      ),
                    ),
                    Text(
                      type.isFree ? 'Gratuit' : formatFcfa(type.price),
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (status != null)
                      Text(
                        status,
                        style: text.labelSmall?.copyWith(
                          color: type.availability == TicketAvailability.low
                              ? AppColors.warning
                              : AppColors.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              if (onSale) ...[
                IconButton.outlined(
                  tooltip: 'Retirer un billet',
                  onPressed: quantity > 0 && !cart.isSubmitting ? () => notifier.setQuantity(type, quantity - 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: AppSpacing.xl,
                  child: Text('$quantity', textAlign: TextAlign.center, style: text.titleMedium),
                ),
                IconButton.filled(
                  tooltip: 'Ajouter un billet',
                  onPressed: quantity < max && !cart.isSubmitting
                      ? () => notifier.setQuantity(type, quantity + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ],
          ),
          if (type.description case final description? when description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(description, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ],
          if (type.requiresAttendeeName && quantity > 0) ...[
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < quantity; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TextFormField(
                  key: ValueKey('${type.id}-$i'),
                  initialValue: (cart.names[type.id] ?? const [])[i],
                  enabled: !cart.isSubmitting,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: 'Nom du participant ${i + 1}'),
                  onChanged: (value) => notifier.setName(type.id, i, value),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
