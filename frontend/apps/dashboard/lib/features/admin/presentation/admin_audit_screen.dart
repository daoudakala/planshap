import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../application/admin_supervision.dart';

/// /admin/audit : journal des actions d'administration et financières, plus récentes d'abord.
class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key, required this.query});

  final AdminAuditQuery query;

  void _go(BuildContext context, AdminAuditQuery next, {int page = 1}) =>
      context.go(adminAuditLocation(next, page: page));

  AdminAuditQuery _with({
    String? resource,
    bool? success,
    DateTime? from,
    DateTime? to,
    bool clearResource = false,
    bool clearSuccess = false,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearActor = false,
    bool clearTarget = false,
  }) => (
    actorId: clearActor ? null : query.actorId,
    resource: clearResource ? null : resource ?? query.resource,
    targetId: clearTarget ? null : query.targetId,
    success: clearSuccess ? null : success ?? query.success,
    from: clearFrom ? null : from ?? query.from,
    to: clearTo ? null : to ?? query.to,
    offset: 0,
  );

  Future<void> _pickDay(BuildContext context, {required bool isFrom}) async {
    final now = DateTime.now();
    final current = isFrom ? query.from : query.to;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2025),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: isFrom ? 'Du' : 'Au',
    );
    if (picked == null || !context.mounted) return;
    _go(context, isFrom ? _with(from: picked) : _with(to: picked));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminAuditLogsProvider(query));
    final filtered =
        query.resource != null ||
        query.success != null ||
        query.from != null ||
        query.to != null ||
        query.actorId != null ||
        query.targetId != null;
    final actorId = query.actorId;
    final targetId = query.targetId;
    final from = query.from;
    final to = query.to;
    final actorName = async.value?.items.where((e) => e.actorId == actorId).firstOrNull?.actorName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Journal',
          subtitle: 'Actions d’administration et financières, réussies ou refusées. Rien n’y est modifiable.',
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
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('resource|${query.resource}'),
                  initialValue: query.resource,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Domaine'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    for (final entry in auditResources.entries)
                      DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                  ],
                  onChanged: (value) => _go(context, _with(resource: value, clearResource: value == null)),
                ),
              ),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<bool?>(
                  key: ValueKey('outcome|${query.success}'),
                  initialValue: query.success,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Résultat'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Tous')),
                    DropdownMenuItem(value: true, child: Text('Réussies')),
                    DropdownMenuItem(value: false, child: Text('Refusées')),
                  ],
                  onChanged: (value) => _go(context, _with(success: value, clearSuccess: value == null)),
                ),
              ),
              _DayChip(
                label: from == null ? 'Du…' : 'Du ${formatDate(from)}',
                active: from != null,
                onPressed: () => _pickDay(context, isFrom: true),
                onClear: () => _go(context, _with(clearFrom: true)),
              ),
              _DayChip(
                label: to == null ? 'Au…' : 'Au ${formatDate(to)}',
                active: to != null,
                onPressed: () => _pickDay(context, isFrom: false),
                onClear: () => _go(context, _with(clearTo: true)),
              ),
              if (actorId != null)
                InputChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text('Acteur : ${actorName ?? _short(actorId)}'),
                  onDeleted: () => _go(context, _with(clearActor: true)),
                  deleteButtonTooltipMessage: 'Tous les acteurs',
                ),
              if (targetId != null)
                InputChip(
                  avatar: const Icon(Icons.adjust, size: 18),
                  label: Text('Cible : ${_short(targetId)}'),
                  onDeleted: () => _go(context, _with(clearTarget: true)),
                  deleteButtonTooltipMessage: 'Toutes les cibles',
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: PagedList<AuditLogEntry>(
            async: async,
            offset: query.offset,
            pageSize: adminPageSize,
            rowBuilder: (_, entry) => _AuditRow(entry: entry),
            empty: EmptyState(
              icon: Icons.history,
              title: filtered ? 'Aucune action ne correspond' : 'Journal vide',
              message: 'Chaque action d’administration y est enregistrée, même refusée.',
              actionLabel: filtered ? 'Retirer les filtres' : 'Actualiser',
              onAction: filtered
                  ? () => _go(context, (
                      actorId: null,
                      resource: null,
                      targetId: null,
                      success: null,
                      from: null,
                      to: null,
                      offset: 0,
                    ))
                  : () => ref.invalidate(adminAuditLogsProvider(query)),
            ),
            onPage: (number) => _go(context, query, page: number),
            onRetry: () => ref.invalidate(adminAuditLogsProvider(query)),
          ),
        ),
      ],
    );
  }
}

/// Identifiant raccourci pour une pastille (« 3f2a9c1e… »).
String _short(String id) => id.length > 8 ? '${id.substring(0, 8)}…' : id;

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label, required this.active, required this.onPressed, required this.onClear});

  final String label;
  final bool active;
  final VoidCallback onPressed;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => InputChip(
    avatar: const Icon(Icons.calendar_today_outlined, size: 16),
    label: Text(label),
    selected: active,
    showCheckmark: false,
    onPressed: onPressed,
    onDeleted: active ? onClear : null,
  );
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.entry});

  final AuditLogEntry entry;

  static const _json = JsonEncoder.withIndent('  ');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final mono = text.bodySmall?.copyWith(fontFamily: 'monospace');
    final label = auditActionLabel(entry);
    final payload = entry.payload;
    final roles = entry.actorRoles.where((r) => r != 'user').join(', ');

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(label ?? '${entry.method} ${entry.path}', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(
        [
          formatDateTime(entry.createdAt),
          roles.isEmpty ? entry.actorName : '${entry.actorName} ($roles)',
          auditResourceLabel(entry.resource),
        ].join(' · '),
        style: muted,
      ),
      trailing: entry.isSuccess
          ? const StatusBadge(label: 'Réussie', tone: BadgeTone.brand, dense: true)
          : StatusBadge(label: entry.errorCode == null ? 'Refusée' : 'Refusée · ${entry.errorCode}', dense: true),
      children: [
        if (label != null) SelectableText('${entry.method} ${entry.path}', style: mono),
        if (entry.targetId != null) SelectableText('Cible : ${entry.targetId}', style: mono),
        if (entry.pathParams.isNotEmpty) SelectableText('Paramètres : ${_json.convert(entry.pathParams)}', style: mono),
        const SizedBox(height: AppSpacing.xs),
        Text('Contenu envoyé', style: text.labelLarge),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.divider),
            borderRadius: AppRadius.mdAll,
          ),
          child: SelectableText(payload == null || payload.isEmpty ? '—' : _json.convert(payload), style: mono),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [
            if (entry.actorId != null) 'Compte ${entry.actorId}',
            if (entry.ipAddress != null) 'IP ${entry.ipAddress}',
            ?entry.userAgent,
          ].join(' · '),
          style: muted,
        ),
      ],
    );
  }
}