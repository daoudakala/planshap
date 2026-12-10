import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: AppSpacing.md),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(color: AppColors.errorSoft, borderRadius: AppRadius.mdAll),
    child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.error)),
  );
}

Widget _submitChild(bool submitting, String label) => submitting
    ? const SizedBox.square(dimension: AppSizes.iconMd, child: CircularProgressIndicator(strokeWidth: 2))
    : Text(label);

// ---------------------------------------------------------------------------
// Modifier mon profil
// ---------------------------------------------------------------------------

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _bio;
  late final TextEditingController _activities;
  late bool _bioPublic;
  DateTime? _birthDate;

  late final String _initialName;
  late final String _initialEmail;

  bool _submitting = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    final me = session is SessionSignedIn ? session.me : null;
    final user = session is SessionSignedIn ? session.user : null;
    final profile = me?.profile;

    _initialName = user?.fullName ?? '';
    _initialEmail = user?.email ?? '';
    _name = TextEditingController(text: _initialName);
    _email = TextEditingController(text: _initialEmail);
    _bio = TextEditingController(text: profile?.bio ?? '');
    _activities = TextEditingController(text: profile?.preferredActivities ?? '');
    _bioPublic = profile?.bioPublic ?? false;
    _birthDate = profile?.birthDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    _activities.dispose();
    super.dispose();
  }

  String? _fieldError(String field) => _error?.fieldErrors[field];

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 10, now.month, now.day),
      helpText: 'Date de naissance',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final users = ref.read(usersRepositoryProvider);
    final session = ref.read(sessionProvider.notifier);
    try {
      final name = _name.text.trim();
      final email = _email.text.trim();
      final accountChanged = name != _initialName || (email.isNotEmpty && email != _initialEmail);
      if (accountChanged) {
        session.applyMe(
          await users.updateAccount(
            AccountUpdate(
              fullName: name != _initialName ? name : null,
              email: email.isNotEmpty && email != _initialEmail ? email : null,
            ),
          ),
        );
      }
      session.applyMe(
        await users.updateProfile(
          ProfileFormUpdate(
            bio: _bio.text,
            bioPublic: _bioPublic,
            birthDate: _birthDate,
            preferredActivities: _activities.text,
          ),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil enregistré.')));
      context.pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final error = _error;
    final showBanner = error != null && error.fieldErrors.isEmpty && error.code != 'email_taken';

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier mon profil')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          children: [
            if (showBanner) _ErrorBanner(error.userMessage),
            TextFormField(
              controller: _name,
              enabled: !_submitting,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              forceErrorText: _fieldError('full_name'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Au moins 2 caractères' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _email,
              enabled: !_submitting,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail (facultatif)'),
              forceErrorText: error?.code == 'email_taken' ? error!.userMessage : _fieldError('email'),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value) ? null : 'Adresse e-mail invalide';
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Le numéro de téléphone ne peut pas encore être modifié.',
              style: text.bodySmall?.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.xl),
            TextFormField(
              controller: _bio,
              enabled: !_submitting,
              maxLength: 1000,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Quelques mots sur vous'),
              forceErrorText: _fieldError('bio'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _bioPublic,
              onChanged: _submitting ? null : (v) => setState(() => _bioPublic = v),
              title: const Text('Afficher ma présentation sur mes avis'),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cake_outlined),
              title: const Text('Date de naissance'),
              subtitle: Text(_birthDate == null ? 'Non renseignée' : _formatDate(_birthDate!)),
              trailing: _birthDate == null
                  ? null
                  : IconButton(
                      tooltip: 'Effacer',
                      icon: const Icon(Icons.close),
                      onPressed: _submitting ? null : () => setState(() => _birthDate = null),
                    ),
              onTap: _submitting ? null : _pickBirthDate,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _activities,
              enabled: !_submitting,
              maxLength: 500,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Activités préférées',
                hintText: 'Concerts, plage, restaurants…',
              ),
              forceErrorText: _fieldError('preferred_activities'),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _submitting ? null : _save, child: _submitChild(_submitting, 'Enregistrer')),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Changer le mot de passe
// ---------------------------------------------------------------------------

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  ApiException? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).changePassword(currentPassword: _current.text, newPassword: _next.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mot de passe modifié.')));
      context.pop();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final toggle = IconButton(
      tooltip: _obscure ? 'Afficher' : 'Masquer',
      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Changer le mot de passe')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          children: [
            if (error != null && error.fieldErrors.isEmpty) _ErrorBanner(error.userMessage),
            TextFormField(
              controller: _current,
              enabled: !_submitting,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(labelText: 'Mot de passe actuel', suffixIcon: toggle),
              forceErrorText: error?.fieldErrors['current_password'],
              validator: (v) => (v == null || v.isEmpty) ? 'Obligatoire' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _next,
              enabled: !_submitting,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(
                labelText: 'Nouveau mot de passe',
                helperText: '8 caractères minimum, avec au moins une lettre et un chiffre',
              ),
              forceErrorText: error?.fieldErrors['new_password'],
              validator: (v) {
                final value = v ?? '';
                if (value.length < 8) return '8 caractères minimum';
                if (!RegExp('[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
                  return 'Au moins une lettre et un chiffre';
                }
                if (value == _current.text) return "Choisissez un mot de passe différent de l'actuel";
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirm,
              enabled: !_submitting,
              obscureText: _obscure,
              decoration: const InputDecoration(labelText: 'Confirmer le nouveau mot de passe'),
              validator: (v) => v == _next.text ? null : 'Les deux mots de passe ne correspondent pas',
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _submitting ? null : _save, child: _submitChild(_submitting, 'Modifier')),
          ],
        ),
      ),
    );
  }
}
