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
import '../../announcements/presentation/announcements_screen.dart' show AnnouncementStatusBadge;
import '../application/admin_moderation.dart';
import 'admin_widgets.dart';

/// /admin/moderation/announcements : annonces publiées (par défaut) ou autre statut ; recherche, lieu.
class AdminAnnouncementsScreen extends ConsumerWidget {
  const AdminAnnouncementsScreen({super.key, required this.query});

  final AdminAnnouncementsQuery query;

  void _go(BuildContext context, AdminAnnouncementsQuery next, {int page = 1}) =>
      context.go(adminAnnouncementsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaceId = query.spaceId;
    final body = PagedList<AnnouncementBusiness>(
      async: ref.watch(adminAnnouncementsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, announcement) => _AnnouncementRow(announcement: announcement),
      empty: EmptyState(
        icon: Icons.campaign_outlined,
        title: 'Aucune annonce',
        message: 'Changez de statut, de recherche ou retirez le filtre du lieu.',
        actionLabel: 'Voir toutes les annonces',
        onAction: () => _go(context, (status: null, q: null, spaceId: null, offset: 0)),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminAnnouncementsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Annonces',
          subtitle: 'Les annonces sont publiées sans validation : retirez celles qui posent problème.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<AnnouncementStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: AnnouncementStatus.published, child: Text('Publiées')),
                    const DropdownMenuItem(value: null, child: Text('Toutes')),
                    for (final status in AnnouncementStatus.values)
                      if (status != AnnouncementStatus.published && status != AnnouncementStatus.unknown)
                        DropdownMenuItem(value: status, child: Text(status.label, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (value) => _go(context, (status: value, q: query.q, spaceId: spaceId, offset: 0)),
                ),
              ),
              SizedBox(
                width: 300,
                child: AdminSearchField(
                  initial: query.q,
                  hint: 'Titre de l’annonce',
                  onSearch: (value) => _go(context, (status: query.status, q: value, spaceId: spaceId, offset: 0)),
                ),
              ),
              if (spaceId != null)
                InputChip(
                  avatar: const Icon(Icons.storefront_outlined, size: 18),
                  label: Text('Lieu : ${ref.watch(adminSpaceProvider(spaceId)).value?.name ?? '…'}'),
                  onPressed: () => context.go(Routes.adminSpace(spaceId)),
                  onDeleted: () => _go(context, (status: query.status, q: query.q, spaceId: null, offset: 0)),
                  deleteButtonTooltipMessage: 'Tous les lieux',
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

class _AnnouncementRow extends StatelessWidget {
  const _AnnouncementRow({required this.announcement});

  final AnnouncementBusiness announcement;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final summary = announcement.summary;

    return InkWell(
      onTap: () => showDialog<void>(context: context, builder: (_) => _AnnouncementDialog(announcement: announcement)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            SizedBox(width: 88, child: ImagePreview(url: summary.imageUrl, aspectRatio: 4 / 3, icon: Icons.campaign)),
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
                  Text('${summary.type.label} · ${summary.space.name}, ${summary.space.cityName}', style: muted),
                  Text(formatPeriod(summary.startsAt, summary.endsAt), style: muted),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            AnnouncementStatusBadge(status: announcement.status),
          ],
        ),
      ),
    );
  }
}

/// Aperçu en lecture seule et décisions (retirer, rétablir, mise à la une).
class _AnnouncementDialog extends ConsumerWidget {
  const _AnnouncementDialog({required this.announcement});

  final AnnouncementBusiness announcement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(adminModerationProvider).busy;
    final summary = announcement.summary;
    final detail = announcement.detail;
    final status = announcement.status;
    final featured = announcement.featuredUntil;
    final isFeatured = featured != null && featured.isAfter(DateTime.now());

    Future<void> act(Future<Object?> Function() action, String success) async {
      final done = await runAdminAction(context, ref, action: (_) => action(), success: success, content: true);
      if (done && context.mounted) Navigator.of(context).pop();
    }

    final repository = ref.read(adminContentRepositoryProvider);

    Future<void> remove() async {
      final reason = await askAdminReason(
        context,
        title: 'Retirer cette annonce ?',
        message: 'Elle disparaît de l’application et l’établissement ne pourra plus la modifier. '
            'Vous pourrez la rétablir.',
        fieldLabel: 'Motif (visible par l’établissement)',
        confirmLabel: 'Retirer',
        destructive: true,
      );
      if (reason != null && context.mounted) {
        await act(() => repository.removeAnnouncement(announcement.id, reason), 'Annonce retirée.');
      }
    }

    Future<void> feature() async {
      final until = await askFeaturedUntil(context, current: featured);
      if (until != null && context.mounted) {
        await act(
          () => repository.setAnnouncementFeatured(announcement.id, until),
          'À la une jusqu’au ${formatDate(until)}.',
        );
      }
    }

    return AlertDialog(
      title: Text(summary.title),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  SizedBox(
                    width: 200,
                    child: ImagePreview(url: summary.imageUrl, aspectRatio: 4 / 3, icon: Icons.campaign),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(alignment: Alignment.centerLeft, child: AnnouncementStatusBadge(status: status)),
                        AdminInfoLine(label: 'Type', value: summary.type.label),
                        AdminInfoLine(label: 'Période', value: formatPeriod(summary.startsAt, summary.endsAt)),
                        AdminInfoLine(
                          label: 'Prix',
                          value: summary.isFree
                              ? 'Gratuit'
                              : (summary.priceFrom == null ? null : 'À partir de ${fcfa(summary.priceFrom!)}'),
                        ),
                        AdminInfoLine(label: 'Lieu', value: '${summary.space.name}, ${summary.space.cityName}'),
                        AdminInfoLine(label: 'Vues', value: '${announcement.viewCount}'),
                      ],
                    ),
                  ),
                ],
              ),
              Text('Description', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              SelectableText(detail.description ?? '—', style: text.bodyMedium),
              AdminInfoLine(label: 'Adresse', value: detail.address),
              AdminInfoLine(label: 'Téléphone', value: detail.phone),
              AdminInfoLine(label: 'WhatsApp', value: detail.whatsapp),
              if (detail.video case final video?) VideoLink(video: video),
              AdminInfoLine(label: 'Lien public', value: detail.shareUrl),
              if (announcement.removedReason case final reason? when status == AnnouncementStatus.removed)
                Text('Motif du retrait : $reason', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              if (isFeatured) Text('À la une jusqu’au ${formatDate(featured)}', style: text.bodyMedium),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go(Routes.adminSpace(summary.space.id));
                },
                child: const Text('Voir la fiche du lieu'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer')),
        if (status == AnnouncementStatus.published) ...[
          if (isFeatured)
            TextButton(
              onPressed: busy ? null : () => act(() => repository.setAnnouncementFeatured(announcement.id, null), 'Retirée de la une.'),
              child: const Text('Retirer de la une'),
            ),
          OutlinedButton(
            onPressed: busy ? null : feature,
            child: Text(isFeatured ? 'Prolonger la une' : 'Mettre à la une'),
          ),
        ],
        if (status == AnnouncementStatus.removed)
          FilledButton(
            onPressed: busy ? null : () => act(() => repository.restoreAnnouncement(announcement.id), 'Annonce rétablie.'),
            child: const Text('Rétablir'),
          )
        else if (status != AnnouncementStatus.unknown)
          FilledButton(
            onPressed: busy ? null : remove,
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Retirer'),
          ),
      ],
    );
  }
}