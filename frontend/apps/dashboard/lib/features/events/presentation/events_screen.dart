import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';

/// Badge de statut d'un événement (couleur de marque une fois publié).
class EventStatusBadge extends StatelessWidget {
  const EventStatusBadge({super.key, required this.status});

  final EventStatus status;

  @override
  Widget build(BuildContext context) => status == EventStatus.published
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

/// /o/:orgId/events : tableau des événements de l'organisateur, filtré par statut (dans l'URL).
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key, required this.query});

  final MyEventsQuery query;

  void _go(BuildContext context, {EventStatus? status, int page = 1}) =>
      context.go(Routes.organizerEventsWith(query.organizerId, status: status?.wire, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.status != null;
    final body = PagedList<EventBusiness>(
      async: ref.watch(myEventsProvider(query)),
      offset: query.offset,
      pageSize: myEventsPageSize,
      rowBuilder: (_, event) => _EventRow(organizerId: query.organizerId, event: event),
      empty: EmptyState(
        icon: Icons.event_outlined,
        title: filtered ? 'Aucun événement ne correspond' : 'Aucun événement pour l’instant',
        message: filtered
            ? 'Choisissez un autre statut pour voir d’autres événements.'
            : 'Créez un brouillon, complétez-le, puis soumettez-le à l’équipe PLAN SHAP.',
        actionLabel: filtered ? 'Tous les statuts' : 'Créer un événement',
        onAction: () => filtered ? _go(context) : context.go(Routes.organizerEventNew(query.organizerId)),
      ),
      onPage: (number) => _go(context, status: query.status, page: number),
      onRetry: () => ref.invalidate(myEventsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Événements',
          subtitle: 'Validés par l’équipe PLAN SHAP avant publication.',
          actions: [
            FilledButton.icon(
              onPressed: () => context.go(Routes.organizerEventNew(query.organizerId)),
              icon: const Icon(Icons.add),
              label: const Text('Nouvel événement'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DropdownButtonFormField<EventStatus?>(
                key: ValueKey('status|${query.status}'),
                initialValue: query.status,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                  for (final status in EventStatus.values)
                    if (status != EventStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) => _go(context, status: value),
              ),
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

/// Ligne du tableau : affiche, titre (lieu), période, vues, statut.
class _EventRow extends StatelessWidget {
  const _EventRow({required this.organizerId, required this.event});

  final String organizerId;
  final EventBusiness event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final summary = event.summary;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final period = formatPeriod(summary.startsAt, summary.endsAt);

    return InkWell(
      onTap: () => context.go(Routes.organizerEvent(organizerId, event.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Row(
              children: [
                SizedBox(width: 72, child: ImagePreview(url: summary.coverUrl, aspectRatio: 3 / 4, icon: Icons.event)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text('${summary.venue.name} · ${summary.locationLabel}', style: muted),
                      if (!wide) Text(period, style: muted),
                      if (event.rejectionReason case final reason? when event.status == EventStatus.rejected)
                        Text('Motif : $reason', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                    ],
                  ),
                ),
                if (wide) ...[
                  SizedBox(width: 260, child: Text(period, style: text.bodySmall)),
                  SizedBox(
                    width: 70,
                    child: Row(
                      children: [
                        const Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${event.viewCount}', style: muted),
                      ],
                    ),
                  ),
                ],
                SizedBox(
                  width: 200,
                  child: Align(alignment: Alignment.centerLeft, child: EventStatusBadge(status: event.status)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}