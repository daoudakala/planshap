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
import '../../../shared/video_upload_field.dart';
import '../../events/presentation/events_screen.dart' show EventStatusBadge;
import '../application/admin_moderation.dart';
import '../application/admin_supervision.dart';
import 'admin_refunds_screen.dart' show showEventRefundDialog;
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// File des événements
// ---------------------------------------------------------------------------

/// /admin/events : file de validation (par défaut) ou tous les événements, filtrés dans l'URL.
class AdminEventsScreen extends ConsumerWidget {
  const AdminEventsScreen({super.key, required this.query});

  final AdminEventsQuery query;

  void _go(BuildContext context, AdminEventsQuery next, {int page = 1}) =>
      context.go(adminEventsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = query.status == EventStatus.pendingReview && query.q == null && query.organizerId == null;
    final organizerId = query.organizerId;
    final body = PagedList<EventBusiness>(
      async: ref.watch(adminEventsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, event) => _AdminEventRow(event: event),
      empty: EmptyState(
        icon: pending ? Icons.task_alt : Icons.event_outlined,
        title: pending ? 'Aucun événement à valider' : 'Aucun événement ne correspond',
        message: pending
            ? 'Les événements soumis par les organisateurs apparaîtront ici.'
            : 'Changez de statut ou de recherche.',
        actionLabel: pending ? 'Voir tous les événements' : 'Revenir à la file à valider',
        onAction: () => _go(
          context,
          pending
              ? (status: null, q: null, organizerId: null, offset: 0)
              : (status: EventStatus.pendingReview, q: null, organizerId: null, offset: 0),
        ),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminEventsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Événements',
          subtitle: 'Vérifiez chaque événement avant sa publication ; suspendez ou annulez si nécessaire.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<EventStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: [
                    const DropdownMenuItem(value: EventStatus.pendingReview, child: Text('À valider')),
                    const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                    for (final status in EventStatus.values)
                      if (status != EventStatus.pendingReview && status != EventStatus.unknown)
                        DropdownMenuItem(value: status, child: Text(status.label)),
                  ],
                  onChanged: (value) => _go(context, (status: value, q: query.q, organizerId: organizerId, offset: 0)),
                ),
              ),
              SizedBox(
                width: 320,
                child: AdminSearchField(
                  initial: query.q,
                  hint: 'Titre de l’événement',
                  onSearch: (value) => _go(context, (status: query.status, q: value, organizerId: organizerId, offset: 0)),
                ),
              ),
              if (organizerId != null)
                InputChip(
                  avatar: const Icon(Icons.verified_outlined, size: 18),
                  label: Text(
                    'Organisateur : ${ref.watch(adminOrganizerProvider(organizerId)).value?.name ?? '…'}',
                  ),
                  onPressed: () => context.go(Routes.adminOrganizer(organizerId)),
                  onDeleted: () => _go(context, (status: query.status, q: query.q, organizerId: null, offset: 0)),
                  deleteButtonTooltipMessage: 'Tous les organisateurs',
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

class _AdminEventRow extends StatelessWidget {
  const _AdminEventRow({required this.event});

  final EventBusiness event;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final summary = event.summary;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final submitted = event.submittedAt;

    return InkWell(
      onTap: () => context.go(Routes.adminEvent(event.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            SizedBox(width: 64, child: ImagePreview(url: summary.coverUrl, aspectRatio: 3 / 4, icon: Icons.event)),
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
                  Text('Par ${summary.organizer.name}', style: muted),
                  Text('${formatPeriod(summary.startsAt, summary.endsAt)} · ${summary.venue.name}', style: muted),
                  if (submitted != null) Text('Soumis le ${formatDateTime(submitted)}', style: muted),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            EventStatusBadge(status: event.status),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fiche de contrôle
// ---------------------------------------------------------------------------

/// /admin/events/:eventId : aperçu en lecture seule et décisions de l'équipe.
class AdminEventScreen extends ConsumerStatefulWidget {
  const AdminEventScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<AdminEventScreen> createState() => _AdminEventScreenState();
}

class _AdminEventScreenState extends ConsumerState<AdminEventScreen> {
  @override
  void initState() {
    super.initState();
    // Pas de « champs manquants » d'une fiche précédente
    Future.microtask(() {
      if (mounted) ref.read(adminModerationProvider.notifier).clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminEventProvider(widget.eventId));
    final event = async.value;

    Widget header(String title, {String? subtitle}) => PageHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.go(Routes.adminOrdersWith(event: widget.eventId)),
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('Commandes'),
        ),
        TextButton.icon(
          onPressed: () => context.go(auditOfTarget(widget.eventId)),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
        TextButton.icon(
          onPressed: () => context.go(Routes.adminEvents),
          icon: const Icon(Icons.arrow_back),
          label: const Text('File des événements'),
        ),
      ],
    );

    if (event == null) {
      final error = async.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header('Événement'),
          Expanded(
            child: async.hasError
                ? (error is ApiException && error.statusCode == 404
                      ? const EmptyState(
                          icon: Icons.event_busy,
                          title: 'Événement introuvable',
                          message: 'Il a peut-être été supprimé, ou le lien est incorrect.',
                        )
                      : ErrorState(
                          message: error is ApiException ? error.userMessage : null,
                          onRetry: () => ref.invalidate(adminEventProvider(widget.eventId)),
                        ))
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    final summary = event.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(summary.title, subtitle: '${event.status.label} · ${formatPeriod(summary.startsAt, summary.endsAt)}'),
        Expanded(
          child: AdminReviewLayout(
            preview: _preview(event),
            actions: [_actions(event)],
          ),
        ),
      ],
    );
  }

  List<Widget> _preview(EventBusiness event) {
    final summary = event.summary;
    final detail = event.detail;
    final text = Theme.of(context).textTheme;
    final venue = summary.venue;
    final place = [venue.communeName, venue.cityName].whereType<String>().join(', ');

    return [
      AdminCard(
        title: 'Événement',
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              SizedBox(width: 180, child: ImagePreview(url: summary.coverUrl, aspectRatio: 3 / 4, icon: Icons.event)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminInfoLine(label: 'Dates', value: formatPeriod(summary.startsAt, summary.endsAt)),
                    AdminInfoLine(
                      label: 'Catégories',
                      value: summary.categories.map((c) => c.name).join(', '),
                    ),
                    AdminInfoLine(label: 'Jauge', value: event.capacity == null ? null : '${event.capacity} places'),
                    AdminInfoLine(label: 'Âge minimum', value: detail.minAge == null ? null : '${detail.minAge} ans'),
                    AdminInfoLine(
                      label: 'Prix',
                      value: summary.isFree
                          ? 'Gratuit'
                          : (summary.priceFrom == null ? null : 'À partir de ${fcfa(summary.priceFrom!)}'),
                    ),
                    AdminInfoLine(label: 'Vues', value: '${event.viewCount}'),
                  ],
                ),
              ),
            ],
          ),
          Text('Description', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          SelectableText(detail.description ?? '—', style: text.bodyMedium),
        ],
      ),
      AdminCard(
        title: 'Lieu',
        children: [
          AdminInfoLine(label: 'Nom', value: venue.spaceId == null ? venue.name : '${venue.name} (lieu PLAN SHAP)'),
          AdminInfoLine(label: 'Adresse', value: detail.address),
          AdminInfoLine(label: 'Quartier', value: detail.neighborhoodName),
          AdminInfoLine(label: 'Commune, ville', value: place),
        ],
      ),
      AdminCard(
        title: 'Organisateur',
        children: [
          AdminInfoLine(label: 'Nom', value: summary.organizer.name),
          AdminInfoLine(label: 'Identité', value: summary.organizer.isVerified ? 'Vérifiée' : 'Non vérifiée'),
          AdminInfoLine(label: 'Téléphone', value: detail.contactPhone),
          AdminInfoLine(label: 'WhatsApp', value: detail.contactWhatsapp),
        ],
      ),
      AdminCard(
        title: 'Historique',
        children: [
          AdminInfoLine(label: 'Créé le', value: formatDateTime(event.createdAt)),
          AdminInfoLine(label: 'Soumis le', value: _date(event.submittedAt)),
          AdminInfoLine(label: 'Publié le', value: _date(event.publishedAt)),
          AdminInfoLine(label: 'Modifié le', value: formatDateTime(event.updatedAt)),
          if (detail.video case final video?) VideoLink(video: video),
          AdminInfoLine(label: 'Lien public', value: detail.shareUrl),
        ],
      ),
    ];
  }

  String? _date(DateTime? value) => value == null ? null : formatDateTime(value);

  Widget _actions(EventBusiness event) {
    final status = event.status;
    final busy = ref.watch(adminModerationProvider).busy;
    final featured = event.featuredUntil;
    final isFeatured = featured != null && featured.isAfter(DateTime.now());

    Future<void> act(Future<Object?> Function(AdminModerationRepository r) action, String success) =>
        runAdminAction(context, ref, action: action, success: success, eventId: event.id);

    Future<void> reject() async {
      final reason = await askAdminReason(
        context,
        title: 'Refuser l’événement ?',
        message: 'L’organisateur verra ce motif, corrigera sa fiche puis la soumettra de nouveau.',
        fieldLabel: 'Motif du refus',
        confirmLabel: 'Refuser',
      );
      if (reason != null && mounted) await act((r) => r.rejectEvent(event.id, reason), 'Événement refusé.');
    }

    Future<void> suspend() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Suspendre l’événement ?',
        message: 'Il disparaît de l’application et ses ventes s’arrêtent. Vous pourrez le republier.',
        confirmLabel: 'Suspendre',
        destructive: true,
      );
      if (ok && mounted) await act((r) => r.suspendEvent(event.id), 'Événement suspendu.');
    }

    Future<void> cancel() async {
      final reason = await askAdminReason(
        context,
        title: 'Annuler l’événement ?',
        message:
            'L’annulation est définitive : l’événement est figé et les participants sont prévenus. '
            'Les billets payés seront à rembourser depuis la finance.',
        fieldLabel: 'Motif (visible par les participants)',
        confirmLabel: 'Annuler l’événement',
        destructive: true,
      );
      if (reason != null && mounted) await act((r) => r.cancelEvent(event.id, reason), 'Événement annulé.');
    }

    Future<void> close() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Clôturer l’événement ?',
        message: 'Il ne sera plus modifiable.',
        confirmLabel: 'Clôturer',
      );
      if (ok && mounted) await act((r) => r.closeEvent(event.id), 'Événement clôturé.');
    }

    Future<void> feature() async {
      final until = await askFeaturedUntil(context, current: featured);
      if (until != null && mounted) {
        await act((r) => r.setEventFeatured(event.id, until), 'À la une jusqu’au ${formatDate(until)}.');
      }
    }

    final buttons = <Widget>[
      if (status == EventStatus.pendingReview) ...[
        FilledButton.icon(
          onPressed: busy ? null : () => act((r) => r.publishEvent(event.id), 'Événement publié.'),
          icon: const Icon(Icons.check),
          label: const Text('Publier'),
        ),
        OutlinedButton.icon(onPressed: busy ? null : reject, icon: const Icon(Icons.close), label: const Text('Refuser')),
      ],
      if (status == EventStatus.suspended)
        FilledButton.icon(
          onPressed: busy ? null : () => act((r) => r.publishEvent(event.id), 'Événement republié.'),
          icon: const Icon(Icons.replay),
          label: const Text('Republier'),
        ),
      if (status == EventStatus.published) ...[
        OutlinedButton.icon(
          onPressed: busy ? null : feature,
          icon: const Icon(Icons.star_outline),
          label: Text(isFeatured ? 'Prolonger la une' : 'Mettre à la une'),
        ),
        if (isFeatured)
          TextButton(
            onPressed: busy ? null : () => act((r) => r.setEventFeatured(event.id, null), 'Retiré de la une.'),
            child: const Text('Retirer de la une'),
          ),
        OutlinedButton.icon(
          onPressed: busy ? null : suspend,
          icon: const Icon(Icons.pause_circle_outline),
          label: const Text('Suspendre'),
        ),
      ],
      if ((status == EventStatus.published || status == EventStatus.suspended) && event.summary.isPast)
        OutlinedButton.icon(onPressed: busy ? null : close, icon: const Icon(Icons.lock_outline), label: const Text('Clôturer')),
      if (status == EventStatus.cancelled)
        FilledButton.icon(
          onPressed: busy ? null : () => showEventRefundDialog(context, event),
          icon: const Icon(Icons.undo),
          label: const Text('Rembourser tous les acheteurs'),
        ),
      if (status.isEditable)
        TextButton.icon(
          onPressed: busy ? null : cancel,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Annuler l’événement'),
        ),
    ];

    return AdminActionsCard(
      statusLabel: status == EventStatus.pendingReview ? 'En attente de votre validation' : status.label,
      explanation: switch (status) {
        EventStatus.pendingReview => 'Vérifiez l’affiche, la description, le lieu et les dates, puis décidez.',
        EventStatus.published => 'Visible dans l’application.',
        EventStatus.suspended => 'Masqué et ventes arrêtées. Republiez-le une fois le problème réglé.',
        EventStatus.rejected => 'En attente des corrections de l’organisateur.',
        EventStatus.draft => 'Brouillon de l’organisateur, pas encore soumis.',
        EventStatus.cancelled => 'Annulé : remboursez les acheteurs des billets payés (commission rendue).',
        _ => '',
      },
      lines: [
        if (event.rejectionReason case final reason? when status == EventStatus.rejected) 'Motif du refus : $reason',
        if (event.cancellationReason case final reason?) 'Motif de l’annulation : $reason',
        if (isFeatured) 'À la une jusqu’au ${formatDate(featured)}',
      ],
      buttons: buttons,
    );
  }
}