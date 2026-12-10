import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';
import '../application/scan_controller.dart';

/// « Contrôler les billets » (/scan) : événements que le compte peut contrôler.
class ScanEventsScreen extends ConsumerWidget {
  const ScanEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(scannableEventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Contrôler les billets')),
      body: switch (events) {
        AsyncValue(:final value?) when value.isEmpty => const EmptyState(
          title: 'Aucun événement à contrôler',
          message: "Les événements dont vous êtes membre de l'équipe organisatrice apparaîtront ici.",
          icon: Icons.qr_code_scanner,
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: () => ref.refresh(scannableEventsProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
            children: [
              Text(
                "Ouvrez l'événement avant d'arriver sur place : la liste des billets est enregistrée "
                'sur le téléphone et le contrôle fonctionne ensuite sans réseau.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final event in value) _EventTile(event: event),
            ],
          ),
        ),
        AsyncValue(:final error?) => ErrorState(
          message: error is ApiException ? error.userMessage : null,
          onRetry: () => ref.invalidate(scannableEventsProvider),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final ScannableEvent event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final role = event.myRole;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: event.scanOpen ? AppColors.success : AppColors.border),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () => context.push(Routes.scanEvent(event.id), extra: event.title),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(event.title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    if (event.scanOpen) const StatusBadge(label: 'Contrôle ouvert', tone: BadgeTone.brand, dense: true),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${formatEventWhen(event.startsAt, event.endsAt)} · ${event.venueName}',
                  style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                Text(
                  role == null ? event.organizerName : '${event.organizerName} · ${role.label}',
                  style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(Icons.how_to_reg_outlined, size: AppSizes.iconSm, color: AppColors.textSecondary),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${event.entered} entrés / ${event.ticketsSold} billets', style: text.labelMedium),
                    const Spacer(),
                    if (!event.scanOpen)
                      Text(
                        'Ouvre le ${formatDayMonth(event.scanOpensAt)} à ${formatHour(event.scanOpensAt)}',
                        style: text.labelSmall?.copyWith(color: AppColors.textTertiary),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
