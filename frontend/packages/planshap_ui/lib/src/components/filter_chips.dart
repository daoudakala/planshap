import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Un choix dans une barre de chips. [value] : UUID de catégorie, préréglage de date…
class FilterChipItem<T> {
  const FilterChipItem({required this.value, required this.label, this.color, this.leading});

  final T value;
  final String label;

  /// Couleur de catégorie venant de l'API (AppColors.fromHex) : pastille devant le libellé.
  final Color? color;

  /// Icône optionnelle (prioritaire sur la pastille).
  final Widget? leading;
}

/// Barre horizontale de chips de filtres.
///
/// - `multiSelect: true`  : catégories, combinées en OU côté backend
/// - `multiSelect: false` : préréglages de date (un seul actif ; re-toucher le désélectionne)
/// - [allLabel] : chip « Tous » en tête, actif quand rien n'est choisi, vide la sélection
class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.multiSelect = true,
    this.allLabel,
    this.padding = AppSpacing.screenPadding,
  });

  final List<FilterChipItem<T>> items;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final bool multiSelect;
  final String? allLabel;
  final EdgeInsetsGeometry padding;

  void _toggle(T value) {
    final next = {...selected};
    if (next.contains(value)) {
      next.remove(value);
    } else {
      if (!multiSelect) next.clear();
      next.add(value);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final hasAll = allLabel != null;
    return SizedBox(
      height: AppSizes.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length + (hasAll ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (hasAll && index == 0) {
            return AppFilterChip(
              label: allLabel!,
              selected: selected.isEmpty,
              onTap: selected.isEmpty ? null : () => onChanged(<T>{}),
            );
          }
          final item = items[index - (hasAll ? 1 : 0)];
          return AppFilterChip(
            label: item.label,
            selected: selected.contains(item.value),
            color: item.color,
            leading: item.leading,
            onTap: () => _toggle(item.value),
          );
        },
      ),
    );
  }
}

/// Chip de filtre unitaire (réutilisé dans la FilterSheet).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.color,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.primary : AppColors.textPrimary;

    Widget? lead = leading;
    if (lead == null && color != null) {
      lead = Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primarySoft : AppColors.surfaceMuted,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.primary : Colors.transparent),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            height: AppSizes.chipHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + AppSpacing.xs),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (lead != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(size: AppSizes.iconSm, color: foreground),
                    child: lead,
                  ),
                  const SizedBox(width: AppSpacing.sm - 2),
                ],
                Text(label, style: AppTypography.label.copyWith(color: foreground), maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}