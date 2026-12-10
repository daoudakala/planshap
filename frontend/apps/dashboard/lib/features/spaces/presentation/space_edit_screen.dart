import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/system_screens.dart';
import '../application/space_editor.dart';
import 'opening_hours_editor.dart';
import 'space_media.dart';

/// /spaces/new (spaceId null) et /spaces/:spaceId.
class SpaceEditPage extends ConsumerWidget {
  const SpaceEditPage({super.key, this.spaceId});

  final String? spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = spaceId;
    if (id == null) return const SpaceEditor(space: null);

    final async = ref.watch(mySpaceProvider(id));
    // Après un enregistrement, la fiche est relue : l'ancienne reste affichée en attendant
    final space = async.value;
    if (space != null) return SpaceEditor(key: ValueKey(space.id), space: space);

    if (async.hasError) {
      final error = async.error;
      final missing = error is ApiException && (error.isNotFound || error.isForbidden);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Fiche du lieu'),
          Expanded(
            child: missing
                ? EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'Lieu introuvable',
                    message: 'Ce lieu n’existe pas ou vous ne le gérez pas.',
                    actionLabel: 'Mes lieux',
                    onAction: () => context.go(Routes.spaces),
                  )
                : ErrorState(
                    message: error is ApiException ? error.userMessage : null,
                    onRetry: () => ref.invalidate(mySpaceProvider(id)),
                  ),
          ),
        ],
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Formulaire d'une fiche de lieu, en sections, avec barre d'enregistrement fixe.
class SpaceEditor extends ConsumerStatefulWidget {
  const SpaceEditor({super.key, required this.space});

  /// null = création d'un brouillon.
  final SpaceBusiness? space;

  @override
  ConsumerState<SpaceEditor> createState() => _SpaceEditorState();
}

class _SpaceEditorState extends ConsumerState<SpaceEditor> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _priceIndicative = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  final _mapsLink = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _website = TextEditingController();

  String? _categoryId;
  String? _spaceTypeId;
  String? _cityId;
  String? _communeId;
  String? _neighborhoodId;
  PriceLevel? _priceLevel;
  Set<String> _serviceIds = {};
  WeekHours _hours = WeekHours.fromSlots(const []);
  String? _coverUrl;
  String? _logoUrl;
  String? _mapsLinkError;

  SpaceBusiness? get _space => widget.space;

  @override
  void initState() {
    super.initState();
    final space = _space;
    if (space == null) return;
    final input = SpaceInput.fromBusiness(space);
    _name.text = input.name;
    _description.text = input.description ?? '';
    _priceIndicative.text = input.priceIndicative?.toString() ?? '';
    _address.text = input.address ?? '';
    _latitude.text = input.coordinates?.latitude.toString() ?? '';
    _longitude.text = input.coordinates?.longitude.toString() ?? '';
    _phone.text = input.phone ?? '';
    _whatsapp.text = input.whatsapp ?? '';
    _website.text = input.website ?? '';
    _categoryId = input.categoryId;
    _spaceTypeId = input.spaceTypeId;
    _cityId = input.cityId;
    _communeId = input.communeId;
    _neighborhoodId = input.neighborhoodId;
    _priceLevel = input.priceLevel;
    _serviceIds = {...input.serviceIds};
    _hours = WeekHours.fromSlots(input.openingHours);
    _coverUrl = input.coverUrl;
    _logoUrl = input.logoUrl;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _priceIndicative,
      _address,
      _latitude,
      _longitude,
      _mapsLink,
      _phone,
      _whatsapp,
      _website,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  SpaceInput _input() => SpaceInput(
    name: _name.text,
    categoryId: _categoryId!,
    cityId: _cityId!,
    spaceTypeId: _spaceTypeId,
    description: _description.text,
    logoUrl: _logoUrl,
    coverUrl: _coverUrl,
    address: _address.text,
    communeId: _communeId,
    neighborhoodId: _neighborhoodId,
    coordinates: coordinatesFromFields(_latitude.text, _longitude.text),
    phone: _phone.text,
    whatsapp: _whatsapp.text,
    website: _website.text,
    priceLevel: _priceLevel,
    priceIndicative: int.tryParse(_priceIndicative.text.trim()),
    serviceIds: _serviceIds.toList(),
    openingHours: _hours.toSlots(),
  );

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(spaceEditorProvider.notifier);
    final created = _space == null;
    final saved = await controller.save(id: _space?.id, input: _input());
    if (saved == null || !mounted) return;
    if (created) {
      _snack('Brouillon créé. Complétez la fiche, puis soumettez-la à validation.');
      context.go(Routes.space(saved.id));
    } else {
      _snack('Modifications enregistrées.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await ref.read(spaceEditorProvider.notifier).saveAndSubmit(id: _space!.id, input: _input());
    if (saved != null && mounted) _snack('Fiche envoyée à l’équipe PLAN SHAP pour validation.');
  }

  void _applyMapsLink() {
    final coordinates = parseCoordinates(_mapsLink.text);
    setState(() {
      if (coordinates == null) {
        _mapsLinkError =
            'Coordonnées introuvables. Ouvrez le lieu dans Google Maps sur ordinateur et copiez '
            'l’adresse de la page (les liens courts « maps.app.goo.gl » ne contiennent pas les coordonnées).';
        return;
      }
      _mapsLinkError = null;
      _latitude.text = coordinates.latitude.toString();
      _longitude.text = coordinates.longitude.toString();
      _mapsLink.clear();
    });
  }

  String? _coordinateValidator(String? _) {
    final lat = _latitude.text.trim();
    final lng = _longitude.text.trim();
    if (lat.isEmpty && lng.isEmpty) return null;
    return coordinatesFromFields(lat, lng) == null ? 'Latitude (−90 à 90) et longitude (−180 à 180) valides' : null;
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(spaceEditorProvider);
    final controller = ref.read(spaceEditorProvider.notifier);
    final space = _space;

    InputDecoration decoration(String label, {String? field, String? hint, String? helper}) => InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: field == null ? null : editor.fieldError(field),
    );

    void cleared(String field) => controller.clearFieldError(field);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: space?.name ?? 'Nouveau lieu',
          subtitle: space == null
              ? 'Le lieu est créé en brouillon : il ne sera visible qu’après validation.'
              : space.detail.summary.cityName,
          actions: [
            if (space != null && space.status != SpaceStatus.archived)
              OutlinedButton.icon(
                onPressed: () => context.go(Routes.announcementNew(spaceId: space.id)),
                icon: const Icon(Icons.campaign_outlined),
                label: const Text('Nouvelle annonce'),
              ),
            TextButton.icon(
              onPressed: () => context.go(Routes.spaces),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Mes lieux'),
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
                      if (space != null)
                        StatusBanner(
                          title: space.status.label,
                          description: space.status.description,
                          viewCount: space.viewCount,
                          alert:
                              space.status == SpaceStatus.rejected ||
                              space.status == SpaceStatus.suspended ||
                              editor.missing.isNotEmpty,
                          lines: [
                            if (space.rejectionReason case final reason?) 'Motif : $reason',
                            if (editor.missing.isNotEmpty) 'À compléter pour publier : ${editor.missing.join(', ')}.',
                          ],
                        ),

                      // --- Informations ---
                      FormSection(
                        title: 'Informations',
                        children: [
                          TextFormField(
                            controller: _name,
                            maxLength: 150,
                            decoration: decoration('Nom du lieu', field: 'name'),
                            onChanged: (_) => cleared('name'),
                            validator: (value) =>
                                (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                          ),
                          FieldRow(
                            children: [
                              AsyncDropdown<CatalogCategory>(
                                label: 'Catégorie',
                                value: _categoryId,
                                items: ref.watch(spaceCategoriesProvider),
                                id: (c) => c.id,
                                text: (c) => c.name,
                                errorText: editor.fieldError('category_id'),
                                validator: (value) => value == null ? 'Choisissez une catégorie' : null,
                                onChanged: (value) => setState(() {
                                  _categoryId = value;
                                  _spaceTypeId = null;
                                  cleared('category_id');
                                }),
                              ),
                              if (_categoryId != null)
                                AsyncDropdown<SpaceType>(
                                  label: 'Type (facultatif)',
                                  value: _spaceTypeId,
                                  items: ref.watch(spaceTypesProvider(_categoryId!)),
                                  id: (t) => t.id,
                                  text: (t) => t.name,
                                  noneLabel: 'Aucun',
                                  errorText: editor.fieldError('space_type_id'),
                                  onChanged: (value) => setState(() => _spaceTypeId = value),
                                )
                              else
                                const SizedBox.shrink(),
                            ],
                          ),
                          TextFormField(
                            controller: _description,
                            minLines: 4,
                            maxLines: 10,
                            maxLength: 5000,
                            decoration: decoration(
                              'Description',
                              field: 'description',
                              helper: 'Exigée pour publier : ambiance, spécialités, ce qui rend le lieu unique.',
                            ),
                            onChanged: (_) => cleared('description'),
                          ),
                          FieldRow(
                            children: [
                              DropdownButtonFormField<PriceLevel?>(
                                initialValue: _priceLevel,
                                decoration: decoration('Niveau de prix'),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('Non renseigné')),
                                  for (final level in PriceLevel.values)
                                    DropdownMenuItem(value: level, child: Text(level.label)),
                                ],
                                onChanged: (value) => setState(() => _priceLevel = value),
                              ),
                              TextFormField(
                                controller: _priceIndicative,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                decoration: decoration(
                                  'Prix indicatif (FCFA)',
                                  field: 'price_indicative',
                                  hint: 'ex. 7000',
                                ),
                                onChanged: (_) => cleared('price_indicative'),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // --- Localisation ---
                      FormSection(
                        title: 'Localisation',
                        children: [
                          FieldRow(
                            children: [
                              AsyncDropdown<City>(
                                label: 'Ville',
                                value: _cityId,
                                items: ref.watch(citiesProvider),
                                id: (c) => c.id,
                                text: (c) => c.name,
                                errorText: editor.fieldError('city_id'),
                                validator: (value) => value == null ? 'Choisissez une ville' : null,
                                onChanged: (value) => setState(() {
                                  _cityId = value;
                                  _communeId = null;
                                  _neighborhoodId = null;
                                  cleared('city_id');
                                }),
                              ),
                              if (_cityId != null)
                                AsyncDropdown<Commune>(
                                  label: 'Commune',
                                  value: _communeId,
                                  items: ref.watch(communesProvider(_cityId!)),
                                  id: (c) => c.id,
                                  text: (c) => c.name,
                                  noneLabel: 'Non précisée',
                                  errorText: editor.fieldError('commune_id'),
                                  onChanged: (value) => setState(() {
                                    _communeId = value;
                                    _neighborhoodId = null;
                                  }),
                                )
                              else
                                const SizedBox.shrink(),
                              if (_communeId != null)
                                AsyncDropdown<Neighborhood>(
                                  label: 'Quartier',
                                  value: _neighborhoodId,
                                  items: ref.watch(neighborhoodsProvider(_communeId!)),
                                  id: (n) => n.id,
                                  text: (n) => n.name,
                                  noneLabel: 'Non précisé',
                                  errorText: editor.fieldError('neighborhood_id'),
                                  onChanged: (value) => setState(() => _neighborhoodId = value),
                                )
                              else
                                const SizedBox.shrink(),
                            ],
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
                          Text(
                            'Coordonnées GPS (exigées pour publier)',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          FieldRow(
                            children: [
                              TextFormField(
                                controller: _latitude,
                                decoration: decoration('Latitude', field: 'latitude', hint: 'ex. 5.3364'),
                                validator: _coordinateValidator,
                                onChanged: (_) => cleared('latitude'),
                              ),
                              TextFormField(
                                controller: _longitude,
                                decoration: decoration('Longitude', field: 'longitude', hint: 'ex. -4.0267'),
                                validator: _coordinateValidator,
                                onChanged: (_) => cleared('longitude'),
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _mapsLink,
                                  onSubmitted: (_) => _applyMapsLink(),
                                  decoration: InputDecoration(
                                    labelText: 'Ou collez un lien Google Maps',
                                    hintText: 'https://www.google.com/maps/place/…',
                                    errorText: _mapsLinkError,
                                    errorMaxLines: 3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Padding(
                                padding: const EdgeInsets.only(top: AppSpacing.sm),
                                child: OutlinedButton(onPressed: _applyMapsLink, child: const Text('Utiliser')),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // --- Contact ---
                      FormSection(
                        title: 'Contact',
                        subtitle: 'Un téléphone ou un WhatsApp est exigé pour publier.',
                        children: [
                          FieldRow(
                            children: [
                              TextFormField(
                                controller: _phone,
                                keyboardType: TextInputType.phone,
                                decoration: decoration('Téléphone', field: 'phone', hint: '07 07 12 34 56'),
                                onChanged: (_) => cleared('phone'),
                              ),
                              TextFormField(
                                controller: _whatsapp,
                                keyboardType: TextInputType.phone,
                                decoration: decoration('WhatsApp', field: 'whatsapp', hint: '07 07 12 34 56'),
                                onChanged: (_) => cleared('whatsapp'),
                              ),
                            ],
                          ),
                          TextFormField(
                            controller: _website,
                            keyboardType: TextInputType.url,
                            maxLength: 300,
                            decoration: decoration('Site web', field: 'website', hint: 'www.exemple.ci'),
                            onChanged: (_) => cleared('website'),
                          ),
                        ],
                      ),

                      // --- Horaires ---
                      FormSection(
                        title: 'Horaires',
                        subtitle: 'Heure d’Abidjan. Une fermeture avant l’ouverture se termine le lendemain.',
                        children: [OpeningHoursEditor(hours: _hours, onChanged: (h) => setState(() => _hours = h))],
                      ),

                      // --- Services ---
                      FormSection(
                        title: 'Services',
                        children: [
                          ref
                              .watch(catalogServicesProvider)
                              .when(
                                loading: () => const LinearProgressIndicator(),
                                error: (_, _) => const Text('Services indisponibles pour le moment.'),
                                data: (services) => Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: [
                                    for (final service in services)
                                      FilterChip(
                                        label: Text(service.name),
                                        selected: _serviceIds.contains(service.id),
                                        onSelected: (selected) => setState(() {
                                          _serviceIds = {..._serviceIds};
                                          selected ? _serviceIds.add(service.id) : _serviceIds.remove(service.id);
                                        }),
                                      ),
                                  ],
                                ),
                              ),
                        ],
                      ),

                      // --- Photos ---
                      FormSection(
                        title: 'Photos',
                        children: [
                          ImageUploadField(
                            label: 'Image de couverture',
                            helper: 'Exigée pour publier. Format paysage conseillé.',
                            purpose: MediaPurpose.spaceCover,
                            url: _coverUrl,
                            errorText: editor.fieldError('cover_url'),
                            onChanged: (url) => setState(() => _coverUrl = url),
                          ),
                          ImageUploadField(
                            label: 'Logo',
                            purpose: MediaPurpose.spaceLogo,
                            url: _logoUrl,
                            aspectRatio: 1,
                            previewWidth: 140,
                            errorText: editor.fieldError('logo_url'),
                            onChanged: (url) => setState(() => _logoUrl = url),
                          ),
                          if (space != null)
                            SpaceGallerySection(spaceId: space.id, initial: space.detail.gallery)
                          else
                            Text(
                              'La galerie sera disponible après la création du brouillon.',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                            ),
                        ],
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
            if (space != null && space.status.canSubmit)
              OutlinedButton(onPressed: editor.busy ? null : _submit, child: const Text('Soumettre à validation')),
            FilledButton(
              onPressed: editor.busy ? null : _save,
              child: BusyLabel(busy: editor.busy, label: space == null ? 'Créer le brouillon' : 'Enregistrer'),
            ),
          ],
        ),
      ],
    );
  }
}
