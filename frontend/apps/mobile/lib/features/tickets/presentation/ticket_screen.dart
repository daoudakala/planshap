import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';
import '../application/my_tickets.dart';
import 'tickets_screen.dart';

/// Fiche billet (/tickets/:id) : QR à présenter à l'entrée.
class TicketScreen extends ConsumerWidget {
  const TicketScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ticketDetailProvider(ticketId);
    final value = ref.watch(provider);
    final view = value.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon billet')),
      body: view != null
          ? RefreshIndicator(
              onRefresh: () => ref.refresh(provider.future),
              child: _TicketBody(view: view),
            )
          : value.hasError
          ? ErrorState(
              message: value.error is ApiException ? (value.error! as ApiException).userMessage : null,
              onRetry: () => ref.invalidate(provider),
            )
          : const LoadingState(),
    );
  }
}

class _TicketBody extends StatelessWidget {
  const _TicketBody({required this.view});

  final TicketView view;

  @override
  Widget build(BuildContext context) {
    final ticket = view.ticket;
    final event = ticket.event;
    final text = Theme.of(context).textTheme;
    final offlineSince = view.offlineSince;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
      children: [
        if (offlineSince != null) ...[OfflineBanner(savedAt: offlineSince), const SizedBox(height: AppSpacing.md)],
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.xlAll,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              Text(
                event.title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${formatEventWhen(event.startsAt, event.endsAt)}\n${event.venueName}',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (ticket.canShowQr)
                QrImageView(
                  data: ticket.qrToken!,
                  size: 240,
                  backgroundColor: AppColors.surface,
                  semanticsLabel: 'QR code du billet ${ticket.code}',
                )
              else
                _NoQr(ticket: ticket),
              const SizedBox(height: AppSpacing.md),
              SelectableText(
                ticket.code,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.5),
              ),
              const SizedBox(height: AppSpacing.xs),
              StatusBadge(
                label: ticket.status.label,
                tone: ticket.status == TicketStatus.valid ? BadgeTone.brand : BadgeTone.neutral,
              ),
              if (ticket.canShowQr) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  "Présentez ce QR code à l'entrée. Augmentez la luminosité de l'écran si besoin.",
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _InfoLine(label: 'Billet', value: ticket.ticketTypeName),
        if (ticket.attendeeName case final name?) _InfoLine(label: 'Participant', value: name),
        _InfoLine(label: 'Prix', value: ticket.price == 0 ? 'Gratuit' : formatFcfa(ticket.price)),
        _InfoLine(label: 'Lieu', value: [?event.address, event.locationLabel].join('\n')),
        _InfoLine(label: 'Commande', value: ticket.orderReference),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.event(event.slug)),
          icon: const Icon(Icons.event_outlined),
          label: const Text("Voir l'événement"),
        ),
      ],
    );
  }
}

class _NoQr extends StatelessWidget {
  const _NoQr({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final usedAt = ticket.usedAt;
    final message = switch (ticket.status) {
      TicketStatus.used =>
        usedAt == null
            ? 'Ce billet a déjà été utilisé.'
            : 'Billet utilisé le ${formatDayMonth(usedAt)} à ${formatHour(usedAt)}.',
      TicketStatus.cancelled => 'Ce billet a été annulé.',
      TicketStatus.refunded => 'Ce billet a été remboursé.',
      TicketStatus.expired => "L'événement est passé sans que ce billet soit utilisé.",
      _ => "Le QR code n'est pas disponible pour le moment.",
    };
    return Container(
      width: 240,
      height: 240,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(color: AppColors.surfaceMuted, borderRadius: AppRadius.lgAll),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.qr_code_2_rounded, size: AppSizes.avatarLg, color: AppColors.textTertiary),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSizes.avatarLg + AppSpacing.xl,
            child: Text(label, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value, style: text.bodyMedium)),
        ],
      ),
    );
  }
}
