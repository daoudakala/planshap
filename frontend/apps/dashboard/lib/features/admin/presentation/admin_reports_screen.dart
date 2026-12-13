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

/// /admin/moderation/reports : signalements d'avis ouverts (les plus anciens d'abord) ou historique.
class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key, required this.query});

  final AdminReportsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = PagedList<ReviewReportAdmin>(
      async: ref.watch(adminReportsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, report) => _ReportRow(report: report),
      empty: EmptyState(
        icon: Icons.task_alt,
        title: query.all ? 'Aucun signalement' : 'Aucun signalement à traiter',
        message: 'Les avis signalés par les utilisateurs apparaissent ici.',
        actionLabel: query.all ? 'Signalements ouverts' : 'Voir l’historique',
        onAction: () => context.go(adminReportsLocation((all: !query.all, offset: 0))),
      ),
      onPage: (number) => context.go(adminReportsLocation(query, page: number)),
      onRetry: () => ref.invalidate(adminReportsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Signalements',
          subtitle: 'Un avis est masqué automatiquement au 3e signalement ouvert : confirmez ou rejetez.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('À traiter')),
                ButtonSegment(value: true, label: Text('Historique')),
              ],
              selected: {query.all},
              onSelectionChanged: (value) => context.go(adminReportsLocation((all: value.first, offset: 0))),
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

class _ReportRow extends ConsumerWidget {
  const _ReportRow({required this.report});

  final ReviewReportAdmin report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(adminModerationProvider).busy;
    final item = report.review;
    final review = item.review;
    final open = report.status == ReportStatus.open;

    Future<void> hide() async {
      final note = await askAdminReason(
        context,
        title: 'Masquer cet avis ?',
        message: 'L’avis disparaît de la fiche du lieu, la note est recalculée et tous ses signalements sont clos.',
        fieldLabel: 'Note interne (5 caractères minimum)',
        confirmLabel: 'Masquer l’avis',
        destructive: true,
      );
      if (note != null && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminContentRepositoryProvider).resolveReport(report.id, ReportDecision.hideReview, note: note),
          success: 'Avis masqué.',
          content: true,
        );
      }
    }

    Future<void> dismiss() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Rejeter ce signalement ?',
        message: 'L’avis reste en ligne. S’il avait été masqué automatiquement, il redevient visible '
            'dès qu’il repasse sous 3 signalements ouverts.',
        confirmLabel: 'Rejeter',
      );
      if (ok && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminContentRepositoryProvider).resolveReport(report.id, ReportDecision.dismiss),
          success: 'Signalement rejeté.',
          content: true,
        );
      }
    }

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
                // Signalement
                Text(
                  '${report.reportReason?.label ?? report.reason} · signalé le ${formatDateTime(report.createdAt)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (report.comment case final comment? when comment.trim().isNotEmpty)
                  Text('« $comment »', style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                // Avis visé
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ratingStars(review.rating)}  ${review.author.displayName} · ${formatDate(review.createdAt)}',
                        style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      SelectableText(review.comment ?? '(sans commentaire)', style: text.bodyMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.md,
                        children: [
                          InkWell(
                            onTap: () => context.go(Routes.adminSpace(item.spaceId)),
                            child: Text(item.spaceName, style: text.bodySmall?.copyWith(color: AppColors.primary)),
                          ),
                          InkWell(
                            onTap: () => context.go(Routes.adminReviewsWith(status: Routes.allStatuses, space: item.spaceId)),
                            child: Text('Tous ses avis', style: text.bodySmall?.copyWith(color: AppColors.primary)),
                          ),
                          Text(
                            [
                              '${item.openReportCount} signalement(s) ouvert(s)',
                              if (item.status == ReviewModerationStatus.hidden) 'masqué',
                            ].join(' · '),
                            style: muted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!open)
                  Text(
                    '${report.status.label}${report.resolvedAt == null ? '' : ' le ${formatDateTime(report.resolvedAt!)}'}',
                    style: muted,
                  ),
              ],
            ),
          ),
          if (open) ...[
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: 180,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  FilledButton(
                    onPressed: busy ? null : hide,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                    child: const Text('Masquer l’avis'),
                  ),
                  OutlinedButton(onPressed: busy ? null : dismiss, child: const Text('Rejeter')),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}