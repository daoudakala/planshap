import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../application/admin_moderation.dart';
import 'admin_widgets.dart';

/// /admin/moderation/reviews : avis masqués (par défaut), publiés ou tous ; filtre par lieu.
class AdminReviewsScreen extends ConsumerWidget {
  const AdminReviewsScreen({super.key, required this.query});

  final AdminReviewsQuery query;

  void _go(BuildContext context, AdminReviewsQuery next, {int page = 1}) =>
      context.go(adminReviewsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaceId = query.spaceId;
    final body = PagedList<ReviewAdmin>(
      async: ref.watch(adminReviewsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, review) => _ReviewRow(item: review),
      empty: EmptyState(
        icon: Icons.star_outline,
        title: query.status == ReviewModerationStatus.hidden ? 'Aucun avis masqué' : 'Aucun avis',
        message: 'Changez de statut ou retirez le filtre du lieu.',
        actionLabel: 'Voir tous les avis',
        onAction: () => _go(context, (status: null, spaceId: null, offset: 0)),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminReviewsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Avis',
          subtitle: 'Un avis masqué n’apparaît plus sur la fiche du lieu et ne compte plus dans sa note.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<ReviewModerationStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: ReviewModerationStatus.hidden, child: Text('Masqués')),
                    DropdownMenuItem(value: ReviewModerationStatus.published, child: Text('Publiés')),
                    DropdownMenuItem(value: null, child: Text('Tous')),
                  ],
                  onChanged: (value) => _go(context, (status: value, spaceId: spaceId, offset: 0)),
                ),
              ),
              if (spaceId != null)
                InputChip(
                  avatar: const Icon(Icons.storefront_outlined, size: 18),
                  label: Text('Lieu : ${ref.watch(adminSpaceProvider(spaceId)).value?.name ?? '…'}'),
                  onPressed: () => context.go(Routes.adminSpace(spaceId)),
                  onDeleted: () => _go(context, (status: query.status, spaceId: null, offset: 0)),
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

class _ReviewRow extends ConsumerWidget {
  const _ReviewRow({required this.item});

  final ReviewAdmin item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(adminModerationProvider).busy;
    final review = item.review;
    final hidden = item.status == ReviewModerationStatus.hidden;

    Future<void> hide() async {
      final reason = await askAdminReason(
        context,
        title: 'Masquer cet avis ?',
        message: 'Il disparaît de la fiche du lieu et la note est recalculée. Vous pourrez le rétablir.',
        fieldLabel: 'Motif',
        confirmLabel: 'Masquer',
        destructive: true,
      );
      if (reason != null && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminContentRepositoryProvider).hideReview(item.id, reason),
          success: 'Avis masqué.',
          content: true,
        );
      }
    }

    Future<void> restore() => runAdminAction(
      context,
      ref,
      action: (_) => ref.read(adminContentRepositoryProvider).restoreReview(item.id),
      success: 'Avis rétabli.',
      content: true,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  '${ratingStars(review.rating)}  ${review.author.displayName} · ${formatDate(review.createdAt)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                SelectableText(review.comment ?? '(sans commentaire)', style: text.bodyMedium),
                InkWell(
                  onTap: () => context.go(Routes.adminSpace(item.spaceId)),
                  child: Text(item.spaceName, style: text.bodySmall?.copyWith(color: AppColors.primary)),
                ),
                if (hidden)
                  Text(
                    [
                      'Masqué',
                      if (item.hiddenAt case final at?) 'le ${formatDateTime(at)}',
                      if (item.hiddenReason case final reason?) '· $reason',
                    ].join(' '),
                    style: muted,
                  ),
                if (item.openReportCount > 0) Text('${item.openReportCount} signalement(s) ouvert(s)', style: muted),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          if (hidden)
            FilledButton(onPressed: busy ? null : restore, child: const Text('Rétablir'))
          else if (item.status == ReviewModerationStatus.published)
            TextButton(
              onPressed: busy ? null : hide,
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Masquer'),
            ),
        ],
      ),
    );
  }
}