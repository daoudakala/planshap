import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/date_time_field.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/location_fields.dart';
import '../../../shared/system_screens.dart';
import '../../../shared/unsaved_changes.dart';
import '../../../shared/video_upload_field.dart';
import '../application/event_editor.dart';
import 'event_page.dart';
import 'space_venue_picker.dart';

/// /o/:orgId/events/new (eventId null) et /o/:orgId/events/:eventId (onglet « Fiche »).
class EventEditPage extends StatelessWidget {
  const EventEditPage({super.key, required this.organizerId, this.eventId});

  final String organizerId;
  final String? eventId;

  @override
  Widget build(BuildContext context) {
    final id = eventId;
    if (id == null) return EventEditor(organizerId: organizerId, event: null);
    return EventLoader(
      organizerId: organizerId,
      eventId: id,
      builder: (context, event) => EventEditor(key: ValueKey(event.id), organizerId: organizerId, event: event),
    );
  }
}

enum _VenueMode { space, free }

/// Formulaire d'un événement, en sections, avec barre d'actions fixe.
class EventEditor extends ConsumerStatefulWidget {
  const EventEditor({super.key, required this.organizerId, required this.event});

  final String organizerId;

  /// null = création d'un brouillon.
  final EventBusiness? event;

  @override
  ConsumerState<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends ConsumerState<EventEditor> {
  final _formKey = GlobalKey<FormState>();

  /// Modifications non enregistrées (avertissement avant de quitter).
  late final _changes = ChangeTracker(() => '${_input().toCreateJson(widget.organizerId)}');

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _capacity = TextEditingController();
  final _minAge = TextEditingController();
  final _venueName = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  late DateTime _start;
  late DateTime _end;
  String? _coverUrl;
  PresentationVideo? _video;
  Set<String> _categoryIds = {};
  bool _isFree = false;

  /// Catégories de billets présentes : « gratuit » suit la fiche relue, jamais le formulaire.
  bool _ticketsDecide = false;

  _VenueMode _venueMode = _VenueMode.free;
  PickedSpace? _space;
  String? _spaceError;
  PlaceIds _place = (cityId: null, communeId: null, neighborhoodId: null);

  EventBusiness? get _event => widget.event;

  bool get _editable => _event == null || _event!.status.isEditable;

  @override
  void initState() {
    super.initState();
    UnsavedChanges.register(this, () => _changes.isDirty);
    // Référence prise une fois la fiche chargée dans les champs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _changes.reset();
    });
    final event = _event;
    if (event == null) {
      final period = defaultEventPeriod(DateTime.now());
      _start = period.start;
      _end = period.end;
      return;
    }
    final summary = event.summary;
    final detail = event.detail;
    _title.text = summary.title;
    _description.text = detail.description ?? '';
    _capacity.text = event.capacity?.toString() ?? '';
    _minAge.text = detail.minAge?.toString() ?? '';
    _start = summary.startsAt.toUtc();
    _end = summary.endsAt.toUtc();
    _coverUrl = summary.coverUrl;
    _video = detail.video;
    _categoryIds = {for (final category in summary.categories) category.id};
    _isFree = summary.isFree;

    // Champs du lieu libre toujours préremplis (copie du lieu PLAN SHAP le cas échéant)
    _venueName.text = summary.venue.name;
    _address.text = detail.address ?? '';
    _latitude.text = detail.coordinates?.latitude.toString() ?? '';
    _longitude.text = detail.coordinates?.longitude.toString() ?? '';
    _place = (cityId: event.cityId, communeId: event.communeId, neighborhoodId: event.neighborhoodId);
    final spaceId = summary.venue.spaceId;
    if (spaceId != null) {
      _venueMode = _VenueMode.space;
      _space = (id: spaceId, name: summary.venue.name, location: summary.locationLabel);
    }
  }

  @override
  void dispose() {
    for (final controller in [_title, _description, _capacity, _minAge, _venueName, _address, _latitude, _longitude]) {
      controller.dispose();
    }
    UnsavedChanges.unregister(this);
    super.dispose();
  }

  EventVenueInput _venue() => _venueMode == _VenueMode.space
      ? SpaceVenueInput(_space!.id)
      : FreeVenueInput(
          name: _venueName.text,
          cityId: _place.cityId!,
          address: _address.text,
          communeId: _place.communeId,
          neighborhoodId: _place.neighborhoodId,
          coordinates: coordinatesFromFields(_latitude.text, _longitude.text),
        );

  EventInput _input() => EventInput(
    title: _title.text,
    startsAt: _start,
    endsAt: _end,
    venue: _venue(),
    description: _description.text,
    coverUrl: _coverUrl,
    video: _video,
    capacity: int.tryParse(_capacity.text.trim()),
    isFree: _ticketsDecide ? widget.event!.summary.isFree : _isFree,
    minAge: int.tryParse(_minAge.text.trim()),
    eventCategoryIds: _categoryIds.toList(),
  );

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  bool _validate() {
    final formOk = _formKey.currentState!.validate();
    final spaceOk = _venueMode == _VenueMode.free || _space != null;
    setState(() => _spaceError = spaceOk ? null : 'Choisissez un lieu PLAN SHAP, ou « Autre lieu ».');
    return formOk && spaceOk;
  }

  Future<void> _save({bool submit = false}) async {
    if (!_validate()) return;
    final controller = ref.read(eventEditorProvider.notifier);
    final event = _event;
    if (event == null) {
      final created = await controller.create(widget.organizerId, _input());
      if (created == null || !mounted) return;
      _changes.reset();
      _snack('Brouillon créé. Complétez l’événement, puis soumettez-le à validation.');
      context.go(Routes.organizerEvent(widget.organizerId, created.id));
      return;
    }
    final original = EventInput.fromBusiness(event);
    final saved = submit
        ? await controller.updateAndSubmit(event.id, _input(), original: original)
        : await controller.update(event.id, _input(), original: original);
    if (saved != null && mounted) {
      _changes.reset();
      _snack(submit ? 'Événement envoyé à l’équipe PLAN SHAP pour validation.' : 'Modifications enregistrées.');
    }
  }

  Future<void> _close() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clôturer l’événement ?'),
        content: const Text('Il ne sera plus modifiable. La clôture prépare le bilan financier.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Retour')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Clôturer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final saved = await ref.read(eventEditorProvider.notifier).close(_event!.id);
    if (saved != null && mounted) _snack('Événement clôturé.');
  }

  Future<void> _cancel() async {
    final reason = await showDialog<String>(context: context, builder: (_) => const _CancelDialog());
    if (reason == null) return;
    final saved = await ref.read(eventEditorProvider.notifier).cancel(_event!.id, reason);
    if (saved != null && mounted) _snack('Événement annulé. Les participants sont prévenus.');
  }

  Future<void> _chooseSpace() async {
    final picked = await pickSpaceVenue(context);
    if (picked != null) {
      setState(() {
        _space = picked;
        _spaceError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(eventEditorProvider);
    final controller = ref.read(eventEditorProvider.notifier);
    final event = _event;
    final status = event?.status;
    final owner = ref.watch(myOrganizerProvider(widget.organizerId)).value?.myRole.isOwnerOrAdmin ?? false;
    final text = Theme.of(context).textTheme;
    // Dès qu'une catégorie de billets existe, la billetterie fixe « gratuit » (set_pricing)
    final ticketsDecide = event != null && (ref.watch(eventTicketTypesProvider(event.id)).value?.isNotEmpty ?? false);
    _ticketsDecide = ticketsDecide;

    InputDecoration decoration(String label, {String? field, String? hint, String? helper}) => InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: field == null ? null : editor.fieldError(field),
    );

    void cleared(String field) => controller.clearFieldError(field);

    final bannerLines = [
      if (event?.rejectionReason case final reason? when status == EventStatus.rejected) 'Motif du refus : $reason',
      if (event?.cancellationReason case final reason?) 'Motif de l’annulation : $reason',
      if (editor.missing.isNotEmpty)
        '${status != null && status.mustStayComplete ? 'Doit rester renseigné' : 'Pour soumettre, il manque'} : '
            '${editor.missing.join(', ')}.',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: event?.title ?? 'Nouvel événement',
          subtitle: event == null
              ? 'L’événement est créé en brouillon ; il sera publié après validation par l’équipe PLAN SHAP.'
              : formatPeriod(event.summary.startsAt, event.summary.endsAt),
          actions: [
            TextButton.icon(
              onPressed: () => context.go(Routes.organizerEvents(widget.organizerId)),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Événements'),
            ),
          ],
        ),
        if (event != null) EventTabs(organizerId: widget.organizerId, eventId: event.id, current: EventTab.details),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: formMaxWidth),
                child: Form(
                  key: _formKey,
                  onChanged: _changes.touch,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (event != null)
                        StatusBanner(
                          title: event.status.label,
                          description: event.status.description,
                          viewCount: event.viewCount,
                          alert:
                              const {
                                EventStatus.rejected,
                                EventStatus.suspended,
                                EventStatus.cancelled,
                              }.contains(event.status) ||
                              editor.missing.isNotEmpty,
                          lines: bannerLines,
                        )
                      else if (editor.missing.isNotEmpty)
                        StatusBanner(title: 'Création impossible', description: '', alert: true, lines: bannerLines),

                      // Annulé ou clôturé : lecture seule
                      AbsorbPointer(
                        absorbing: !_editable,
                        child: Opacity(
                          opacity: _editable ? 1 : 0.6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // --- Événement ---
                              FormSection(
                                title: 'Événement',
                                children: [
                                  TextFormField(
                                    controller: _title,
                                    maxLength: 150,
                                    decoration: decoration('Titre', field: 'title'),
                                    onChanged: (_) => cleared('title'),
                                    validator: (value) =>
                                        (value == null || value.trim().length < 3) ? 'Au moins 3 caractères' : null,
                                  ),
                                  TextFormField(
                                    controller: _description,
                                    minLines: 4,
                                    maxLines: 12,
                                    maxLength: 10000,
                                    decoration: decoration(
                                      'Description',
                                      field: 'description',
                                      helper: 'Exigée pour soumettre : programme, artistes, dress code…',
                                    ),
                                    onChanged: (_) => cleared('description'),
                                  ),
                                  Text(
                                    'Catégories (au moins une pour soumettre)',
                                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                  ),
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
                                  ImageUploadField(
                                    label: 'Affiche',
                                    helper: 'Exigée pour soumettre. Format portrait conseillé.',
                                    purpose: MediaPurpose.eventCover,
                                    url: _coverUrl,
                                    aspectRatio: 3 / 4,
                                    previewWidth: 240,
                                    errorText: editor.fieldError('cover_url'),
                                    onChanged: (url) => setState(() => _coverUrl = url),
                                  ),
                                  VideoUploadField(
                                    purpose: MediaPurpose.eventVideo,
                                    video: _video,
                                    errorText:
                                        editor.fieldError('video_duration_seconds') ?? editor.fieldError('video_url'),
                                    onChanged: (video) => setState(() => _video = video),
                                  ),
                                ],
                              ),

                              // --- Date ---
                              FormSection(
                                title: 'Date',
                                subtitle: 'Heure d’Abidjan. Le début doit être dans le futur pour soumettre.',
                                children: [
                                  FieldRow(
                                    children: [
                                      DateTimeField(
                                        label: 'Début',
                                        value: _start,
                                        errorText: editor.fieldError('starts_at'),
                                        onChanged: (value) => setState(() => _start = value),
                                      ),
                                      DateTimeField(
                                        label: 'Fin',
                                        value: _end,
                                        errorText: editor.fieldError('ends_at'),
                                        onChanged: (value) => setState(() => _end = value),
                                      ),
                                    ],
                                  ),
                                  Text(formatPeriod(_start, _end), style: text.bodyMedium),
                                ],
                              ),

                              // --- Lieu ---
                              FormSection(
                                title: 'Lieu',
                                subtitle: 'Coordonnées GPS exigées pour soumettre (reprises du lieu PLAN SHAP).',
                                children: [
                                  SegmentedButton<_VenueMode>(
                                    segments: const [
                                      ButtonSegment(
                                        value: _VenueMode.space,
                                        icon: Icon(Icons.storefront_outlined),
                                        label: Text('Lieu PLAN SHAP'),
                                      ),
                                      ButtonSegment(
                                        value: _VenueMode.free,
                                        icon: Icon(Icons.place_outlined),
                                        label: Text('Autre lieu'),
                                      ),
                                    ],
                                    selected: {_venueMode},
                                    onSelectionChanged: (selection) => setState(() {
                                      _venueMode = selection.single;
                                      _spaceError = null;
                                    }),
                                  ),
                                  if (_venueMode == _VenueMode.space)
                                    InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Lieu publié',
                                        errorText: _spaceError ?? editor.fieldError('space_id'),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: _space == null
                                                ? Text(
                                                    'Aucun lieu choisi',
                                                    style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
                                                  )
                                                : Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        _space!.name,
                                                        style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                                      ),
                                                      Text(
                                                        _space!.location,
                                                        style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                          OutlinedButton(
                                            onPressed: _chooseSpace,
                                            child: Text(_space == null ? 'Choisir' : 'Changer'),
                                          ),
                                        ],
                                      ),
                                    )
                                  else ...[
                                    TextFormField(
                                      controller: _venueName,
                                      maxLength: 150,
                                      decoration: decoration(
                                        'Nom du lieu',
                                        field: 'venue_name',
                                        hint: 'ex. Espace Ficgayo',
                                      ),
                                      onChanged: (_) => cleared('venue_name'),
                                      validator: (value) =>
                                          (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                                    ),
                                    PlaceDropdowns(
                                      value: _place,
                                      errorFor: editor.fieldError,
                                      onChanged: (place) => setState(() {
                                        _place = place;
                                        cleared('city_id');
                                      }),
                                    ),
                                    TextFormField(
                                      controller: _address,
                                      maxLength: 255,
                                      decoration: decoration(
                                        'Adresse',
                                        field: 'address',
                                        hint: 'Rue, repère (ex. « face à la pharmacie »)',
                                      ),
                                      onChanged: (_) => cleared('address'),
                                    ),
                                    GpsFields(latitude: _latitude, longitude: _longitude, errorFor: editor.fieldError),
                                  ],
                                ],
                              ),

                              // --- Accès ---
                              FormSection(
                                title: 'Accès',
                                children: [
                                  FieldRow(
                                    children: [
                                      TextFormField(
                                        controller: _capacity,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                        decoration: decoration(
                                          'Jauge (facultatif)',
                                          field: 'capacity',
                                          helper: 'Nombre total de places',
                                        ),
                                        onChanged: (_) => cleared('capacity'),
                                        validator: (value) {
                                          final text = value?.trim() ?? '';
                                          if (text.isEmpty) return null;
                                          final number = int.tryParse(text);
                                          return (number == null || number < 1) ? 'Au moins 1 place' : null;
                                        },
                                      ),
                                      TextFormField(
                                        controller: _minAge,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                        decoration: decoration(
                                          'Âge minimum (facultatif)',
                                          field: 'min_age',
                                          hint: 'ex. 18',
                                        ),
                                        onChanged: (_) => cleared('min_age'),
                                        validator: (value) {
                                          final text = value?.trim() ?? '';
                                          if (text.isEmpty) return null;
                                          final number = int.tryParse(text);
                                          return (number == null || number < 1 || number > 21)
                                              ? 'Entre 1 et 21 ans'
                                              : null;
                                        },
                                      ),
                                    ],
                                  ),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Entrée gratuite'),
                                    subtitle: Text(
                                      ticketsDecide
                                          ? 'Fixé par les catégories de billets (onglet « Billets »).'
                                          : 'Sans catégorie de billets, indique simplement une entrée libre.',
                                    ),
                                    value: ticketsDecide ? event.summary.isFree : _isFree,
                                    onChanged: ticketsDecide ? null : (value) => setState(() => _isFree = value),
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
        if (_editable || (event != null && event.canClose))
          SaveBar(
            message: editor.message,
            actions: [
              if (event != null && owner && event.status.canCancel)
                TextButton(
                  onPressed: editor.busy ? null : _cancel,
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Annuler l’événement'),
                ),
              if (event != null && event.canClose)
                OutlinedButton(onPressed: editor.busy ? null : _close, child: const Text('Clôturer')),
              if (event == null)
                FilledButton(
                  onPressed: editor.busy ? null : _save,
                  child: BusyLabel(busy: editor.busy, label: 'Créer le brouillon'),
                )
              else if (event.status.canSubmit) ...[
                OutlinedButton(onPressed: editor.busy ? null : _save, child: const Text('Enregistrer')),
                FilledButton(
                  onPressed: editor.busy ? null : () => _save(submit: true),
                  child: BusyLabel(busy: editor.busy, label: 'Soumettre à validation'),
                ),
              ] else if (_editable)
                FilledButton(
                  onPressed: editor.busy ? null : _save,
                  child: BusyLabel(busy: editor.busy, label: 'Enregistrer'),
                ),
            ],
          ),
      ],
    );
  }
}

/// Motif d'annulation (5 caractères minimum), avec rappel des conséquences.
class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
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
    title: const Text('Annuler l’événement ?'),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'L’annulation est définitive : l’événement disparaît de l’application, les ventes s’arrêtent, '
            'les participants sont prévenus et les billets payés seront remboursés.',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _reason,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            maxLength: 1000,
            decoration: InputDecoration(labelText: 'Motif (visible par les participants)', errorText: _error),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Retour')),
      FilledButton(
        onPressed: _confirm,
        style: FilledButton.styleFrom(backgroundColor: AppColors.error),
        child: const Text('Annuler l\'événement'),
      ),
    ],
  );
}
