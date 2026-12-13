import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../application/admin_moderation.dart';

// ---------------------------------------------------------------------------
// Dialogues
// ---------------------------------------------------------------------------

/// Confirmation simple ; `destructive` : bouton rouge.
Future<bool> confirmAdminAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(width: 460, child: Text(message)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Retour')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.error) : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;

/// Motif obligatoire (au moins 5 caractères, comme le backend) ; null si abandon.
Future<String?> askAdminReason(
  BuildContext context, {
  required String title,
  required String message,
  required String fieldLabel,
  required String confirmLabel,
  bool destructive = false,
}) => showDialog<String>(
  context: context,
  builder: (_) => _ReasonDialog(
    title: title,
    message: message,
    fieldLabel: fieldLabel,
    confirmLabel: confirmLabel,
    destructive: destructive,
  ),
);

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.message,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String fieldLabel;
  final String confirmLabel;
  final bool destructive;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _confirm() {
    final reason = _reason.text.trim();
    if (reason.length < 5) {
      setState(() => _error = 'Au moins 5 caractères');
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _reason,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            maxLength: 1000,
            decoration: InputDecoration(labelText: widget.fieldLabel, errorText: _error),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Retour')),
      FilledButton(
        onPressed: _confirm,
        style: widget.destructive ? FilledButton.styleFrom(backgroundColor: AppColors.error) : null,
        child: Text(widget.confirmLabel),
      ),
    ],
  );
}

/// Fin de mise à la une : choisie au calendrier (jusqu'à la fin de ce jour, heure d'Abidjan).
Future<DateTime?> askFeaturedUntil(BuildContext context, {DateTime? current}) async {
  final today = DateTime.now().toUtc();
  final first = DateTime.utc(today.year, today.month, today.day);
  final initial = current != null && current.isAfter(first) ? current : first.add(const Duration(days: 7));
  final day = await showDatePicker(
    context: context,
    helpText: 'À la une jusqu’au',
    initialDate: initial,
    firstDate: first,
    lastDate: first.add(const Duration(days: 365)),
  );
  return day == null ? null : featuredUntilOf(day);
}

/// Fin de journée (23 h 59, Abidjan = UTC) du jour choisi.
DateTime featuredUntilOf(DateTime day) => DateTime.utc(day.year, day.month, day.day, 23, 59);

// ---------------------------------------------------------------------------
// Exécution d'une action
// ---------------------------------------------------------------------------

/// Lance une action de modération, puis affiche le succès ou le refus du backend.
Future<bool> runAdminAction(
  BuildContext context,
  WidgetRef ref, {
  required Future<Object?> Function(AdminModerationRepository repository) action,
  required String success,
  String? eventId,
  String? spaceId,
  String? organizerId,
  String? userId,
  bool finance = false,
  bool content = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(adminModerationProvider.notifier);
  final done = await controller.run(
    action,
    eventId: eventId,
    spaceId: spaceId,
    organizerId: organizerId,
    userId: userId,
    finance: finance,
    content: content,
  );
  final state = ref.read(adminModerationProvider);
  messenger.showSnackBar(SnackBar(content: Text(done ? success : state.message ?? 'Action impossible.')));
  return done;
}

// ---------------------------------------------------------------------------
// Éléments d'écran
// ---------------------------------------------------------------------------

/// Champ de recherche d'une file (validé par Entrée ou la loupe ; croix pour effacer).
class AdminSearchField extends StatefulWidget {
  const AdminSearchField({super.key, required this.initial, required this.hint, required this.onSearch});

  final String? initial;
  final String hint;
  final ValueChanged<String?> onSearch;

  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

class _AdminSearchFieldState extends State<AdminSearchField> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void didUpdateWidget(AdminSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Adresse modifiée ailleurs (retour, lien) : le champ suit
    if (oldWidget.initial != widget.initial && (widget.initial ?? '') != _controller.text.trim()) {
      _controller.text = widget.initial ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    widget.onSearch(value.isEmpty ? null : value);
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textInputAction: TextInputAction.search,
    onSubmitted: (_) => _submit(),
    decoration: InputDecoration(
      labelText: 'Rechercher',
      hintText: widget.hint,
      prefixIcon: IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: _submit),
      suffixIcon: (widget.initial ?? '').isEmpty
          ? null
          : IconButton(
              tooltip: 'Effacer',
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                widget.onSearch(null);
              },
            ),
    ),
  );
}

/// Ligne d'information de la fiche de contrôle : libellé à gauche, valeur à droite.
class AdminInfoLine extends StatelessWidget {
  const AdminInfoLine({super.key, required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shown = (value == null || value!.trim().isEmpty) ? '—' : value!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(child: SelectableText(shown, style: text.bodyMedium)),
        ],
      ),
    );
  }
}

/// Carte bordée d'une fiche de contrôle.
class AdminCard extends StatelessWidget {
  const AdminCard({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
              ?trailing,
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Mise en page d'une fiche de contrôle : aperçu à gauche, actions à droite (empilés sous 1000 px).
class AdminReviewLayout extends StatelessWidget {
  const AdminReviewLayout({super.key, required this.preview, required this.actions});

  final List<Widget> preview;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1000;
      final previewColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: preview,
      );
      final actionColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: actions,
      );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  Expanded(child: previewColumn),
                  SizedBox(width: 340, child: actionColumn),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [actionColumn, previewColumn],
              ),
      );
    },
  );
}

/// Bloc d'actions : statut, explication, champs manquants, boutons empilés.
class AdminActionsCard extends ConsumerWidget {
  const AdminActionsCard({
    super.key,
    required this.statusLabel,
    required this.explanation,
    required this.buttons,
    this.lines = const [],
  });

  final String statusLabel;
  final String explanation;
  final List<String> lines;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(adminModerationProvider);
    final missing = state.missing;

    return AdminCard(
      title: 'Décision',
      children: [
        Text(statusLabel, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (explanation.isNotEmpty) Text(explanation, style: text.bodyMedium),
        for (final line in lines) Text(line, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        if (missing.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: AppRadius.mdAll,
            ),
            child: Text(
              'Publication impossible, il manque : ${missing.join(', ')}. '
              'Refusez la fiche en indiquant ces points.',
              style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ),
        if (buttons.isEmpty)
          Text('Aucune action possible dans ce statut.', style: text.bodySmall?.copyWith(color: AppColors.textSecondary))
        else
          ...buttons,
        if (state.busy) const LinearProgressIndicator(),
      ],
    );
  }
}