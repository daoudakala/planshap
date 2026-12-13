import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../application/finance_editor.dart';

/// « Demander un retrait » (propriétaire) : montant proposé = disponible, moyens vérifiés seulement.
Future<Withdrawal?> showWithdrawalDialog(BuildContext context, {required String organizerId}) =>
    showDialog<Withdrawal>(context: context, builder: (_) => _WithdrawalDialog(organizerId: organizerId));

class _WithdrawalDialog extends ConsumerStatefulWidget {
  const _WithdrawalDialog({required this.organizerId});

  final String organizerId;

  @override
  ConsumerState<_WithdrawalDialog> createState() => _WithdrawalDialogState();
}

class _WithdrawalDialogState extends ConsumerState<_WithdrawalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _methodId;
  bool _prefilled = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final created = await ref
        .read(financeEditorProvider.notifier)
        .requestWithdrawal(
          widget.organizerId,
          WithdrawalInput(amount: int.parse(_amount.text.trim()), payoutMethodId: _methodId!, note: _note.text),
        );
    if (created == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(created);
    messenger.showSnackBar(
      SnackBar(content: Text('Retrait ${created.reference} demandé : ${fcfa(created.amount)} bloqués sur votre solde.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(financeEditorProvider);
    final balance = ref.watch(financeBalanceProvider(widget.organizerId)).value;
    final methods = ref.watch(payoutMethodsProvider(widget.organizerId));
    final usable = (methods.value ?? const <PayoutMethod>[]).where((m) => m.isUsable).toList();
    final text = Theme.of(context).textTheme;
    final available = balance?.available ?? 0;

    if (!_prefilled && balance != null && methods.hasValue) {
      _prefilled = true;
      _amount.text = available > 0 ? '$available' : '';
      _methodId = (usable.where((m) => m.isDefault).firstOrNull ?? usable.firstOrNull)?.id;
    }

    Widget content;
    if (!methods.hasValue || balance == null) {
      content = const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
    } else if (usable.isEmpty) {
      content = Text(
        'Aucun moyen de retrait vérifié. Ajoutez un compte Mobile Money ou bancaire ; l’équipe PLAN SHAP '
        'le vérifie avant le premier retrait.',
        style: text.bodyMedium,
      );
    } else {
      content = Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Text('Disponible : ${fcfa(available)}', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            TextFormField(
              controller: _amount,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Montant (FCFA)',
                helperText: 'Bloqué sur votre solde dès la demande ; restitué si le transfert échoue.',
                helperMaxLines: 2,
                errorText: editor.fieldError('amount'),
              ),
              onChanged: (_) => ref.read(financeEditorProvider.notifier).clearFieldError('amount'),
              validator: (value) {
                final amount = int.tryParse(value?.trim() ?? '');
                if (amount == null || amount < 1) return 'Indiquez un montant';
                if (amount > available) return 'Au plus ${fcfa(available)}';
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: _methodId,
              decoration: const InputDecoration(labelText: 'Vers'),
              items: [
                for (final method in usable)
                  DropdownMenuItem(value: method.id, child: Text('${method.label} · ${method.accountHolder}')),
              ],
              validator: (value) => value == null ? 'Choisissez un moyen de retrait' : null,
              onChanged: (value) => setState(() => _methodId = value),
            ),
            TextFormField(
              controller: _note,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'Note (facultatif)', hintText: 'ex. Avance cachets artistes'),
            ),
            if (editor.message case final message?)
              Text(message, style: text.bodyMedium?.copyWith(color: AppColors.error)),
          ],
        ),
      );
    }

    return AlertDialog(
      title: const Text('Demander un retrait'),
      content: SizedBox(width: 480, child: SingleChildScrollView(child: content)),
      actions: [
        TextButton(onPressed: editor.busy ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        if (methods.hasValue && usable.isEmpty)
          FilledButton(
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.go(Routes.organizerFinancePayoutMethods(widget.organizerId));
            },
            child: const Text('Ajouter un moyen de retrait'),
          )
        else
          FilledButton(
            onPressed: editor.busy || balance == null || available <= 0 ? null : _submit,
            child: BusyLabel(busy: editor.busy, label: 'Demander'),
          ),
      ],
    );
  }
}