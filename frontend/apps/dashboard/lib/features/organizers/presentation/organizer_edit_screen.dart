import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/system_screens.dart';
import '../../../shared/unsaved_changes.dart';
import '../application/organizer_editor.dart';
import 'organizer_home_screen.dart';

/// /o/new (organizerId null) et /o/:orgId/profile.
class OrganizerEditPage extends StatelessWidget {
  const OrganizerEditPage({super.key, this.organizerId});

  final String? organizerId;

  @override
  Widget build(BuildContext context) {
    final id = organizerId;
    if (id == null) return const OrganizerEditor(organizer: null);
    return OrganizerLoader(
      organizerId: id,
      title: 'Profil',
      builder: (context, organizer) =>
          OrganizerEditor(key: ValueKey(organizer.updatedAt), organizer: organizer),
    );
  }
}

/// Profil public et informations légales. Légal : propriétaire (ou admin) seulement ;
/// contrôleur : lecture seule.
class OrganizerEditor extends ConsumerStatefulWidget {
  const OrganizerEditor({super.key, required this.organizer});

  /// null = création (le compte en devient propriétaire).
  final OrganizerBusiness? organizer;

  @override
  ConsumerState<OrganizerEditor> createState() => _OrganizerEditorState();
}

class _OrganizerEditorState extends ConsumerState<OrganizerEditor> {
  final _formKey = GlobalKey<FormState>();

  /// Modifications non enregistrées (avertissement avant de quitter).
  late final _changes = ChangeTracker(() => '${_input().toJson()}');

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _website = TextEditingController();
  final _legalName = TextEditingController();
  final _rccm = TextEditingController();
  final _taxNumber = TextEditingController();

  String? _cityId;
  String? _logoUrl;

  OrganizerBusiness? get _organizer => widget.organizer;

  @override
  void initState() {
    super.initState();
    UnsavedChanges.register(this, () => _changes.isDirty);
    // Référence prise une fois la fiche chargée dans les champs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _changes.reset();
    });
    final organizer = _organizer;
    if (organizer == null) return;
    final input = OrganizerInput.fromBusiness(organizer);
    _name.text = input.name;
    _description.text = input.description ?? '';
    _phone.text = input.phone ?? '';
    _whatsapp.text = input.whatsapp ?? '';
    _email.text = input.email ?? '';
    _website.text = input.website ?? '';
    _legalName.text = input.legalName ?? '';
    _rccm.text = input.rccm ?? '';
    _taxNumber.text = input.taxNumber ?? '';
    _cityId = input.cityId;
    _logoUrl = input.logoUrl;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _phone,
      _whatsapp,
      _email,
      _website,
      _legalName,
      _rccm,
      _taxNumber,
    ]) {
      controller.dispose();
    }
    UnsavedChanges.unregister(this);
    super.dispose();
  }

  OrganizerInput _input() => OrganizerInput(
    name: _name.text,
    description: _description.text,
    logoUrl: _logoUrl,
    cityId: _cityId,
    phone: _phone.text,
    whatsapp: _whatsapp.text,
    email: _email.text,
    website: _website.text,
    legalName: _legalName.text,
    rccm: _rccm.text,
    taxNumber: _taxNumber.text,
  );

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<bool> _confirmLegalChange() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier les informations légales ?'),
        content: const Text(
          'Votre identité a été vérifiée. Modifier la raison sociale, le RCCM ou le numéro de compte '
          'contribuable ramène l’organisateur au niveau 2 : la vente de billets payants est suspendue '
          'jusqu’à une nouvelle vérification par l’équipe PLAN SHAP.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Modifier')),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(organizerEditorProvider.notifier);
    final organizer = _organizer;
    final input = _input();

    if (organizer == null) {
      final created = await controller.create(input);
      if (created == null || !mounted) return;
      _changes.reset();
      _snack('Profil organisateur créé. Ajoutez vos informations légales pour être vérifié.');
      context.go(Routes.organizer(created.id));
      return;
    }

    if (organizer.isIdentityVerified && input.changesLegalInformationOf(organizer) && !await _confirmLegalChange()) {
      return;
    }
    final saved = await controller.update(organizer.id, input);
    if (saved == null || !mounted) return;
    _changes.reset();
    _snack('Modifications enregistrées.');
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(organizerEditorProvider);
    final controller = ref.read(organizerEditorProvider.notifier);
    final organizer = _organizer;
    final role = organizer?.myRole;
    // Création : le compte sera propriétaire
    final canEdit = organizer == null || role.canManage;
    final canEditLegal = organizer == null || role.isOwnerOrAdmin;
    final text = Theme.of(context).textTheme;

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
          title: organizer == null ? 'Nouveau profil organisateur' : 'Profil',
          subtitle: organizer == null
              ? 'Vous en serez le propriétaire. Les événements gratuits sont possibles tout de suite ; '
                    'la vente de billets payants demande la vérification de niveau 4.'
              : organizer.name,
          actions: [
            TextButton.icon(
              onPressed: () => context.go(organizer == null ? Routes.organizers : Routes.organizer(organizer.id)),
              icon: const Icon(Icons.arrow_back),
              label: Text(organizer == null ? 'Retour' : 'Tableau de bord'),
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
                  onChanged: _changes.touch,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!canEdit)
                        const StatusBanner(
                          title: 'Lecture seule',
                          description: 'Seuls le propriétaire et les gestionnaires modifient le profil.',
                        ),

                      // --- Profil public ---
                      FormSection(
                        title: 'Profil public',
                        subtitle: 'Affiché sur vos événements dans l’application.',
                        children: [
                          TextFormField(
                            controller: _name,
                            enabled: canEdit,
                            maxLength: 150,
                            decoration: decoration('Nom de l’organisateur', field: 'name'),
                            onChanged: (_) => cleared('name'),
                            validator: (value) =>
                                (value == null || value.trim().length < 2) ? 'Au moins 2 caractères' : null,
                          ),
                          TextFormField(
                            controller: _description,
                            enabled: canEdit,
                            minLines: 3,
                            maxLines: 8,
                            maxLength: 2000,
                            decoration: decoration('Présentation', field: 'description'),
                            onChanged: (_) => cleared('description'),
                          ),
                          AsyncDropdown<City>(
                            label: 'Ville',
                            value: _cityId,
                            items: ref.watch(citiesProvider),
                            id: (c) => c.id,
                            text: (c) => c.name,
                            noneLabel: 'Non précisée',
                            enabled: canEdit,
                            errorText: editor.fieldError('city_id'),
                            onChanged: (value) {
                              cleared('city_id');
                              setState(() => _cityId = value);
                            },
                          ),
                          if (canEdit)
                            ImageUploadField(
                              label: 'Logo',
                              purpose: MediaPurpose.organizerLogo,
                              url: _logoUrl,
                              aspectRatio: 1,
                              previewWidth: 140,
                              errorText: editor.fieldError('logo_url'),
                              onChanged: (url) => setState(() => _logoUrl = url),
                            )
                          else
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 140,
                                child: ImagePreview(url: _logoUrl, aspectRatio: 1, icon: Icons.groups_outlined),
                              ),
                            ),
                        ],
                      ),

                      // --- Contact ---
                      FormSection(
                        title: 'Contact',
                        children: [
                          FieldRow(
                            children: [
                              TextFormField(
                                controller: _phone,
                                enabled: canEdit,
                                keyboardType: TextInputType.phone,
                                decoration: decoration('Téléphone', field: 'phone'),
                                onChanged: (_) => cleared('phone'),
                              ),
                              TextFormField(
                                controller: _whatsapp,
                                enabled: canEdit,
                                keyboardType: TextInputType.phone,
                                decoration: decoration('WhatsApp', field: 'whatsapp'),
                                onChanged: (_) => cleared('whatsapp'),
                              ),
                            ],
                          ),
                          FieldRow(
                            children: [
                              TextFormField(
                                controller: _email,
                                enabled: canEdit,
                                keyboardType: TextInputType.emailAddress,
                                decoration: decoration('E-mail', field: 'email'),
                                onChanged: (_) => cleared('email'),
                              ),
                              TextFormField(
                                controller: _website,
                                enabled: canEdit,
                                keyboardType: TextInputType.url,
                                decoration: decoration('Site web', field: 'website', hint: 'https://…'),
                                onChanged: (_) => cleared('website'),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // --- Informations légales ---
                      FormSection(
                        title: 'Informations légales',
                        subtitle: canEditLegal
                            ? 'Nécessaires à la vérification de votre identité (niveau 3), préalable à la vente de billets.'
                            : 'Modifiables par le propriétaire uniquement.',
                        children: [
                          TextFormField(
                            controller: _legalName,
                            enabled: canEditLegal,
                            decoration: decoration('Raison sociale', field: 'legal_name'),
                            onChanged: (_) => cleared('legal_name'),
                          ),
                          FieldRow(
                            children: [
                              TextFormField(
                                controller: _rccm,
                                enabled: canEditLegal,
                                decoration: decoration('RCCM', field: 'rccm'),
                                onChanged: (_) => cleared('rccm'),
                              ),
                              TextFormField(
                                controller: _taxNumber,
                                enabled: canEditLegal,
                                decoration: decoration('Numéro de compte contribuable', field: 'tax_number'),
                                onChanged: (_) => cleared('tax_number'),
                              ),
                            ],
                          ),
                          if (organizer != null && organizer.isIdentityVerified && canEditLegal)
                            Text(
                              'Identité vérifiée : toute modification relance la vérification.',
                              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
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
        if (canEdit)
          SaveBar(
            message: editor.message,
            actions: [
              FilledButton(
                onPressed: editor.busy ? null : _save,
                child: BusyLabel(busy: editor.busy, label: organizer == null ? 'Créer le profil' : 'Enregistrer'),
              ),
            ],
          ),
      ],
    );
  }
}