import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../application/auth_controllers.dart';
import 'auth_widgets.dart';
import 'google_widgets.dart';

/// /auth/login : e-mail ou téléphone + mot de passe (champ `identifier` du backend).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // Succès : la session change et le router ramène à la page d'origine
    await ref.read(loginControllerProvider.notifier).submit(identifier: _identifier.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);
    final message = form.generalMessage;

    return AuthScaffold(
      title: 'Bon retour !',
      subtitle: 'Connectez-vous avec votre e-mail ou votre numéro de téléphone.',
      children: [
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _identifier,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.username, AutofillHints.email, AutofillHints.telephoneNumber],
                  textInputAction: TextInputAction.next,
                  forceErrorText: form.fieldError('identifier'),
                  onChanged: (_) => controller.clearFieldError('identifier'),
                  decoration: const InputDecoration(
                    labelText: 'E-mail ou téléphone',
                    hintText: '07 07 12 34 56 ou nom@exemple.com',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Indiquez votre e-mail ou votre téléphone' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  controller: _password,
                  errorText: form.fieldError('password'),
                  onChanged: (_) => controller.clearFieldError('password'),
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        if (message != null) ...[const SizedBox(height: AppSpacing.lg), FormErrorBanner(message: message)],
        const SizedBox(height: AppSpacing.xl),
        SubmitButton(label: 'Se connecter', loading: form.isSubmitting, onPressed: _submit),
        const SizedBox(height: AppSpacing.lg),
        const GoogleButton(),
        AuthSwitchLink(
          question: 'Pas encore de compte ?',
          action: 'Créer un compte',
          onPressed: () => context.pushReplacement(authLocation(context, Routes.register)),
        ),
      ],
    );
  }
}
