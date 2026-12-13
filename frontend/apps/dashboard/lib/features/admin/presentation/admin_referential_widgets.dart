import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/form_layout.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/location_fields.dart';
import '../application/admin_referentials.dart';
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// Ligne et colonne
// ---------------------------------------------------------------------------

/// Pastille d'icône du catalogue (couleur de la catégorie si fournie).
class CatalogIconChip extends StatelessWidget {
  const CatalogIconChip({super.key, required this.icon, this.color});

  final String? icon;
  final String? color;

  @override
  Widget build(BuildContext context) {
    final tint = colorFromHex(color) ?? AppColors.primary;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: tint.withValues(alpha: 0.12), borderRadius: AppRadius.mdAll),
      child: Icon(catalogIcon(icon), size: 20, color: tint),
    );
  }
}

/// Élément d'un référentiel : nom, détail, état, menu Modifier / Désactiver.
class ReferentialTile extends StatelessWidget {
  const ReferentialTile({
    super.key,
    required this.name,
    required this.active,
    required this.onEdit,
    required this.onToggleActive,
    this.subtitle,
    this.leading,
    this.badges = const [],
    this.selected = false,
    this.onTap,
  });

  final String name;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> badges;
  final bool active;
  final bool selected;

  /// Ouvre le niveau suivant (null : dernier niveau).
  final VoidCallback? onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    return Material(
      color: selected ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: onTap ?? onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, 0, AppSpacing.xs),
          child: Row(
            children: [
              if (leading != null) ...[
                Opacity(opacity: active ? 1 : 0.45, child: leading),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: active ? null : AppColors.textSecondary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                    if (badges.isNotEmpty || !active)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            ...badges,
                            if (!active) const StatusBadge(label: 'Désactivé', dense: true),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                onSelected: (value) => value == 'edit' ? onEdit() : onToggleActive(),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Modifier')),
                  PopupMenuItem(value: 'toggle', child: Text(active ? 'Désactiver' : 'Réactiver')),
                ],
              ),
              if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Colonne d'un niveau : titre, « Ajouter », liste (chargement, erreur, vide).
class ReferentialColumn<T> extends StatelessWidget {
  const ReferentialColumn({
    super.key,
    required this.title,
    required this.async,
    required this.tileBuilder,
    required this.onAdd,
    required this.onRetry,
    this.emptyMessage = 'Aucun élément pour l’instant.',
    this.placeholder,
  });

  final String title;

  /// Null : le niveau parent n'est pas choisi (affiche `placeholder`).
  final AsyncValue<List<T>>? async;
  final Widget Function(T item) tileBuilder;
  final VoidCallback? onAdd;
  final VoidCallback onRetry;
  final String emptyMessage;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final value = async;
    final items = value?.value;

    final Widget body;
    if (value == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(placeholder ?? '', textAlign: TextAlign.center, style: muted),
        ),
      );
    } else if (items == null && value.hasError) {
      final error = value.error;
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Text(error is ApiException ? error.userMessage : 'Chargement impossible.', style: muted),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      );
    } else if (items == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (items.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(emptyMessage, textAlign: TextAlign.center, style: muted),
        ),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2),
        itemBuilder: (_, index) => tileBuilder(items[index]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, 0, AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  items == null ? title : '$title · ${items.length}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (onAdd != null)
                TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, size: 18), label: const Text('Ajouter')),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Activation
// ---------------------------------------------------------------------------

/// Désactive (avec confirmation) ou réactive un élément, puis relit les référentiels.
Future<void> toggleReferentialActive(
  BuildContext context,
  WidgetRef ref, {
  required ReferentialKind kind,
  required String id,
  required String name,
  required bool active,
}) async {
  if (active) {
    final ok = await confirmAdminAction(
      context,
      title: 'Désactiver « $name » ?',
      message:
          'Il disparaît des listes publiques et des formulaires. Les lieux, événements et comptes '
          'qui l’utilisent déjà ne changent pas. Vous pourrez le réactiver.',
      confirmLabel: 'Désactiver',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
  }
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(adminReferentialsRepositoryProvider).setActive(kind, id, !active);
    refreshReferentials(ref);
    messenger.showSnackBar(SnackBar(content: Text(active ? '« $name » désactivé.' : '« $name » réactivé.')));
  } on ApiException catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(error.userMessage)));
  }
}

// ---------------------------------------------------------------------------
// Dialogue de saisie commun
// ---------------------------------------------------------------------------

/// Champs proposés selon le niveau.
enum IconMode { none, required, optional }

/// Valeurs du formulaire (une partie seulement sert selon le niveau).
class ReferentialValues {
  const ReferentialValues({
    this.name = '',
    this.sortOrder = 0,
    this.coordinates,
    this.icon,
    this.color,
    this.description,
    this.showOnHome = true,
    this.coverUrl,
    this.isFeatured = false,
    this.categoryId,
    this.eventCategoryId,
  });

  final String name;
  final int sortOrder;
  final Coordinates? coordinates;
  final String? icon;
  final String? color;
  final String? description;
  final bool showOnHome;
  final String? coverUrl;
  final bool isFeatured;
  final String? categoryId;
  final String? eventCategoryId;
}

/// Lien d'un centre d'intérêt : catégories proposées.
typedef InterestLinks = ({List<CategoryAdmin> categories, List<EventCategoryAdmin> eventCategories});

/// Ouvre le dialogue ; `save` appelle le backend (ses refus restent dans le dialogue).
/// Renvoie true si l'enregistrement a réussi (les référentiels sont alors relus).
Future<bool> showReferentialEditor(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required ReferentialValues initial,
  required Future<void> Function(ReferentialValues values) save,
  String? note,
  bool gps = false,
  IconMode icon = IconMode.none,
  bool color = false,
  bool description = false,
  bool showOnHome = false,
  bool city = false,
  InterestLinks? links,
}) async {
  final saved =
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _ReferentialDialog(
          title: title,
          initial: initial,
          save: save,
          note: note,
          gps: gps,
          iconMode: icon,
          color: color,
          description: description,
          showOnHome: showOnHome,
          city: city,
          links: links,
        ),
      ) ??
      false;
  if (saved) {
    refreshReferentials(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enregistré.')));
    }
  }
  return saved;
}

class _ReferentialDialog extends StatefulWidget {
  const _ReferentialDialog({
    required this.title,
    required this.initial,
    required this.save,
    required this.note,
    required this.gps,
    required this.iconMode,
    required this.color,
    required this.description,
    required this.showOnHome,
    required this.city,
    required this.links,
  });

  final String title;
  final ReferentialValues initial;
  final Future<void> Function(ReferentialValues values) save;
  final String? note;
  final bool gps;
  final IconMode iconMode;
  final bool color;
  final bool description;
  final bool showOnHome;
  final bool city;
  final InterestLinks? links;

  @override
  State<_ReferentialDialog> createState() => _ReferentialDialogState();
}

class _ReferentialDialogState extends State<_ReferentialDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _order = TextEditingController(text: '${widget.initial.sortOrder}');
  late final _description = TextEditingController(text: widget.initial.description ?? '');
  late final _latitude = TextEditingController(text: widget.initial.coordinates?.latitude.toString() ?? '');
  late final _longitude = TextEditingController(text: widget.initial.coordinates?.longitude.toString() ?? '');
  late final _color = TextEditingController(text: widget.initial.color ?? referentialColors.first);
  late String? _icon = widget.initial.icon;
  late bool _showOnHome = widget.initial.showOnHome;
  late String? _coverUrl = widget.initial.coverUrl;
  late bool _featured = widget.initial.isFeatured;

  /// Lien d'un centre d'intérêt :` « c:<id> », « e:<id> »` ou null.
  late String? _link = widget.initial.categoryId != null
      ? 'c:${widget.initial.categoryId}'
      : widget.initial.eventCategoryId != null
      ? 'e:${widget.initial.eventCategoryId}'
      : null;

  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final controller in [_name, _order, _description, _latitude, _longitude, _color]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final iconMissing = widget.iconMode == IconMode.required && (_icon == null || _icon!.isEmpty);
    if (!_form.currentState!.validate() || iconMissing) {
      if (iconMissing) setState(() => _error = 'Choisissez une icône.');
      return;
    }
    final link = _link;
    final values = ReferentialValues(
      name: _name.text.trim(),
      sortOrder: parseSortOrder(_order.text) ?? 0,
      coordinates: widget.gps ? coordinatesFromFields(_latitude.text, _longitude.text) : null,
      icon: _icon,
      color: widget.color ? _color.text.trim().toUpperCase() : null,
      description: _description.text,
      showOnHome: _showOnHome,
      coverUrl: _coverUrl,
      isFeatured: _featured,
      categoryId: link != null && link.startsWith('c:') ? link.substring(2) : null,
      eventCategoryId: link != null && link.startsWith('e:') ? link.substring(2) : null,
    );
    setState(() {
      _busy = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await widget.save(values);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _fieldErrors = error.fieldErrors;
        _error = error.code == 'validation_error' && error.fieldErrors.isNotEmpty
            ? 'Vérifiez les champs signalés.'
            : error.userMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final links = widget.links;

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                if (widget.note != null) Text(widget.note!, style: muted),
                FieldRow(
                  children: [
                    TextFormField(
                      controller: _name,
                      autofocus: true,
                      decoration: InputDecoration(labelText: 'Nom', errorText: _fieldErrors['name']),
                      validator: (value) => (value ?? '').trim().length < 2 ? 'Au moins 2 caractères' : null,
                    ),
                    TextFormField(
                      controller: _order,
                      decoration: InputDecoration(
                        labelText: 'Ordre d’affichage',
                        helperText: 'Plus petit = plus haut',
                        errorText: _fieldErrors['sort_order'],
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => parseSortOrder(value ?? '') == null ? 'Nombre entier positif' : null,
                    ),
                  ],
                ),
                if (widget.iconMode != IconMode.none)
                  IconKeyPicker(
                    value: _icon,
                    optional: widget.iconMode == IconMode.optional,
                    tint: widget.color ? colorFromHex(_color.text) : null,
                    errorText: _fieldErrors['icon'],
                    onChanged: (value) => setState(() => _icon = value),
                  ),
                if (widget.color)
                  ColorKeyField(
                    controller: _color,
                    errorText: _fieldErrors['color'],
                    onChanged: () => setState(() {}),
                  ),
                if (widget.description || widget.city)
                  TextFormField(
                    controller: _description,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: 'Description', errorText: _fieldErrors['description']),
                  ),
                if (widget.showOnHome)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _showOnHome,
                    onChanged: (value) => setState(() => _showOnHome = value),
                    title: const Text('Afficher sur l’accueil'),
                    subtitle: const Text('Pastille de la catégorie sur l’accueil de l’app'),
                  ),
                if (links != null)
                  DropdownButtonFormField<String?>(
                    initialValue: _link,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Lié à',
                      helperText: 'Oriente les suggestions de l’accueil',
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Aucune catégorie')),
                      for (final category in links.categories)
                        DropdownMenuItem(value: 'c:${category.id}', child: Text('Lieux · ${category.name}')),
                      for (final category in links.eventCategories)
                        DropdownMenuItem(value: 'e:${category.id}', child: Text('Événements · ${category.name}')),
                    ],
                    onChanged: (value) => setState(() => _link = value),
                  ),
                if (widget.city) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _featured,
                    onChanged: (value) => setState(() => _featured = value),
                    title: const Text('À la une'),
                    subtitle: const Text('Section « Découvrez la Côte d’Ivoire » de l’accueil'),
                  ),
                  ImageUploadField(
                    label: 'Couverture',
                    purpose: MediaPurpose.destinationCover,
                    url: _coverUrl,
                    previewWidth: 320,
                    onChanged: (url) => setState(() => _coverUrl = url),
                  ),
                ],
                if (widget.gps) GpsFields(latitude: _latitude, longitude: _longitude, title: 'Position (facultative)'),
                if (_error != null)
                  Text(_error!, style: text.bodySmall?.copyWith(color: AppColors.error)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: const Text('Annuler')),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: BusyLabel(busy: _busy, label: 'Enregistrer'),
        ),
      ],
    );
  }
}

/// Choix d'une clé d'icône parmi celles que l'app sait afficher (clé inconnue conservée telle quelle).
class IconKeyPicker extends StatelessWidget {
  const IconKeyPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.optional = false,
    this.tint,
    this.errorText,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool optional;
  final Color? tint;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final current = value;
    final color = tint ?? AppColors.primary;
    final keys = [
      if (current != null && current.isNotEmpty && !isKnownCatalogIcon(current)) current,
      ...referentialIconKeys,
    ];

    Widget tile({required String? key, required Widget child, required String tooltip}) {
      final selected = key == current || (key == null && (current == null || current.isEmpty));
      return Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: () => onChanged(key),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : null,
              border: Border.all(color: selected ? color : AppColors.divider, width: selected ? 2 : 1),
              borderRadius: AppRadius.mdAll,
            ),
            child: child,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          current == null || current.isEmpty ? 'Icône' : 'Icône · $current',
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            if (optional)
              tile(key: null, tooltip: 'Aucune', child: const Icon(Icons.block, color: AppColors.textSecondary)),
            for (final key in keys)
              tile(
                key: key,
                tooltip: isKnownCatalogIcon(key) ? key : '$key (inconnue de l’app)',
                child: Icon(catalogIcon(key), color: key == current ? color : AppColors.textSecondary),
              ),
          ],
        ),
        if (errorText != null) Text(errorText!, style: text.bodySmall?.copyWith(color: AppColors.error)),
      ],
    );
  }
}

/// Couleur : teintes proposées ou saisie #RRGGBB, avec aperçu.
class ColorKeyField extends StatelessWidget {
  const ColorKeyField({super.key, required this.controller, required this.onChanged, this.errorText});

  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final current = controller.text.trim().toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final hex in referentialColors)
              Tooltip(
                message: hex,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    controller.text = hex;
                    onChanged();
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colorFromHex(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: hex == current ? AppColors.textPrimary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Couleur',
            hintText: '#D75639',
            errorText: errorText,
            prefixIcon: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: CircleAvatar(radius: 10, backgroundColor: colorFromHex(controller.text) ?? AppColors.divider),
            ),
          ),
          onChanged: (_) => onChanged(),
          validator: (value) => isHexColor(value ?? '') ? null : 'Format #RRGGBB (ex. #D75639)',
        ),
      ],
    );
  }
}