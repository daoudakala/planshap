import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/date_time_field.dart';
import '../../../shared/form_layout.dart';
import '../application/ticketing_editor.dart';

/// Création (type null) ou modification d'une catégorie de billets.
///
/// `canSell` : organisateur autorisé à vendre (niveau 4) ; sinon catégories gratuites seulement.
Future<TicketTypeBusiness?> showTicketTypeDialog(
  BuildContext context, {
  required String eventId,
  required bool canSell,
  TicketTypeBusiness? type,
  int nextSortOrder = 0,
}) => showDialog<TicketTypeBusiness>(
  context: context,
  builder: (_) => _TicketTypeDialog(eventId: eventId, canSell: canSell, type: type, nextSortOrder: nextSortOrder),
);

class _TicketTypeDialog extends ConsumerStatefulWidget {
  const _TicketTypeDialog({required this.eventId, required this.canSell, required this.type, required this.nextSortOrder});

  final String eventId;
  final bool canSell;
  final TicketTypeBusiness? type;
  final int nextSortOrder;

  @override
  ConsumerState<_TicketTypeDialog> createState() => _TicketTypeDialogState();
}

class _TicketTypeDialogState extends ConsumerState<_TicketTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final _maxPerOrder = TextEditingController();

  bool _free = true;
  bool _requiresName = false;
  DateTime? _salesStart;
  DateTime? _salesEnd;

  TicketTypeBusiness? get _type => widget.type;

  /// Prix figé : billets vendus ou réservés.
  bool get _priceLocked => _type?.isPriceLocked ?? false;

  @override
  void initState() {
    super.initState();
    final type = _type;
    if (type == null) {
      _quantity.text = '100';
      _maxPerOrder.text = '10';
      _free = !widget.canSell;
      return;
    }
    _name.text = type.name;
    _description.text = type.description ?? '';
    _free = type.isFree;
    _price.text = type.isFree ? '' : '${type.price}';
    _quantity.text = '${type.quantity}';
    _maxPerOrder.text = '${type.maxPerOrder}';
    _requiresName = type.requiresAttendeeName;
    _salesStart = type.salesStartAt;
    _salesEnd = type.salesEndAt;
  }

  @override
  void dispose() {
    for (final controller in [_name, _description, _price, _quantity, _maxPerOrder]) {
      controller.dispose();
    }
    super.dispose();
  }

  TicketTypeInput _input() => TicketTypeInput(
    name: _name.text,
    description: _description.text,
    price: _free ? 0 : int.parse(_price.text.trim()),
    quantity: int.parse(_quantity.text.trim()),
    salesStartAt: _salesStart,
    salesEndAt: _salesEnd,
    maxPerOrder: int.parse(_maxPerOrder.text.trim()),
    requiresAttendeeName: _requiresName,
    sortOrder: _type?.sortOrder ?? widget.nextSortOrder,
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(ticketTypeEditorProvider.notifier);
    final type = _type;
    final saved = type == null ? await controller.create(widget.eventId, _input()) : await controller.update(type, _input());
    if (saved != null && mounted) Navigator.of(context).pop(saved);
  }

  String? _number(String? value, {required int min, int? max, required String message}) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < min || (max != null && number > max)) return message;
    return null;
  }

  void _setSales({required bool isStart, required DateTime? value}) => setState(() {
    if (isStart) {
      _salesStart = value;
    } else {
      _salesEnd = value;
    }
  });

  /// Ouvre / retire une borne de la fenêtre de vente (proposée à demain 10 h).
  DateTime _defaultSalesMoment() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day + 1, 10);
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(ticketTypeEditorProvider);
    final controller = ref.read(ticketTypeEditorProvider.notifier);
    final type = _type;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    InputDecoration decoration(String label, {String? field, String? hint, String? helper}) => InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      helperMaxLines: 2,
      errorText: field == null ? null : editor.fieldError(field),
    );

    return AlertDialog(
      title: Text(type == null ? 'Nouvelle catégorie de billets' : 'Modifier « ${type.name} »'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: type == null,
                  maxLength: 80,
                  decoration: decoration('Nom', field: 'name', hint: 'ex. Standard, VIP, Prévente'),
                  onChanged: (_) => controller.clearFieldError('name'),
                  validator: (value) => (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                ),
                TextFormField(
                  controller: _description,
                  maxLength: 500,
                  maxLines: 3,
                  minLines: 1,
                  decoration: decoration('Description (facultatif)', field: 'description', hint: 'ex. Accès carré VIP + 1 boisson'),
                ),

                // --- Prix ---
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Gratuit (sur inscription)'),
                  subtitle: _priceLocked
                      ? const Text('Prix figé : des billets sont vendus ou réservés. Créez une autre catégorie pour un autre prix.')
                      : !widget.canSell
                      ? const Text('Vente payante à partir du niveau 4 de vérification de l’organisateur.')
                      : null,
                  value: _free,
                  onChanged: (_priceLocked || !widget.canSell) ? null : (value) => setState(() => _free = value),
                ),
                if (!_free)
                  TextFormField(
                    controller: _price,
                    enabled: !_priceLocked,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: decoration('Prix (FCFA)', field: 'price', hint: 'ex. 5000'),
                    onChanged: (_) => controller.clearFieldError('price'),
                    validator: (value) =>
                        _number(value, min: 1, max: 10000000, message: 'Prix entre 1 et 10 000 000 FCFA'),
                  ),

                // --- Quantités ---
                FieldRow(
                  children: [
                    TextFormField(
                      controller: _quantity,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: decoration(
                        'Quantité',
                        field: 'quantity',
                        helper: type != null && type.minQuantity > 0
                            ? 'Au moins ${type.minQuantity} (vendus ou réservés)'
                            : null,
                      ),
                      onChanged: (_) => controller.clearFieldError('quantity'),
                      validator: (value) {
                        final min = type == null || type.minQuantity < 1 ? 1 : type.minQuantity;
                        return _number(value, min: min, max: 1000000, message: 'Au moins $min');
                      },
                    ),
                    TextFormField(
                      controller: _maxPerOrder,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: decoration('Maximum par commande', field: 'max_per_order'),
                      onChanged: (_) => controller.clearFieldError('max_per_order'),
                      validator: (value) => _number(value, min: 1, max: 50, message: 'Entre 1 et 50'),
                    ),
                  ],
                ),

                // --- Fenêtre de vente ---
                Text('Période de vente (facultatif)', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text('Sans date : en vente dès la publication, jusqu’à la fin de l’événement.', style: muted),
                for (final (label, isStart) in [('Début de la vente', true), ('Fin de la vente', false)])
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: (isStart ? _salesStart : _salesEnd) == null
                            ? InputDecorator(
                                decoration: InputDecoration(labelText: label),
                                child: Text('Non fixé', style: muted),
                              )
                            : DateTimeField(
                                label: label,
                                value: (isStart ? _salesStart : _salesEnd)!,
                                errorText: editor.fieldError(isStart ? 'sales_start_at' : 'sales_end_at'),
                                onChanged: (value) => _setSales(isStart: isStart, value: value),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: (isStart ? _salesStart : _salesEnd) == null
                            ? TextButton(
                                onPressed: () => _setSales(isStart: isStart, value: _defaultSalesMoment()),
                                child: const Text('Fixer'),
                              )
                            : IconButton(
                                tooltip: 'Retirer la date',
                                onPressed: () => _setSales(isStart: isStart, value: null),
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ],
                  ),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Nom du participant obligatoire'),
                  subtitle: const Text('L’acheteur indique un nom par billet (contrôle à l’entrée).'),
                  value: _requiresName,
                  onChanged: (value) => setState(() => _requiresName = value ?? false),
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
        FilledButton(
          onPressed: editor.busy ? null : _save,
          child: BusyLabel(busy: editor.busy, label: type == null ? 'Créer' : 'Enregistrer'),
        ),
      ],
    );
  }
}