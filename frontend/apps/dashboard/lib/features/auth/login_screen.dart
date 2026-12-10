import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

// ---------------------------------------------------------------------------
// Contrôleur (même logique que le mobile : un envoi à la fois, erreurs serveur conservées)
// ---------------------------------------------------------------------------

class LoginFormState {
  const LoginFormState({this.isSubmitting = false, this.error, this.fieldErrors = const {}});

  final bool isSubmitting;
  final ApiException? error;

  /// Erreurs du serveur par champ (identifier, password).
  final Map<String, String> fieldErrors;

  String? fieldError(String field) => fieldErrors[field];

  String? get generalMessage {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) {
      return 'Vérifiez les champs signalés.';
    }
    return value.userMessage;
  }
}

/// La session n'est modifiée que par SessionController ; en cas de succès, le router redirige.
class LoginController extends Notifier<LoginFormState> {
  @override
  LoginFormState build() => const LoginFormState();

  Future<bool> submit({required String identifier, required String password}) async {
    if (state.isSubmitting) return false;
    state = const LoginFormState(isSubmitting: true);
    try {
      await ref.read(sessionProvider.notifier).login(identifier: identifier.trim(), password: password);
      if (ref.mounted) state = const LoginFormState();
      return true;
    } on ApiException catch (error) {
      if (ref.mounted) {
        state = LoginFormState(error: error, fieldErrors: error.fieldErrors);
      }
      return false;
    }
  }

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = LoginFormState(error: state.error, fieldErrors: {...state.fieldErrors}..remove(field));
  }
}

final loginControllerProvider = NotifierProvider.autoDispose<LoginController, LoginFormState>(LoginController.new);

// ---------------------------------------------------------------------------
// Écran /login
// ---------------------------------------------------------------------------

/// Connexion : e-mail ou téléphone + mot de passe. Pas d'inscription ici :
/// un compte pro se crée dans l'application mobile (Établissement ou Organisateur).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(loginControllerProvider.notifier).submit(identifier: _identifier.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);
    final message = form.generalMessage;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: const BorderSide(color: AppColors.divider),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'PLAN SHAP',
                          style: text.headlineSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                        ),
                        Text('Espace pro', style: text.titleMedium?.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Connexion', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Avec l’e-mail ou le numéro de téléphone de votre compte PLAN SHAP.',
                          style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _identifier,
                          autofocus: true,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.username, AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          forceErrorText: form.fieldError('identifier'),
                          onChanged: (_) => controller.clearFieldError('identifier'),
                          decoration: const InputDecoration(
                            labelText: 'E-mail ou téléphone',
                            hintText: '07 07 12 34 56 ou nom@exemple.com',
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty)
                              ? 'Indiquez votre e-mail ou votre téléphone'
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          autofillHints: const [AutofillHints.password],
                          forceErrorText: form.fieldError('password'),
                          onChanged: (_) => controller.clearFieldError('password'),
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            suffixIcon: IconButton(
                              tooltip: _obscure ? 'Afficher' : 'Masquer',
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (value) => (value == null || value.isEmpty) ? 'Indiquez votre mot de passe' : null,
                        ),
                        if (message != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: AppRadius.mdAll),
                            child: Text(message, style: text.bodyMedium?.copyWith(color: scheme.onErrorContainer)),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          onPressed: form.isSubmitting ? null : _submit,
                          child: form.isSubmitting
                              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Se connecter'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Pas encore de compte pro ? Créez-le dans l’application mobile PLAN SHAP '
                          '(type de compte « Établissement » ou « Organisateur »), puis connectez-vous ici.',
                          style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
