import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../../events/presentation/events_screen.dart' show EventStatusBadge;
import '../../organizers/presentation/organizers_screen.dart' show VerificationBadge;
import '../application/admin_moderation.dart';
import '../application/admin_supervision.dart';
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// Liste
// ---------------------------------------------------------------------------

/// /admin/organizers : organisateurs (actifs par défaut), filtrés par statut, niveau et nom dans l'URL.
class AdminOrganizersScreen extends ConsumerWidget {
  const AdminOrganizersScreen({super.key, required this.query});

  final AdminOrganizersQuery query;

  void _go(BuildContext context, AdminOrganizersQuery next, {int page = 1}) =>
      context.go(adminOrganizersLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.status != OrganizerStatus.active || query.level != null || query.q != null;
    final body = PagedList<OrganizerBusiness>(
      async: ref.watch(adminOrganizersProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, organizer) => _OrganizerRow(organizer: organizer),
      empty: EmptyState(
        icon: Icons.verified_outlined,
        title: filtered ? 'Aucun organisateur ne correspond' : 'Aucun organisateur actif',
        message: filtered ? 'Changez de statut, de niveau ou de recherche.' : 'Les organisateurs créés apparaîtront ici.',
        actionLabel: filtered ? 'Retirer les filtres' : 'Voir tous les organisateurs',
        onAction: () => _go(
          context,
          filtered
              ? (status: OrganizerStatus.active, level: null, q: null, offset: 0)
              : (status: null, level: null, q: null, offset: 0),
        ),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminOrganizersProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Organisateurs',
          subtitle: 'Vérifiez l’identité des organisateurs et autorisez la vente de billets payants (niveau 4).',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<OrganizerStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: const [
                    DropdownMenuItem(value: OrganizerStatus.active, child: Text('Actifs')),
                    DropdownMenuItem(value: OrganizerStatus.suspended, child: Text('Suspendus')),
                    DropdownMenuItem(value: null, child: Text('Tous')),
                  ],
                  onChanged: (value) => _go(context, (status: value, level: query.level, q: query.q, offset: 0)),
                ),
              ),
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<VerificationLevel?>(
                  key: ValueKey('level|${query.level}'),
                  initialValue: query.level,
                  decoration: const InputDecoration(labelText: 'Niveau de vérification'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous les niveaux')),
                    for (final level in VerificationLevel.values)
                      if (level != VerificationLevel.unknown)
                        DropdownMenuItem(value: level, child: Text('${level.value} · ${level.label}')),
                  ],
                  onChanged: (value) => _go(context, (status: query.status, level: value, q: query.q, offset: 0)),
                ),
              ),
              SizedBox(
                width: 300,
                child: AdminSearchField(
                  initial: query.q,
                  hint: 'Nom de l’organisateur',
                  onSearch: (value) => _go(context, (status: query.status, level: query.level, q: value, offset: 0)),
                ),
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

class _OrganizerRow extends StatelessWidget {
  const _OrganizerRow({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final suspended = organizer.status == OrganizerStatus.suspended;

    return InkWell(
      onTap: () => context.go(Routes.adminOrganizer(organizer.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            SizedBox(width: 48, child: ImagePreview(url: organizer.logoUrl, aspectRatio: 1, icon: Icons.groups_outlined)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    organizer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    [
                      ?organizer.cityName,
                      organizer.canSellTickets ? 'Vend des billets payants' : 'Billets payants non autorisés',
                      'créé le ${formatDate(organizer.createdAt)}',
                    ].join(' · '),
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            if (suspended) ...[
              StatusBadge(label: OrganizerStatus.suspended.label, dense: true),
              const SizedBox(width: AppSpacing.sm),
            ],
            VerificationBadge(level: organizer.verificationLevel),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fiche
// ---------------------------------------------------------------------------

/// /admin/organizers/:organizerId : profil, informations légales, équipe, événements ;
/// décisions : niveau de vérification, suspension.
class AdminOrganizerScreen extends ConsumerStatefulWidget {
  const AdminOrganizerScreen({super.key, required this.organizerId});

  final String organizerId;

  @override
  ConsumerState<AdminOrganizerScreen> createState() => _AdminOrganizerScreenState();
}

class _AdminOrganizerScreenState extends ConsumerState<AdminOrganizerScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(adminModerationProvider.notifier).clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminOrganizerProvider(widget.organizerId));
    final organizer = async.value;

    Widget header(String title, {String? subtitle}) => PageHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.go(auditOfTarget(widget.organizerId)),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
        TextButton.icon(
          onPressed: () => context.go(Routes.adminOrganizers),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Organisateurs'),
        ),
      ],
    );

    if (organizer == null) {
      final error = async.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header('Organisateur'),
          Expanded(
            child: async.hasError
                ? (error is ApiException && error.statusCode == 404
                      ? const EmptyState(
                          icon: Icons.groups_outlined,
                          title: 'Organisateur introuvable',
                          message: 'Le lien est peut-être incorrect.',
                        )
                      : ErrorState(
                          message: error is ApiException ? error.userMessage : null,
                          onRetry: () => ref.invalidate(adminOrganizerProvider(widget.organizerId)),
                        ))
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(
          organizer.name,
          subtitle: '${organizer.status.label} · Niveau ${organizer.verificationLevel.value} · '
              '${organizer.verificationLevel.label}',
        ),
        Expanded(
          child: AdminReviewLayout(
            preview: [
              _Profile(organizer: organizer),
              _Team(organizerId: organizer.id),
              _RecentEvents(organizerId: organizer.id),
            ],
            actions: [
              // Clé : le formulaire repart des valeurs relues après chaque enregistrement
              _VerificationCard(
                key: ValueKey('${organizer.id}|${organizer.verificationLevel}|${organizer.updatedAt}'),
                organizer: organizer,
              ),
              _StatusCard(organizer: organizer),
              _FinanceCard(organizer: organizer),
            ],
          ),
        ),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final verifiedAt = organizer.verifiedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AdminCard(
          title: 'Informations légales',
          children: [
            Text(
              'À contrôler avant de passer au niveau 3 (identité vérifiée).',
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            AdminInfoLine(label: 'Raison sociale', value: organizer.legalName),
            AdminInfoLine(label: 'RCCM', value: organizer.rccm),
            AdminInfoLine(label: 'Compte contribuable', value: organizer.taxNumber),
            AdminInfoLine(label: 'Vérifié le', value: verifiedAt == null ? null : formatDateTime(verifiedAt)),
          ],
        ),
        AdminCard(
          title: 'Profil public',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.lg,
              children: [
                SizedBox(
                  width: 96,
                  child: ImagePreview(url: organizer.logoUrl, aspectRatio: 1, icon: Icons.groups_outlined),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AdminInfoLine(label: 'Ville', value: organizer.cityName),
                      AdminInfoLine(label: 'Téléphone', value: organizer.phone),
                      AdminInfoLine(label: 'WhatsApp', value: organizer.whatsapp),
                      AdminInfoLine(label: 'E-mail', value: organizer.email),
                      AdminInfoLine(label: 'Site web', value: organizer.website),
                      AdminInfoLine(label: 'Créé le', value: formatDateTime(organizer.createdAt)),
                    ],
                  ),
                ),
              ],
            ),
            Text('Présentation', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            SelectableText(organizer.description ?? '—', style: text.bodyMedium),
          ],
        ),
      ],
    );
  }
}

class _Team extends ConsumerWidget {
  const _Team({required this.organizerId});

  final String organizerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(organizerMembersProvider(organizerId));
    final members = async.value;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AdminCard(
      title: 'Équipe',
      children: [
        if (members != null)
          for (final member in members)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member.fullName, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text([member.phone, ?member.email].join(' · '), style: muted),
                      ],
                    ),
                  ),
                  StatusBadge(label: member.role.label, dense: true),
                ],
              ),
            )
        else if (async.hasError)
          ErrorState(
            message: async.error is ApiException ? (async.error! as ApiException).userMessage : null,
            onRetry: () => ref.invalidate(organizerMembersProvider(organizerId)),
          )
        else
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

/// Derniers événements de l'organisateur (tous statuts), vers leur fiche de contrôle.
class _RecentEvents extends ConsumerWidget {
  const _RecentEvents({required this.organizerId});

  final String organizerId;

  static const _shown = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AdminEventsQuery query = (status: null, q: null, organizerId: organizerId, offset: 0);
    final async = ref.watch(adminEventsProvider(query));
    final page = async.value;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AdminCard(
      title: page == null ? 'Événements' : 'Événements · ${page.total}',
      trailing: TextButton(
        onPressed: () => context.go(adminEventsLocation(query)),
        child: const Text('Voir tous'),
      ),
      children: [
        if (page != null)
          if (page.items.isEmpty)
            Text('Aucun événement.', style: muted)
          else
            for (final event in page.items.take(_shown))
              InkWell(
                onTap: () => context.go(Routes.adminEvent(event.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.title, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(formatPeriod(event.summary.startsAt, event.summary.endsAt), style: muted),
                          ],
                        ),
                      ),
                      EventStatusBadge(status: event.status),
                    ],
                  ),
                ),
              )
        else if (async.hasError)
          ErrorState(
            message: async.error is ApiException ? (async.error! as ApiException).userMessage : null,
            onRetry: () => ref.invalidate(adminEventsProvider(query)),
          )
        else
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

/// Niveau de vérification (1 à 4) et note pour l'organisateur.
class _VerificationCard extends ConsumerStatefulWidget {
  const _VerificationCard({super.key, required this.organizer});

  final OrganizerBusiness organizer;

  @override
  ConsumerState<_VerificationCard> createState() => _VerificationCardState();
}

class _VerificationCardState extends ConsumerState<_VerificationCard> {
  late VerificationLevel _level = widget.organizer.verificationLevel;
  final _note = TextEditingController();
  String? _noteError;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final organizer = widget.organizer;
    final from = organizer.verificationLevel;
    final note = _note.text.trim();
    if (verificationNoteRequired(from, _level) && note.length < 5) {
      setState(() => _noteError = 'Expliquez à l’organisateur pourquoi son niveau baisse (5 caractères minimum).');
      return;
    }
    final consequence = verificationConsequence(from, _level);
    if (consequence != null) {
      final ok = await confirmAdminAction(
        context,
        title: 'Passer au niveau ${_level.value} ?',
        message: consequence,
        confirmLabel: 'Confirmer',
        destructive: _level.value < from.value,
      );
      if (!ok || !mounted) return;
    }
    await runAdminAction(
      context,
      ref,
      action: (_) => ref
          .read(adminOrganizersRepositoryProvider)
          .setVerification(organizer.id, _level, note: note.isEmpty ? null : note),
      success: 'Niveau ${_level.value} enregistré.',
      organizerId: organizer.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final organizer = widget.organizer;
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(adminModerationProvider).busy;
    final changed = _level != organizer.verificationLevel || _note.text.trim().isNotEmpty;
    final current = organizer.verificationNote;

    return AdminCard(
      title: 'Vérification',
      children: [
        Align(alignment: Alignment.centerLeft, child: VerificationBadge(level: organizer.verificationLevel)),
        Text(
          organizer.canSellTickets
              ? 'Vente de billets payants autorisée.'
              : 'Vente de billets payants : à partir du niveau 4 (organisateur actif).',
          style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        if (current != null && current.isNotEmpty) Text('Note actuelle : $current', style: text.bodySmall),
        for (final level in VerificationLevel.values)
          if (level != VerificationLevel.unknown)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              selected: level == _level,
              leading: Icon(level == _level ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text('${level.value} · ${level.label}'),
              subtitle: Text(level.description),
              onTap: () => setState(() => _level = level),
            ),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(
            labelText: verificationNoteRequired(organizer.verificationLevel, _level)
                ? 'Note pour l’organisateur (obligatoire)'
                : 'Note pour l’organisateur (facultative)',
            helperText: 'Affichée sur son tableau de bord.',
            errorText: _noteError,
          ),
          onChanged: (_) => setState(() => _noteError = null),
        ),
        FilledButton(
          onPressed: busy || !changed ? null : _save,
          child: const Text('Enregistrer le niveau'),
        ),
      ],
    );
  }
}

/// Suspension / réactivation.
class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(adminModerationProvider).busy;
    final suspended = organizer.status == OrganizerStatus.suspended;

    Future<void> suspend() async {
      final reason = await askAdminReason(
        context,
        title: 'Suspendre ${organizer.name} ?',
        message:
            'Ses événements disparaissent de l’application, la vente de billets s’arrête et son équipe '
            'ne peut plus créer ni publier d’événement. Vous pourrez le réactiver.',
        fieldLabel: 'Motif (visible par l’organisateur)',
        confirmLabel: 'Suspendre',
        destructive: true,
      );
      if (reason != null && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminOrganizersRepositoryProvider).suspend(organizer.id, reason),
          success: 'Organisateur suspendu.',
          organizerId: organizer.id,
        );
      }
    }

    Future<void> reactivate() => runAdminAction(
      context,
      ref,
      action: (_) => ref.read(adminOrganizersRepositoryProvider).reactivate(organizer.id),
      success: 'Organisateur réactivé.',
      organizerId: organizer.id,
    );

    return AdminCard(
      title: 'Statut',
      children: [
        Text(organizer.status.label, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (suspended && organizer.suspensionReason != null)
          Text('Motif : ${organizer.suspensionReason}', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        if (suspended)
          FilledButton.icon(
            onPressed: busy ? null : reactivate,
            icon: const Icon(Icons.replay),
            label: const Text('Réactiver'),
          )
        else
          TextButton.icon(
            onPressed: busy ? null : suspend,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            icon: const Icon(Icons.block),
            label: const Text('Suspendre l’organisateur'),
          ),
      ],
    );
  }
}

/// Solde de l'organisateur, ajustement motivé, accès à ses retraits.
class _FinanceCard extends ConsumerWidget {
  const _FinanceCard({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(adminOrganizerBalanceProvider(organizer.id));
    final balance = async.value;

    Widget line(String label, int amount, {bool strong = false}) => Row(
      children: [
        Expanded(child: Text(label, style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null)),
        Text(fcfa(amount), style: strong ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : null),
      ],
    );

    return AdminCard(
      title: 'Finance',
      children: [
        if (balance != null) ...[
          line('Disponible', balance.available, strong: true),
          line('En attente', balance.pending),
          line('Retraits en cours', balance.withdrawalsInProgress),
          line('Déjà retiré', balance.withdrawn),
          if (balance.adjustments != 0) line('Ajustements', balance.adjustments),
          line('Gains nets', balance.netEarned),
        ] else if (async.hasError)
          ErrorState(
            message: async.error is ApiException ? (async.error! as ApiException).userMessage : null,
            onRetry: () => ref.invalidate(adminOrganizerBalanceProvider(organizer.id)),
          )
        else
          const LinearProgressIndicator(),
        OutlinedButton.icon(
          onPressed: () =>
              showDialog<void>(context: context, builder: (_) => _AdjustmentDialog(organizer: organizer)),
          icon: const Icon(Icons.tune),
          label: const Text('Ajustement'),
        ),
        TextButton(
          onPressed: () => context.go(Routes.adminWithdrawalsWith(organizer: organizer.id)),
          child: const Text('Ses retraits'),
        ),
      ],
    );
  }
}

/// Crédit (montant positif) ou débit (négatif) motivé, éventuellement rattaché à un événement.
class _AdjustmentDialog extends ConsumerStatefulWidget {
  const _AdjustmentDialog({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  ConsumerState<_AdjustmentDialog> createState() => _AdjustmentDialogState();
}

class _AdjustmentDialogState extends ConsumerState<_AdjustmentDialog> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  String? _eventId;
  String? _amountError;
  String? _descriptionError;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseSignedAmount(_amount.text);
    final description = _description.text.trim();
    setState(() {
      _amountError = amount == null ? 'Montant non nul : 10000 (crédit) ou -10000 (débit)' : null;
      _descriptionError = description.length < 10 ? 'Motif obligatoire (10 caractères minimum)' : null;
    });
    if (amount == null || _descriptionError != null) return;
    final ok = await confirmAdminAction(
      context,
      title: amount > 0 ? 'Créditer ${fcfa(amount)} ?' : 'Débiter ${fcfa(-amount)} ?',
      message: 'L’écriture apparaît dans l’historique de ${widget.organizer.name} et ne peut pas être supprimée '
          '(une erreur se corrige par un ajustement inverse).',
      confirmLabel: 'Enregistrer',
      destructive: amount < 0,
    );
    if (!ok || !mounted) return;
    final done = await runAdminAction(
      context,
      ref,
      action: (_) => ref
          .read(adminFinanceRepositoryProvider)
          .createAdjustment(
            organizerId: widget.organizer.id,
            amount: amount,
            description: description,
            eventId: _eventId,
          ),
      success: 'Ajustement enregistré.',
      organizerId: widget.organizer.id,
    );
    if (done && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(adminModerationProvider).busy;
    final AdminEventsQuery query = (status: null, q: null, organizerId: widget.organizer.id, offset: 0);
    final events = ref.watch(adminEventsProvider(query)).value?.items ?? const <EventBusiness>[];

    return AlertDialog(
      title: Text('Ajustement · ${widget.organizer.name}'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            TextField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: InputDecoration(
                labelText: 'Montant (FCFA)',
                helperText: 'Positif : crédit pour l’organisateur. Négatif : débit.',
                errorText: _amountError,
              ),
            ),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Motif (visible dans son historique)',
                errorText: _descriptionError,
              ),
            ),
            DropdownButtonFormField<String?>(
              initialValue: _eventId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Événement (facultatif)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Aucun : disponible tout de suite')),
                for (final event in events)
                  DropdownMenuItem(value: event.id, child: Text(event.title, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (value) => setState(() => _eventId = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: busy ? null : _save, child: const Text('Enregistrer')),
      ],
    );
  }
}