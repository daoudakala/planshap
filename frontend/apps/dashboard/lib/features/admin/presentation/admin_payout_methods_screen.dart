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

/// /admin/finance/payout-methods : moyens de retrait à vérifier (par défaut), les plus anciens d'abord.
class AdminPayoutMethodsScreen extends ConsumerWidget {
  const AdminPayoutMethodsScreen({super.key, required this.query});

  final AdminPayoutMethodsQuery query;

  void _go(BuildContext context, AdminPayoutMethodsQuery next, {int page = 1}) =>
      context.go(adminPayoutMethodsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toVerify = query.status == PayoutMethodStatus.pendingVerification;
    final body = PagedList<PayoutMethodAdmin>(
      async: ref.watch(adminPayoutMethodsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, method) => _MethodRow(method: method),
      empty: EmptyState(
        icon: Icons.task_alt,
        title: toVerify ? 'Aucun moyen de retrait à vérifier' : 'Aucun moyen de retrait',
        message: 'Choisissez un autre statut pour voir d’autres moyens de retrait.',
        actionLabel: toVerify ? 'Voir les moyens vérifiés' : 'Moyens à vérifier',
        onAction: () => _go(context, (
          status: toVerify ? PayoutMethodStatus.verified : PayoutMethodStatus.pendingVerification,
          offset: 0,
        )),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminPayoutMethodsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Moyens de retrait',
          subtitle: 'Vérifiez que le titulaire correspond bien à l’organisateur avant tout premier retrait.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 280,
              child: DropdownButtonFormField<PayoutMethodStatus>(
                key: ValueKey('status|${query.status}'),
                initialValue: query.status,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: [
                  for (final status in PayoutMethodStatus.values)
                    if (status != PayoutMethodStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) {
                  if (value != null) _go(context, (status: value, offset: 0));
                },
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

class _MethodRow extends ConsumerWidget {
  const _MethodRow({required this.method});

  final PayoutMethodAdmin method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final base = method.method;
    final busy = ref.watch(adminModerationProvider).busy;

    Future<void> verify() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Vérifier ce moyen de retrait ?',
        message:
            'Confirmez que « ${base.accountHolder} » correspond bien à ${method.organizerName} '
            '(pièce, RCCM ou échange avec l’organisateur). Il pourra ensuite recevoir des retraits.',
        confirmLabel: 'Vérifier',
      );
      if (ok && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminFinanceRepositoryProvider).verifyPayoutMethod(method.id),
          success: 'Moyen de retrait vérifié.',
          finance: true,
        );
      }
    }

    Future<void> disable() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Désactiver ce moyen de retrait ?',
        message: 'Il ne pourra plus recevoir de retrait, et ne pourra pas être réactivé : '
            'l’organisateur devra en ajouter un nouveau.',
        confirmLabel: 'Désactiver',
        destructive: true,
      );
      if (ok && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminFinanceRepositoryProvider).disablePayoutMethod(method.id),
          success: 'Moyen de retrait désactivé.',
          finance: true,
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.go(Routes.adminOrganizer(method.organizerId)),
                  child: Text(method.organizerName, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Text('${base.type.label} · ${base.providerName} · titulaire : ${base.accountHolder}', style: muted),
                SelectableText(method.destination ?? base.maskedDetails, style: text.bodyMedium),
                Text(
                  [
                    'Ajouté le ${formatDate(base.createdAt)}',
                    if (base.verifiedAt case final at?) 'vérifié le ${formatDate(at)}',
                    if (base.isDefault) 'par défaut',
                  ].join(' · '),
                  style: muted,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          if (base.status == PayoutMethodStatus.pendingVerification)
            FilledButton(onPressed: busy ? null : verify, child: const Text('Vérifier')),
          if (base.status != PayoutMethodStatus.disabled && base.status != PayoutMethodStatus.unknown) ...[
            const SizedBox(width: AppSpacing.sm),
            TextButton(
              onPressed: busy ? null : disable,
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Désactiver'),
            ),
          ],
          if (base.status == PayoutMethodStatus.disabled) StatusBadge(label: base.status.label, dense: true),
        ],
      ),
    );
  }
}