import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/system_screens.dart';
import '../application/announcement_editor.dart';
import 'announcements_screen.dart';

/// /announcements/new (?space=…) et /announcements/:announcementId.
class AnnouncementEditPage extends ConsumerWidget {
  const AnnouncementEditPage({super.key, this.announcementId, this.initialSpaceId});

  final String? announcementId;

  /// Lieu présélectionné (création depuis la fiche d'un lieu ou une liste filtrée).
  final String? initialSpaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = announcementId;
    if (id == null) return AnnouncementEditor(announcement: null, initialSpaceId: initialSpaceId);

    final async = ref.watch(myAnnouncementProvider(id));
    final announcement = async.value;
    if (announcement != null) {
      return AnnouncementEditor(key: ValueKey(announcement.id), announcement: announcement);
    }

    if (async.hasError) {
      final error = async.error;
      final missing = error is ApiException && (error.isNotFound || error.isForbidden);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Annonce'),
          Expanded(
            child: missing
                ? EmptyState(
                    icon: Icons.campaign_outlined,
                    title: 'Annonce introuvable',
                    message: 'Cette annonce n’existe pas ou concerne un lieu que vous ne gérez pas.',
                    actionLabel: 'Annonces',
                    onAction: () => context.go(Routes.announcements),
                  )
                : ErrorState(
                    message: error is ApiException ? error.userMessage : null,
                    onRetry: () => ref.invalidate(myAnnouncementProvider(id)),
                  ),
          ),
        ],
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Formulaire d'une annonce, en sections, avec barre d'actions fixe.
class AnnouncementEditor extends ConsumerStatefulWidget {
  const AnnouncementEditor({super.key, required this.announcement, this.initialSpaceId});

  /// null = nouvelle annonce.
  final AnnouncementBusiness? announcement;
  final String? initialSpaceId;

  @override
  ConsumerState<AnnouncementEditor> createState() => _AnnouncementEditorState();
}

class _AnnouncementEditorState extends ConsumerState<AnnouncementEditor> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();

  String? _spaceId;
  AnnouncementType? _type;
  late DateTime _start;
  late DateTime _end;
  bool _isFree = false;
  Set<String> _categoryIds = {};
  String? _imageUrl;

  AnnouncementBusiness? get _announcement => widget.announcement;

  bool get _editable => _announcement?.status.isEditable ?? true;

  @override
  void initState() {
    super.initState();
    final announcement = _announcement;
    if (announcement == null) {
      final period = defaultAnnouncementPeriod(DateTime.now());
      _spaceId = widget.initialSpaceId;
      _start = period.start;
      _end = period.end;
      return;
    }
    final input = AnnouncementInput.fromBusiness(announcement);
    _spaceId = input.spaceId;
    _title.text = input.title;
    _description.text = input.description ?? '';
    _type = input.type == AnnouncementType.unknown ? null : input.type;
    _start = input.startsAt.toUtc();
    _end = input.endsAt.toUtc();
    _isFree = input.isFree;
    _price.text = input.priceFrom?.toString() ?? '';
    _categoryIds = {...input.eventCategoryIds};
    _imageUrl = input.imageUrl;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  AnnouncementInput _input() => AnnouncementInput(
    spaceId: _spaceId!,
    title: _title.text,
    type: _type!,
    startsAt: _start,
    endsAt: _end,
    description: _description.text,
    imageUrl: _imageUrl,
    isFree: _isFree,
    priceFrom: _isFree ? null : int.tryParse(_price.text.trim()),
    eventCategoryIds: _categoryIds.toList(),
  );

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _create({required bool publish}) async {
    if (!_formKey.currentState!.validate()) return;
    final created = await ref.read(announcementEditorProvider.notifier).create(_input(), publish: publish);
    if (created == null || !mounted) return;
    _snack(publish ? 'Annonce publiée.' : 'Brouillon enregistré.');
    context.go(Routes.announcement(created.id));
  }

  Future<void> _update({bool publish = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(announcementEditorProvider.notifier);
    final id = _announcement!.id;
    final saved = publish ? await controller.updateAndPublish(id, _input()) : await controller.update(id, _input());
    if (saved != null && mounted) _snack(publish ? 'Annonce publiée.' : 'Modifications enregistrées.');
  }

  Future<DateTime?> _pickDate(DateTime current) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 2, 12, 31);
    var initial = DateTime(current.year, current.month, current.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
    return picked == null ? null : withDate(current, picked);
  }

  Future<DateTime?> _pickTime(DateTime current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    return picked == null ? null : withTime(current, picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(announcementEditorProvider);
    final controller = ref.read(announcementEditorProvider.notifier);
    final announcement = _announcement;
    final text = Theme.of(context).textTheme;

    InputDecoration decoration(String label, {String? field, String? hint, String? helper}) => InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: field == null ? null : editor.fieldError(field),
    );

    void cleared(String field) => controller.clearFieldError(field);

    final status = announcement?.status;
    final bannerLines = [
      if (announcement?.removedReason case final reason?) 'Motif : $reason',
      if (announcement != null && announcement.summary.isPast)
        'Date de fin passée : l’annonce n’apparaît plus dans les listes.',
      if (editor.missing.isNotEmpty) 'Pour publier, il manque : ${editor.missing.join(', ')}.',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: announcement?.title ?? 'Nouvelle annonce',
          subtitle: announcement == null
              ? 'Publiée sans validation préalable : elle doit avoir une image et un lieu publié.'
              : announcement.summary.space.name,
          actions: [
            TextButton.icon(
              onPressed: () => context.go(Routes.announcements),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Annonces'),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: formMaxWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (announcement != null)
                        StatusBanner(
                          title: announcement.status.label,
                          description: announcement.status.description,
                          viewCount: announcement.viewCount,
                          alert: announcement.status == AnnouncementStatus.removed || editor.missing.isNotEmpty,
                          lines: bannerLines,
                        )
                      else if (editor.missing.isNotEmpty)
                        StatusBanner(title: 'Publication impossible', description: '', alert: true, lines: bannerLines),

                      // Annonce retirée par la modération : lecture seule
                      AbsorbPointer(
                        absorbing: !_editable,
                        child: Opacity(
                          opacity: _editable ? 1 : 0.6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FormSection(
                                title: 'Annonce',
                                children: [
                                  if (announcement == null)
                                    AsyncDropdown<SpaceBusiness>(
                                      label: 'Lieu',
                                      value: _spaceId,
                                      items: ref.watch(mySpacesProvider).whenData((page) => page.items),
                                      id: (space) => space.id,
                                      text: (space) => '${space.name} · ${space.status.label}',
                                      errorText: editor.fieldError('space_id'),
                                      validator: (value) => value == null ? 'Choisissez un lieu' : null,
                                      onChanged: (value) => setState(() {
                                        _spaceId = value;
                                        cleared('space_id');
                                      }),
                                    )
                                  else
                                    InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Lieu',
                                        helperText: 'Le lieu ne change pas après la création.',
                                      ),
                                      child: Text(announcement.summary.space.name),
                                    ),
                                  FieldRow(
                                    children: [
                                      TextFormField(
                                        controller: _title,
                                        maxLength: 150,
                                        decoration: decoration('Titre', field: 'title'),
                                        onChanged: (_) => cleared('title'),
                                        validator: (value) =>
                                            (value == null || value.trim().length < 3) ? 'Au moins 3 caractères' : null,
                                      ),
                                      DropdownButtonFormField<AnnouncementType>(
                                        initialValue: _type,
                                        isExpanded: true,
                                        decoration: decoration('Type', field: 'type'),
                                        items: [
                                          for (final type in AnnouncementType.values)
                                            if (type != AnnouncementType.unknown)
                                              DropdownMenuItem(value: type, child: Text(type.label)),
                                        ],
                                        validator: (value) => value == null ? 'Choisissez un type' : null,
                                        onChanged: (value) => setState(() => _type = value),
                                      ),
                                    ],
                                  ),
                                  TextFormField(
                                    controller: _description,
                                    minLines: 3,
                                    maxLines: 8,
                                    maxLength: 5000,
                                    decoration: decoration('Description', field: 'description'),
                                    onChanged: (_) => cleared('description'),
                                  ),
                                ],
                              ),
                              FormSection(
                                title: 'Période',
                                subtitle: 'Heure d’Abidjan. L’annonce disparaît des listes après sa fin.',
                                children: [
                                  FieldRow(
                                    children: [
                                      _DateTimeField(
                                        label: 'Début',
                                        value: _start,
                                        errorText: editor.fieldError('starts_at'),
                                        onPickDate: () async {
                                          final value = await _pickDate(_start);
                                          if (value != null) setState(() => _start = value);
                                        },
                                        onPickTime: () async {
                                          final value = await _pickTime(_start);
                                          if (value != null) setState(() => _start = value);
                                        },
                                      ),
                                      _DateTimeField(
                                        label: 'Fin',
                                        value: _end,
                                        errorText: editor.fieldError('ends_at'),
                                        onPickDate: () async {
                                          final value = await _pickDate(_end);
                                          if (value != null) setState(() => _end = value);
                                        },
                                        onPickTime: () async {
                                          final value = await _pickTime(_end);
                                          if (value != null) setState(() => _end = value);
                                        },
                                      ),
                                    ],
                                  ),
                                  Text(formatPeriod(_start, _end), style: text.bodyMedium),
                                ],
                              ),
                              FormSection(
                                title: 'Prix',
                                children: [
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Gratuit'),
                                    value: _isFree,
                                    onChanged: (value) => setState(() {
                                      _isFree = value;
                                      cleared('price_from');
                                    }),
                                  ),
                                  if (!_isFree)
                                    TextFormField(
                                      controller: _price,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                      decoration: decoration(
                                        'À partir de (FCFA, facultatif)',
                                        field: 'price_from',
                                        hint: 'ex. 2000',
                                      ),
                                      onChanged: (_) => cleared('price_from'),
                                    ),
                                ],
                              ),
                              FormSection(
                                title: 'Catégories',
                                subtitle: 'Aident les visiteurs à trouver votre annonce dans Explorer.',
                                children: [
                                  ref
                                      .watch(eventCategoriesProvider)
                                      .when(
                                        loading: () => const LinearProgressIndicator(),
                                        error: (_, _) => const Text('Catégories indisponibles pour le moment.'),
                                        data: (categories) => Wrap(
                                          spacing: AppSpacing.sm,
                                          runSpacing: AppSpacing.sm,
                                          children: [
                                            for (final category in categories)
                                              FilterChip(
                                                label: Text(category.name),
                                                selected: _categoryIds.contains(category.id),
                                                onSelected: (selected) => setState(() {
                                                  _categoryIds = {..._categoryIds};
                                                  selected
                                                      ? _categoryIds.add(category.id)
                                                      : _categoryIds.remove(category.id);
                                                }),
                                              ),
                                          ],
                                        ),
                                      ),
                                ],
                              ),
                              FormSection(
                                title: 'Image',
                                children: [
                                  ImageUploadField(
                                    label: 'Visuel de l’annonce',
                                    helper: 'Exigé pour publier. Format paysage conseillé.',
                                    purpose: MediaPurpose.announcementImage,
                                    url: _imageUrl,
                                    errorText: editor.fieldError('image_url'),
                                    onChanged: (url) => setState(() => _imageUrl = url),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SaveBar(
          message: editor.message,
          actions: [
            if (announcement == null) ...[
              OutlinedButton(
                onPressed: editor.busy ? null : () => _create(publish: false),
                child: const Text('Enregistrer le brouillon'),
              ),
              FilledButton(
                onPressed: editor.busy ? null : () => _create(publish: true),
                child: BusyLabel(busy: editor.busy, label: 'Publier'),
              ),
            ] else if (status != null && status.canPublish) ...[
              OutlinedButton(onPressed: editor.busy ? null : _update, child: const Text('Enregistrer')),
              FilledButton(
                onPressed: editor.busy ? null : () => _update(publish: true),
                child: BusyLabel(busy: editor.busy, label: 'Publier'),
              ),
            ] else if (status != null && status.canWithdraw) ...[
              OutlinedButton(
                onPressed: editor.busy
                    ? null
                    : () => runAnnouncementAction(context, ref, announcement, publish: false),
                child: const Text('Retirer'),
              ),
              FilledButton(
                onPressed: editor.busy ? null : _update,
                child: BusyLabel(busy: editor.busy, label: 'Enregistrer'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Date et heure d'Abidjan, choisies séparément.
class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onPickDate,
    required this.onPickTime,
    this.errorText,
  });

  final String label;
  final DateTime value;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final String? errorText;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label, errorText: errorText),
    child: Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        OutlinedButton.icon(
          onPressed: onPickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(formatDate(value)),
        ),
        OutlinedButton.icon(
          onPressed: onPickTime,
          icon: const Icon(Icons.schedule, size: 18),
          label: Text(formatHour(value)),
        ),
      ],
    ),
  );
}
