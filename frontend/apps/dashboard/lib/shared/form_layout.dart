import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_ui/planshap_ui.dart';

/// Largeur maximale d'un formulaire de l'espace pro.
const formMaxWidth = 880.0;

/// Bloc titré d'un formulaire en sections.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (subtitle != null) Text(subtitle!, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.md), children[i]],
        ],
      ),
    );
  }
}

/// Champs côte à côte sur écran large, empilés sur écran étroit.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 560) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              children[i],
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            Expanded(child: children[i]),
          ],
        ],
      );
    },
  );
}

/// Liste déroulante alimentée par un référentiel chargé (catégories, villes, mes lieux…).
class AsyncDropdown<T> extends StatelessWidget {
  const AsyncDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.id,
    required this.text,
    required this.onChanged,
    this.noneLabel,
    this.errorText,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final AsyncValue<List<T>> items;
  final String Function(T item) id;
  final String Function(T item) text;
  final ValueChanged<String?> onChanged;

  /// Option « aucun » (null) ; absente si le champ est obligatoire.
  final String? noneLabel;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final list = items.value;
    if (list == null) {
      return InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: items.hasError ? 'Liste indisponible' : null),
        child: items.hasError ? const SizedBox.shrink() : const LinearProgressIndicator(),
      );
    }
    final known = value != null && list.any((item) => id(item) == value);
    return DropdownButtonFormField<String>(
      // Nouvelle clé quand la valeur ou la liste change (initialValue n'est lu qu'à la création)
      key: ValueKey('$label|$value|${list.length}'),
      initialValue: known ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, errorText: errorText),
      validator: validator,
      items: [
        if (noneLabel != null) DropdownMenuItem<String>(value: null, child: Text(noneLabel!)),
        for (final item in list)
          DropdownMenuItem<String>(
            value: id(item),
            child: Text(text(item), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }
}

/// Bandeau de statut en tête de formulaire (titre, explication, lignes d'information).
/// `alert` : couleurs d'erreur (refus, suspension, champs manquants).
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.title,
    required this.description,
    this.alert = false,
    this.lines = const [],
    this.viewCount,
  });

  final String title;
  final String description;
  final bool alert;

  /// Lignes en gras sous l'explication (motif, champs à compléter…).
  final List<String> lines;
  final int? viewCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final foreground = alert ? scheme.onErrorContainer : null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: alert ? scheme.errorContainer : AppColors.primarySoft,
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: foreground),
                ),
              ),
              if (viewCount != null) ...[
                Icon(Icons.visibility_outlined, size: AppSizes.iconMd, color: foreground ?? AppColors.textSecondary),
                const SizedBox(width: AppSpacing.xs),
                Text('$viewCount vues', style: text.bodySmall?.copyWith(color: foreground)),
              ],
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(description, style: text.bodyMedium?.copyWith(color: foreground)),
          ],
          for (final line in lines) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              line,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: foreground),
            ),
          ],
        ],
      ),
    );
  }
}

/// Barre fixe en bas d'un formulaire : message d'erreur général à gauche, boutons à droite.
class SaveBar extends StatelessWidget {
  const SaveBar({super.key, required this.message, required this.actions});

  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: message == null
                      ? const SizedBox.shrink()
                      : Text(message!, style: TextStyle(color: scheme.error)),
                ),
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  actions[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Contenu d'un bouton pendant un envoi.
class BusyLabel extends StatelessWidget {
  const BusyLabel({super.key, required this.busy, required this.label});

  final bool busy;
  final String label;

  @override
  Widget build(BuildContext context) =>
      busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(label);
}
