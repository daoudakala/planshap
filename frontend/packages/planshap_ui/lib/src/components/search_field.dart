import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// Champ de recherche PLAN SHAP, avec bouton « Filtres » optionnel.
///
/// Aucun debounce ici : chaque frappe remonte via [onChanged], c'est le
/// FilterController de l'écran qui temporise (AppDurations.debounce).
/// Avec `readOnly: true` + [onTap], il sert de raccourci vers l'écran de recherche (accueil).
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = 'Rechercher un lieu, un événement…',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.onFilterTap,
    this.activeFilterCount = 0,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;

  /// Affiche le bouton « Filtres » à droite (ouvre la FilterSheet).
  final VoidCallback? onFilterTap;

  /// Nombre de filtres actifs, affiché en pastille sur le bouton.
  final int activeFilterCount;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  TextEditingController? _ownController;

  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onTextChanged);
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownController?.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final showClear = !widget.readOnly && _controller.text.isNotEmpty;

    final field = TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      style: AppTypography.body,
      decoration: InputDecoration(
        hintText: widget.hintText,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Icon(Icons.search, size: AppSizes.iconMd),
        suffixIcon: showClear
            ? IconButton(
                tooltip: 'Effacer',
                icon: const Icon(Icons.close, size: AppSizes.iconMd),
                onPressed: _clear,
              )
            : null,
      ),
    );

    if (widget.onFilterTap == null) return field;

    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: AppSpacing.sm),
        _FilterButton(count: widget.activeFilterCount, onTap: widget.onFilterTap!),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Semantics(
      button: true,
      label: active ? 'Filtres, $count actifs' : 'Filtres',
      child: Material(
        color: active ? AppColors.primarySoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: active ? AppColors.primary : AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          child: SizedBox.square(
            dimension: AppSizes.inputHeight,
            child: Center(
              child: Badge(
                isLabelVisible: active,
                label: Text('$count'),
                backgroundColor: AppColors.primary,
                textColor: AppColors.onPrimary,
                child: Icon(
                  Icons.tune,
                  size: AppSizes.iconLg,
                  color: active ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}