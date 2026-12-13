import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../../finance/presentation/withdrawals_screen.dart' show WithdrawalStatusBadge;
import '../application/admin_moderation.dart';
import 'admin_widgets.dart';

/// /admin/finance/withdrawals : file des retraits (en attente par défaut, les plus anciens d'abord).
class AdminWithdrawalsScreen extends ConsumerWidget {
  const AdminWithdrawalsScreen({super.key, required this.query});

  final AdminWithdrawalsQuery query;

  void _go(BuildContext context, AdminWithdrawalsQuery next, {int page = 1}) =>
      context.go(adminWithdrawalsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizerId = query.organizerId;
    final body = PagedList<WithdrawalAdmin>(
      async: ref.watch(adminWithdrawalsProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, item) => _WithdrawalRow(item: item),
      empty: EmptyState(
        icon: Icons.task_alt,
        title: query.status == WithdrawalStatus.pending ? 'Aucun retrait en attente' : 'Aucun retrait',
        message: 'Choisissez un autre statut pour voir d’autres retraits.',
        actionLabel: query.status == WithdrawalStatus.pending ? 'Voir les retraits en traitement' : 'Retraits en attente',
        onAction: () => _go(context, (
          status: query.status == WithdrawalStatus.pending ? WithdrawalStatus.processing : WithdrawalStatus.pending,
          organizerId: organizerId,
          offset: 0,
        )),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminWithdrawalsProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Retraits',
          subtitle: 'Transférez les fonds demandés par les organisateurs, puis confirmez avec la référence du transfert.',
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
                child: DropdownButtonFormField<WithdrawalStatus>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: [
                    for (final status in WithdrawalStatus.values)
                      if (status != WithdrawalStatus.unknown)
                        DropdownMenuItem(value: status, child: Text(status.label)),
                  ],
                  onChanged: (value) {
                    if (value != null) _go(context, (status: value, organizerId: organizerId, offset: 0));
                  },
                ),
              ),
              if (organizerId != null)
                InputChip(
                  avatar: const Icon(Icons.verified_outlined, size: 18),
                  label: Text('Organisateur : ${ref.watch(adminOrganizerProvider(organizerId)).value?.name ?? '…'}'),
                  onPressed: () => context.go(Routes.adminOrganizer(organizerId)),
                  onDeleted: () => _go(context, (status: query.status, organizerId: null, offset: 0)),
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

class _WithdrawalRow extends StatelessWidget {
  const _WithdrawalRow({required this.item});

  final WithdrawalAdmin item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final withdrawal = item.withdrawal;

    return InkWell(
      onTap: () => showDialog<void>(context: context, builder: (_) => _ProcessDialog(item: item)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${withdrawal.reference} · ${item.organizerName}',
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${withdrawal.payoutMethod.label} · demandé par ${item.requestedByName} '
                    'le ${formatDateTime(withdrawal.createdAt)}',
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(fcfa(withdrawal.amount), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: AppSpacing.md),
            SizedBox(width: 130, child: WithdrawalStatusBadge(status: withdrawal.status)),
          ],
        ),
      ),
    );
  }
}

/// Coordonnées complètes du bénéficiaire et actions selon le statut.
class _ProcessDialog extends ConsumerStatefulWidget {
  const _ProcessDialog({required this.item});

  final WithdrawalAdmin item;

  @override
  ConsumerState<_ProcessDialog> createState() => _ProcessDialogState();
}

class _ProcessDialogState extends ConsumerState<_ProcessDialog> {
  final _reference = TextEditingController();
  final _reason = TextEditingController();
  String? _referenceError;
  String? _reasonError;

  @override
  void dispose() {
    _reference.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _run(WithdrawalAction action, String success) async {
    final reference = _reference.text.trim();
    final reason = _reason.text.trim();
    setState(() {
      _referenceError = action == WithdrawalAction.complete && reference.isEmpty
          ? 'Indiquez la référence du transfert'
          : null;
      _reasonError = (action == WithdrawalAction.fail || action == WithdrawalAction.cancel) && reason.length < 5
          ? 'Motif obligatoire (5 caractères minimum)'
          : null;
    });
    if (_referenceError != null || _reasonError != null) return;

    final done = await runAdminAction(
      context,
      ref,
      action: (_) => ref
          .read(adminFinanceRepositoryProvider)
          .processWithdrawal(
            widget.item.id,
            action,
            externalReference: action == WithdrawalAction.complete ? reference : null,
            reason: action == WithdrawalAction.fail || action == WithdrawalAction.cancel ? reason : null,
          ),
      success: success,
      organizerId: widget.item.organizerId,
      finance: true,
    );
    if (done && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final item = widget.item;
    final withdrawal = item.withdrawal;
    final details = item.payoutDetails;
    final status = withdrawal.status;
    final busy = ref.watch(adminModerationProvider).busy;
    final destination = details.destination;

    return AlertDialog(
      title: Text('Retrait ${withdrawal.reference}'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(fcfa(withdrawal.amount), style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  WithdrawalStatusBadge(status: status),
                ],
              ),
              AdminInfoLine(label: 'Organisateur', value: item.organizerName),
              AdminInfoLine(label: 'Demandé par', value: item.requestedByName),
              AdminInfoLine(label: 'Le', value: formatDateTime(withdrawal.createdAt)),
              if (withdrawal.note case final note?) AdminInfoLine(label: 'Note', value: note),
              const Divider(color: AppColors.divider),
              Text('Bénéficiaire', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              AdminInfoLine(label: 'Moyen', value: [?details.providerName, ?details.type].join(' · ')),
              AdminInfoLine(label: 'Titulaire', value: details.accountHolder),
              Row(
                children: [
                  Expanded(
                    child: AdminInfoLine(
                      label: details.phone != null ? 'Numéro' : 'RIB / IBAN',
                      value: destination,
                    ),
                  ),
                  if (destination != null)
                    IconButton(
                      tooltip: 'Copier',
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: destination));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copié.')));
                      },
                    ),
                ],
              ),
              if (withdrawal.externalReference case final reference?)
                AdminInfoLine(label: 'Référence du transfert', value: reference),
              if (withdrawal.failureReason case final reason?) AdminInfoLine(label: 'Motif', value: reason),
              if (status.isOpen) ...[
                const Divider(color: AppColors.divider),
                Text(
                  status == WithdrawalStatus.pending
                      ? 'Démarrez quand vous lancez le transfert, puis terminez avec sa référence.'
                      : 'Transfert en cours : terminez avec sa référence, ou signalez l’échec.',
                  style: muted,
                ),
                TextField(
                  controller: _reference,
                  decoration: InputDecoration(
                    labelText: 'Référence du transfert (pour terminer)',
                    errorText: _referenceError,
                  ),
                ),
                TextField(
                  controller: _reason,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: status == WithdrawalStatus.pending
                        ? 'Motif (pour un échec ou une annulation)'
                        : 'Motif (pour un échec)',
                    helperText: 'Visible par l’organisateur ; le montant lui est restitué.',
                    errorText: _reasonError,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer')),
        if (status == WithdrawalStatus.pending) ...[
          TextButton(
            onPressed: busy ? null : () => _run(WithdrawalAction.cancel, 'Retrait annulé, montant restitué.'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Annuler le retrait'),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => _run(WithdrawalAction.start, 'Retrait en traitement.'),
            child: const Text('Démarrer'),
          ),
        ],
        if (status == WithdrawalStatus.processing)
          TextButton(
            onPressed: busy ? null : () => _run(WithdrawalAction.fail, 'Échec enregistré, montant restitué.'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Échec'),
          ),
        if (status.isOpen)
          FilledButton(
            onPressed: busy ? null : () => _run(WithdrawalAction.complete, 'Retrait effectué.'),
            child: const Text('Terminer'),
          ),
      ],
    );
  }
}