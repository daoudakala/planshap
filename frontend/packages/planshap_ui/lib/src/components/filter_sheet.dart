import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'filter_chips.dart';

/// Ouvre la feuille de filtres et renvoie le nouveau filtre si l'utilisateur valide, sinon null.
///
/// [T] est le modèle de filtres de l'app (SearchFilters, immuable). La feuille travaille sur
/// un brouillon : rien ne change à l'écran tant que l'utilisateur n'a pas validé.
///
/// ```dart
/// final applied = await showFilterSheet<SearchFilters>(
///   context: context,
///   initial: filters,
///   resetValue: SearchFilters.empty(),
///   sectionsBuilder: (context, draft, update) => [
///     FilterSection(title: 'Quand', child: ChipWrap(...)),
///   ],
/// );
/// ```
Future<T?> showFilterSheet<T>({
  required BuildContext context,
  required T initial,
  required T resetValue,
  required List<Widget> Function(BuildContext context, T draft, ValueChanged<T> update) sectionsBuilder,
  String title = 'Filtres',
  String resetLabel = 'Réinitialiser',
  String Function(T draft)? applyLabel,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FilterSheet<T>(
        initial: initial,
        resetValue: resetValue,
        sectionsBuilder: sectionsBuilder,
        title: title,
        resetLabel: resetLabel,
        applyLabel: applyLabel,
      ),
    );

class _FilterSheet<T> extends StatefulWidget {
  const _FilterSheet({
    required this.initial,
    required this.resetValue,
    required this.sectionsBuilder,
    required this.title,
    required this.resetLabel,
    this.applyLabel,
  });

  final T initial;
  final T resetValue;
  final List<Widget> Function(BuildContext context, T draft, ValueChanged<T> update) sectionsBuilder;
  final String title;
  final String resetLabel;
  final String Function(T draft)? applyLabel;

  @override
  State<_FilterSheet<T>> createState() => _FilterSheetState<T>();
}

class _FilterSheetState<T> extends State<_FilterSheet<T>> {
  late T _draft = widget.initial;

  void _update(T value) => setState(() => _draft = value);

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    final sections = widget.sectionsBuilder(context, _draft, _update);

    return Padding(
      // Remonte la feuille au-dessus du clavier (champs de prix)
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(child: Text(widget.title, style: AppTypography.headline)),
                  TextButton(
                    onPressed: () => _update(widget.resetValue),
                    style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                    child: Text(widget.resetLabel),
                  ),
                ],
              ),
            ),
            const Divider(),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
                itemBuilder: (_, index) => sections[index],
              ),
            ),
            DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.surface, boxShadow: AppShadows.bar),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(_draft),
                      child: Text(widget.applyLabel?.call(_draft) ?? 'Afficher les résultats'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloc titré d'une feuille de filtres : « Quand », « Prix », « Distance »…
class FilterSection extends StatelessWidget {
  const FilterSection({super.key, required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;

  /// Ex. bouton « Effacer » propre à la section.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.titleSmall)),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      );
}

/// Logique de sélection commune à FilterChipBar et ChipWrap.
Set<T> toggleFilterSelection<T>(Set<T> selected, T value, {required bool multiSelect}) {
  final next = {...selected};
  if (next.contains(value)) {
    next.remove(value);
  } else {
    if (!multiSelect) next.clear();
    next.add(value);
  }
  return next;
}

/// Chips sur plusieurs lignes (dans la feuille de filtres).
class ChipWrap<T> extends StatelessWidget {
  const ChipWrap({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.multiSelect = true,
  });

  final List<FilterChipItem<T>> items;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final item in items)
            AppFilterChip(
              label: item.label,
              selected: selected.contains(item.value),
              color: item.color,
              leading: item.leading,
              onTap: () => onChanged(toggleFilterSelection(selected, item.value, multiSelect: multiSelect)),
            ),
        ],
      );
}

/// Prix minimum / maximum en FCFA (entiers). Vide = pas de borne.
class PriceRangeFields extends StatefulWidget {
  const PriceRangeFields({
    super.key,
    required this.min,
    required this.max,
    required this.onChanged,
    this.minHint = 'Min',
    this.maxHint = 'Max',
  });

  final int? min;
  final int? max;
  final void Function(int? min, int? max) onChanged;
  final String minHint;
  final String maxHint;

  @override
  State<PriceRangeFields> createState() => _PriceRangeFieldsState();
}

class _PriceRangeFieldsState extends State<PriceRangeFields> {
  late final TextEditingController _min = TextEditingController(text: widget.min?.toString() ?? '');
  late final TextEditingController _max = TextEditingController(text: widget.max?.toString() ?? '');

  static int? _parse(TextEditingController controller) => int.tryParse(controller.text);

  /// Resynchronise les champs quand la valeur change de l'extérieur (« Réinitialiser »).
  static void _sync(TextEditingController controller, int? value) {
    if (_parse(controller) != value) controller.text = value?.toString() ?? '';
  }

  @override
  void didUpdateWidget(covariant PriceRangeFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_min, widget.min);
    _sync(_max, widget.max);
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _emit() => widget.onChanged(_parse(_min), _parse(_max));

  Widget _field(TextEditingController controller, String hint) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(9),
        ],
        onChanged: (_) => _emit(),
        decoration: InputDecoration(hintText: hint, suffixText: 'FCFA'),
      );

  @override
  Widget build(BuildContext context) {
    final min = widget.min;
    final max = widget.max;
    final invalid = min != null && max != null && min > max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _field(_min, widget.minHint)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text('—'),
            ),
            Expanded(child: _field(_max, widget.maxHint)),
          ],
        ),
        if (invalid) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Le prix minimum dépasse le prix maximum.',
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}