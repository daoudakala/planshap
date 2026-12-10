import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/system_screens.dart';
import '../application/announcement_editor.dart';

/// Badge de statut d'une annonce (couleur de marque une fois publiée).
class AnnouncementStatusBadge extends StatelessWidget {
  const AnnouncementStatusBadge({super.key, required this.status});

  final AnnouncementStatus status;

  @override
  Widget build(BuildContext context) => status == AnnouncementStatus.published
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

/// Publier / retirer depuis la liste ou la fiche ; message en cas de refus du backend.
Future<void> runAnnouncementAction(
  BuildContext context,
  WidgetRef ref,
  AnnouncementBusiness announcement, {
  required bool publish,
}) async {
  if (!publish) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Retirer cette annonce ?'),
        content: const Text('Elle disparaîtra de l’application. Vous pourrez la republier ensuite.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Retirer')),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  final controller = ref.read(announcementEditorProvider.notifier);
  final result = publish ? await controller.publish(announcement.id) : await controller.withdraw(announcement.id);
  if (!context.mounted) return;
  final state = ref.read(announcementEditorProvider);
  final message = result != null
      ? (publish ? 'Annonce publiée.' : 'Annonce retirée.')
      : [state.message, if (state.missing.isNotEmpty) 'À compléter : ${state.missing.join(', ')}.'].nonNulls.join(' ');
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// /announcements : tableau des annonces de mes lieux, filtré par lieu et statut (dans l'URL).
class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key, required this.query});

  final MyAnnouncementsQuery query;

  void _go(BuildContext context, {String? spaceId, AnnouncementStatus? status, int page = 1}) =>
      context.go(Routes.announcementsWith(spaceId: spaceId, status: status?.wire, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep-alive de l'éditeur : les actions rapides gardent leur état pendant l'appel
    ref.watch(announcementEditorProvider);
    final async = ref.watch(myAnnouncementsProvider(query));
    final page = async.value;
    final filtered = query.spaceId != null || query.status != null;

    Widget body;
    if (page != null) {
      body = page.items.isEmpty
          ? EmptyState(
              icon: Icons.campaign_outlined,
              title: filtered ? 'Aucune annonce ne correspond' : 'Aucune annonce pour l’instant',
              message: filtered
                  ? 'Modifiez les filtres pour voir d’autres annonces.'
                  : 'Promotions, happy hours, soirées : faites connaître l’actualité de vos lieux.',
              actionLabel: filtered ? 'Retirer les filtres' : 'Créer une annonce',
              onAction: () => filtered ? _go(context) : context.go(Routes.announcementNew()),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    itemCount: page.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (_, index) => _AnnouncementRow(announcement: page.items[index]),
                  ),
                ),
                _Pagination(
                  offset: query.offset,
                  count: page.items.length,
                  total: page.total,
                  onPage: (number) => _go(context, spaceId: query.spaceId, status: query.status, page: number),
                  current: pageOf(query),
                ),
              ],
            );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(myAnnouncementsProvider(query)),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Annonces',
          subtitle: 'Publiées sans validation préalable, visibles jusqu’à leur date de fin.',
          actions: [
            FilledButton.icon(
              onPressed: () => context.go(Routes.announcementNew(spaceId: query.spaceId)),
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle annonce'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: FieldRow(
                children: [
                  AsyncDropdown<SpaceBusiness>(
                    label: 'Lieu',
                    value: query.spaceId,
                    items: ref.watch(mySpacesProvider).whenData((spaces) => spaces.items),
                    id: (space) => space.id,
                    text: (space) => space.name,
                    noneLabel: 'Tous mes lieux',
                    onChanged: (value) => _go(context, spaceId: value, status: query.status),
                  ),
                  DropdownButtonFormField<AnnouncementStatus?>(
                    key: ValueKey('status|${query.status}'),
                    initialValue: query.status,
                    decoration: const InputDecoration(labelText: 'Statut'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                      for (final status in AnnouncementStatus.values)
                        if (status != AnnouncementStatus.unknown)
                          DropdownMenuItem(value: status, child: Text(status.label)),
                    ],
                    onChanged: (value) => _go(context, spaceId: query.spaceId, status: value),
                  ),
                ],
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

/// Ligne du tableau : image, titre (type · lieu), période, statut, vues, action rapide.
class _AnnouncementRow extends ConsumerWidget {
  const _AnnouncementRow({required this.announcement});

  final AnnouncementBusiness announcement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final summary = announcement.summary;
    final status = announcement.status;
    final busy = ref.watch(announcementEditorProvider.select((s) => s.busy));
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return InkWell(
      onTap: () => context.go(Routes.announcement(announcement.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Row(
              children: [
                SizedBox(
                  width: 96,
                  child: ImagePreview(url: summary.imageUrl, aspectRatio: 3 / 2),
                ),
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
                      Text('${summary.type.label} · ${summary.space.name}', style: muted),
                      if (!wide) Text(formatPeriod(summary.startsAt, summary.endsAt), style: muted),
                      if (summary.isPast) Text('Terminée', style: muted),
                    ],
                  ),
                ),
                if (wide) ...[
                  SizedBox(
                    width: 260,
                    child: Text(formatPeriod(summary.startsAt, summary.endsAt), style: text.bodySmall),
                  ),
                  SizedBox(
                    width: 70,
                    child: Row(
                      children: [
                        const Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${announcement.viewCount}', style: muted),
                      ],
                    ),
                  ),
                ],
                SizedBox(
                  width: 190,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnnouncementStatusBadge(status: status),
                  ),
                ),
                SizedBox(
                  width: 110,
                  child: status.canPublish
                      ? TextButton(
                          onPressed: busy
                              ? null
                              : () => runAnnouncementAction(context, ref, announcement, publish: true),
                          child: const Text('Publier'),
                        )
                      : status.canWithdraw
                      ? TextButton(
                          onPressed: busy
                              ? null
                              : () => runAnnouncementAction(context, ref, announcement, publish: false),
                          child: const Text('Retirer'),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.offset,
    required this.count,
    required this.total,
    required this.current,
    required this.onPage,
  });

  final int offset;
  final int count;
  final int total;
  final int current;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final hasNext = offset + count < total;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, color: AppColors.divider),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Text('${offset + 1}–${offset + count} sur $total', style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              IconButton(
                tooltip: 'Page précédente',
                onPressed: current > 1 ? () => onPage(current - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Page $current'),
              IconButton(
                tooltip: 'Page suivante',
                onPressed: hasNext ? () => onPage(current + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
