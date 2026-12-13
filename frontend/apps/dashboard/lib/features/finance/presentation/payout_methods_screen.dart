import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../application/finance_editor.dart';
import 'finance_page.dart';

/// /o/:orgId/finance/payout-methods : moyens de retrait (coordonnées masquées).
/// Ajout, par défaut, désactivation : propriétaire ; vérification : équipe PLAN SHAP.
class PayoutMethodsScreen extends ConsumerWidget {
  const PayoutMethodsScreen({super.key, required this.organizerId});

  final String organizerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = isFinanceOwner(ref, organizerId);
    final async = ref.watch(payoutMethodsProvider(organizerId));
    Future<void> add() =>
        showDialog<PayoutMethod>(context: context, builder: (_) => _PayoutMethodDialog(organizerId: organizerId));

    return FinanceTabPage(
      organizerId: organizerId,
      tab: FinanceTab.payoutMethods,
      actions: [
        if (owner)
          FilledButton.icon(onPressed: add, icon: const Icon(Icons.add), label: const Text('Ajouter un moyen')),
      ],
      child: asyncBody(
        async,
        (methods) => methods.isEmpty
            ? EmptyState(
                icon: Icons.credit_card_outlined,
                title: 'Aucun moyen de retrait',
                message: owner
                    ? 'Ajoutez un compte Mobile Money ou bancaire. L’équipe PLAN SHAP le vérifie avant le premier retrait.'
                    : 'Le propriétaire de l’organisateur ajoute les moyens de retrait.',
                actionLabel: owner ? 'Ajouter un moyen' : null,
                onAction: owner ? add : null,
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
                children: [
                  Text(
                    'Pour votre sécurité, les coordonnées ne sont jamais affichées en entier. '
                    'Un moyen ajouté est vérifié par l’équipe PLAN SHAP avant de pouvoir recevoir un retrait.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final method in methods) ...[
                    _MethodCard(organizerId: organizerId, method: method, owner: owner),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
        onRetry: () => ref.invalidate(payoutMethodsProvider(organizerId)),
      ),
    );
  }
}

class _MethodCard extends ConsumerWidget {
  const _MethodCard({required this.organizerId, required this.method, required this.owner});

  final String organizerId;
  final PayoutMethod method;
  final bool owner;

  Future<void> _act(BuildContext context, WidgetRef ref, {required bool disable}) async {
    if (disable) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Désactiver ${method.label} ?'),
          content: const Text('Il ne pourra plus recevoir de retrait. Les retraits passés ne sont pas modifiés.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Retour')),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Désactiver')),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(financeEditorProvider.notifier);
    final result = disable
        ? await controller.disable(organizerId, method.id)
        : await controller.setDefault(organizerId, method.id);
    final message = result != null
        ? (disable ? 'Moyen de retrait désactivé.' : 'Moyen de retrait par défaut modifié.')
        : ref.read(financeEditorProvider).message;
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(financeEditorProvider.select((s) => s.busy));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: method.isDefault ? AppColors.primary : AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(
            method.type == PayoutMethodType.bankTransfer ? Icons.account_balance_outlined : Icons.phone_iphone,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  '${method.type.label} · ${method.providerName}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text('${method.maskedDetails} · ${method.accountHolder}', style: text.bodyMedium),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    method.isUsable
                        ? StatusBadge(label: method.status.label, tone: BadgeTone.brand, dense: true)
                        : StatusBadge(
                            label: method.status == PayoutMethodStatus.pendingVerification
                                ? 'En attente de vérification par PLAN SHAP'
                                : method.status.label,
                            dense: true,
                          ),
                    if (method.isDefault) const StatusBadge(label: 'Par défaut', dense: true),
                    Text(
                      method.verifiedAt == null
                          ? 'Ajouté le ${formatDate(method.createdAt)}'
                          : 'Vérifié le ${formatDate(method.verifiedAt!)}',
                      style: muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (owner) ...[
            if (!method.isDefault)
              TextButton(
                onPressed: busy ? null : () => _act(context, ref, disable: false),
                child: const Text('Par défaut'),
              ),
            TextButton(
              onPressed: busy ? null : () => _act(context, ref, disable: true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Désactiver'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ajout d'un moyen de retrait : Mobile Money (+225) ou virement (RIB / IBAN).
class _PayoutMethodDialog extends ConsumerStatefulWidget {
  const _PayoutMethodDialog({required this.organizerId});

  final String organizerId;

  @override
  ConsumerState<_PayoutMethodDialog> createState() => _PayoutMethodDialogState();
}

class _PayoutMethodDialogState extends ConsumerState<_PayoutMethodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _holder = TextEditingController();
  final _phone = TextEditingController();
  final _account = TextEditingController();
  PayoutMethodType _type = PayoutMethodType.mobileMoney;
  bool _isDefault = true;

  static const _mobileProviders = ['Orange Money', 'MTN MoMo', 'Moov Money', 'Wave'];

  @override
  void dispose() {
    for (final controller in [_provider, _holder, _phone, _account]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final mobile = _type == PayoutMethodType.mobileMoney;
    final created = await ref
        .read(financeEditorProvider.notifier)
        .addPayoutMethod(
          widget.organizerId,
          PayoutMethodInput(
            type: _type,
            providerName: _provider.text,
            accountHolder: _holder.text,
            phone: mobile ? normalizeCiMobile(_phone.text) : null,
            accountNumber: mobile ? null : _account.text,
            isDefault: _isDefault,
          ),
        );
    if (created == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(created);
    messenger.showSnackBar(
      const SnackBar(content: Text('Moyen de retrait ajouté : il sera vérifié par l’équipe PLAN SHAP.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(financeEditorProvider);
    final controller = ref.read(financeEditorProvider.notifier);
    final text = Theme.of(context).textTheme;
    final mobile = _type == PayoutMethodType.mobileMoney;

    InputDecoration decoration(String label, {String? field, String? hint, String? helper}) => InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: field == null ? null : editor.fieldError(field),
    );

    return AlertDialog(
      title: const Text('Ajouter un moyen de retrait'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                SegmentedButton<PayoutMethodType>(
                  segments: const [
                    ButtonSegment(
                      value: PayoutMethodType.mobileMoney,
                      icon: Icon(Icons.phone_iphone),
                      label: Text('Mobile Money'),
                    ),
                    ButtonSegment(
                      value: PayoutMethodType.bankTransfer,
                      icon: Icon(Icons.account_balance_outlined),
                      label: Text('Virement'),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) => setState(() => _type = selection.single),
                ),
                if (mobile)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final name in _mobileProviders)
                        ChoiceChip(
                          label: Text(name),
                          selected: _provider.text == name,
                          onSelected: (_) => setState(() => _provider.text = name),
                        ),
                    ],
                  ),
                TextFormField(
                  controller: _provider,
                  maxLength: 80,
                  decoration: decoration(
                    mobile ? 'Opérateur' : 'Banque',
                    field: 'provider_name',
                    hint: mobile ? 'ex. Wave' : 'ex. Société Générale Côte d’Ivoire',
                  ),
                  onChanged: (_) => setState(() => controller.clearFieldError('provider_name')),
                  validator: (value) => (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                ),
                TextFormField(
                  controller: _holder,
                  maxLength: 150,
                  decoration: decoration(
                    'Titulaire du compte',
                    field: 'account_holder',
                    helper: 'Nom exact du titulaire, tel qu’enregistré chez l’opérateur ou la banque.',
                  ),
                  onChanged: (_) => controller.clearFieldError('account_holder'),
                  validator: (value) => (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                ),
                if (mobile)
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: decoration('Numéro Mobile Money', field: 'phone', hint: '07 01 02 03 04'),
                    onChanged: (_) => controller.clearFieldError('phone'),
                    validator: (value) =>
                        normalizeCiMobile(value ?? '') == null ? 'Numéro ivoirien à 10 chiffres' : null,
                  )
                else
                  TextFormField(
                    controller: _account,
                    maxLength: 50,
                    decoration: decoration('RIB / IBAN', field: 'account_number', hint: 'CI93 …'),
                    onChanged: (_) => controller.clearFieldError('account_number'),
                    validator: (value) {
                      final compact = (value ?? '').replaceAll(' ', '');
                      return compact.length < 8 ? 'Au moins 8 caractères' : null;
                    },
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Utiliser par défaut'),
                  value: _isDefault,
                  onChanged: (value) => setState(() => _isDefault = value ?? false),
                ),
                if (editor.message case final message?)
                  Text(message, style: text.bodyMedium?.copyWith(color: AppColors.error)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: editor.busy ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: editor.busy ? null : _save, child: BusyLabel(busy: editor.busy, label: 'Ajouter')),
      ],
    );
  }
}