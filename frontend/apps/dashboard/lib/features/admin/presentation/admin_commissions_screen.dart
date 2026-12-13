import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../application/admin_moderation.dart';
import 'admin_widgets.dart';

/// Cible lisible d'une règle : « Toute la plateforme », « Zouglou Prod », « Nuit du Zouglou (Zouglou Prod) ».
String commissionTarget(CommissionRule rule) => switch (rule.scope) {
  CommissionScope.global => 'Toute la plateforme',
  CommissionScope.organizer => rule.organizerName ?? 'Organisateur',
  CommissionScope.event =>
    rule.organizerName == null ? (rule.eventTitle ?? 'Événement') : '${rule.eventTitle ?? 'Événement'} (${rule.organizerName})',
  CommissionScope.unknown => '—',
};

/// /admin/finance/commissions : règles actives (par défaut) ou historique complet.
class AdminCommissionsScreen extends ConsumerWidget {
  const AdminCommissionsScreen({super.key, required this.query});

  final AdminCommissionRulesQuery query;

  void _go(BuildContext context, AdminCommissionRulesQuery next, {int page = 1}) =>
      context.go(adminCommissionsLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = PagedList<CommissionRule>(
      async: ref.watch(adminCommissionRulesProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, rule) => _RuleRow(rule: rule),
      empty: EmptyState(
        icon: Icons.percent,
        title: 'Aucune règle de commission',
        message: 'Sans règle, aucune commission n’est prélevée. Créez au moins une règle globale.',
        actionLabel: 'Nouvelle règle',
        onAction: () => showDialog<void>(context: context, builder: (_) => const _RuleDialog()),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminCommissionRulesProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Commissions',
          subtitle: 'La règle la plus précise s’applique : événement, puis organisateur, puis globale.',
          actions: [
            FilledButton.icon(
              onPressed: () => showDialog<void>(context: context, builder: (_) => const _RuleDialog()),
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle règle'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Actives')),
                ButtonSegment(value: false, label: Text('Historique')),
              ],
              selected: {query.activeOnly},
              onSelectionChanged: (value) => _go(context, (activeOnly: value.first, offset: 0)),
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

class _RuleRow extends ConsumerWidget {
  const _RuleRow({required this.rule});

  final CommissionRule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(adminModerationProvider).busy;
    final rate = rule.fixedPerTicket > 0
        ? '${rule.percentLabel} + ${fcfa(rule.fixedPerTicket)} / billet'
        : rule.percentLabel;
    final from = rule.validFrom;
    final until = rule.validUntil;

    Future<void> deactivate() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Désactiver cette règle ?',
        message: 'Les nouvelles commandes prendront la règle suivante (organisateur, puis globale). '
            'Les commandes déjà passées gardent leur commission.',
        confirmLabel: 'Désactiver',
        destructive: true,
      );
      if (ok && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminFinanceRepositoryProvider).deactivateCommissionRule(rule.id),
          success: 'Règle désactivée.',
          finance: true,
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(width: 120, child: StatusBadge(label: rule.scope.label, dense: true)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(commissionTarget(rule), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  [
                    ?rule.label,
                    if (from != null) 'du ${formatDate(from)}',
                    if (until != null) 'jusqu’au ${formatDate(until)}',
                    'créée le ${formatDate(rule.createdAt)}',
                  ].join(' · '),
                  style: muted,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(rate, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 120,
            child: rule.isActive
                ? TextButton(
                    onPressed: busy ? null : deactivate,
                    style: TextButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Désactiver'),
                  )
                : StatusBadge(label: 'Désactivée', dense: true),
          ),
        ],
      ),
    );
  }
}

/// Création d'une règle : portée, cible trouvée par recherche, taux, fixe, validité, libellé.
class _RuleDialog extends ConsumerStatefulWidget {
  const _RuleDialog();

  @override
  ConsumerState<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends ConsumerState<_RuleDialog> {
  CommissionScope _scope = CommissionScope.global;
  final _percent = TextEditingController();
  final _fixed = TextEditingController(text: '0');
  final _label = TextEditingController();
  final _search = TextEditingController();
  Future<List<({String id, String label})>>? _results;
  ({String id, String label})? _target;
  DateTime? _validFrom;
  DateTime? _validUntil;
  bool _busy = false;
  String? _error;
  String? _percentError;

  @override
  void dispose() {
    _percent.dispose();
    _fixed.dispose();
    _label.dispose();
    _search.dispose();
    super.dispose();
  }

  void _find() {
    final q = _search.text.trim();
    if (q.length < 2) return;
    setState(() {
      _target = null;
      _results = _scope == CommissionScope.organizer
          ? ref
                .read(adminOrganizersRepositoryProvider)
                .list(q: q, page: const PageRequest(limit: 10))
                .then((page) => [for (final o in page.items) (id: o.id, label: o.name)])
          : ref
                .read(adminModerationRepositoryProvider)
                .events(q: q, page: const PageRequest(limit: 10))
                .then(
                  (page) => [
                    for (final e in page.items)
                      (id: e.id, label: '${e.title} · ${e.summary.organizer.name} · ${formatDate(e.summary.startsAt)}'),
                  ],
                );
    });
  }

  Future<DateTime?> _pickDay(DateTime? current) async {
    final today = DateTime.now().toUtc();
    final day = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.utc(today.year, today.month, today.day),
      firstDate: DateTime.utc(today.year - 1),
      lastDate: DateTime.utc(today.year + 3),
    );
    return day == null ? null : DateTime.utc(day.year, day.month, day.day);
  }

  Future<void> _save() async {
    final percent = _percent.text.trim();
    final fixed = int.tryParse(_fixed.text.trim().replaceAll(' ', '')) ?? -1;
    setState(() {
      _percentError = isValidCommissionPercent(percent) ? null : 'Entre 0 et 50';
      _error = null;
    });
    if (_percentError != null) return;
    if (fixed < 0) {
      setState(() => _error = 'Montant fixe invalide.');
      return;
    }
    if (_scope != CommissionScope.global && _target == null) {
      setState(() => _error = 'Choisissez ${_scope == CommissionScope.organizer ? 'l’organisateur' : 'l’événement'}.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(adminFinanceRepositoryProvider)
          .createCommissionRule(
            CommissionRuleInput(
              percent: percent,
              fixedPerTicket: fixed,
              organizerId: _scope == CommissionScope.organizer ? _target!.id : null,
              eventId: _scope == CommissionScope.event ? _target!.id : null,
              validFrom: _validFrom,
              // Valable jusqu'à la fin du jour choisi
              validUntil: _validUntil?.add(const Duration(hours: 23, minutes: 59)),
              label: _label.text,
            ),
          );
      ref.invalidate(adminCommissionRulesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Règle créée.')));
        Navigator.of(context).pop();
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.userMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AlertDialog(
      title: const Text('Nouvelle règle de commission'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              SegmentedButton<CommissionScope>(
                segments: [
                  for (final scope in [CommissionScope.global, CommissionScope.organizer, CommissionScope.event])
                    ButtonSegment(value: scope, label: Text(scope.label)),
                ],
                selected: {_scope},
                onSelectionChanged: (value) => setState(() {
                  _scope = value.first;
                  _target = null;
                  _results = null;
                  _search.clear();
                }),
              ),
              if (_scope != CommissionScope.global) ...[
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _find(),
                  decoration: InputDecoration(
                    labelText: _scope == CommissionScope.organizer ? 'Nom de l’organisateur' : 'Titre de l’événement',
                    suffixIcon: IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: _find),
                  ),
                ),
                if (_results != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: FutureBuilder<List<({String id, String label})>>(
                      future: _results,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) return const Text('Recherche impossible.');
                        final items = snapshot.data;
                        if (items == null) return const LinearProgressIndicator();
                        if (items.isEmpty) return Text('Aucun résultat.', style: muted);
                        return ListView(
                          shrinkWrap: true,
                          children: [
                            for (final item in items)
                              ListTile(
                                dense: true,
                                selected: _target?.id == item.id,
                                leading: Icon(
                                  _target?.id == item.id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                ),
                                title: Text(item.label),
                                onTap: () => setState(() => _target = item),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
              Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _percent,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Taux (%)', hintText: '5', errorText: _percentError),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _fixed,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Fixe par billet (FCFA)'),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final day = await _pickDay(_validFrom);
                      if (day != null) setState(() => _validFrom = day);
                    },
                    icon: const Icon(Icons.event),
                    label: Text(_validFrom == null ? 'Dès maintenant' : 'Du ${formatDate(_validFrom!)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final day = await _pickDay(_validUntil);
                      if (day != null) setState(() => _validUntil = day);
                    },
                    icon: const Icon(Icons.event_busy),
                    label: Text(_validUntil == null ? 'Sans fin' : 'Jusqu’au ${formatDate(_validUntil!)}'),
                  ),
                  if (_validFrom != null || _validUntil != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _validFrom = null;
                        _validUntil = null;
                      }),
                      child: const Text('Sans limite de dates'),
                    ),
                ],
              ),
              TextField(
                controller: _label,
                decoration: const InputDecoration(labelText: 'Libellé (facultatif)', hintText: 'Tarif de lancement'),
              ),
              Text(
                'Une règle n’est jamais modifiée : pour changer un taux, créez une nouvelle règle puis désactivez l’ancienne.',
                style: muted,
              ),
              if (_error != null) Text(_error!, style: text.bodyMedium?.copyWith(color: AppColors.error)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Créer la règle')),
      ],
    );
  }
}