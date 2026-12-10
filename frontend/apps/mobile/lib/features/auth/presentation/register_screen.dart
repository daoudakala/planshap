import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../application/auth_controllers.dart';
import 'auth_widgets.dart';
import 'google_widgets.dart';

/// /auth/register : 1) type de compte, 2) formulaire. L'inscription connecte directement.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  AccountType? _type;

  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final type = _type;
    if (type == null) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(registerControllerProvider.notifier)
        .submit(
          accountType: type,
          fullName: _fullName.text,
          phone: normalizeCiPhone(_phone.text),
          email: _email.text,
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final type = _type;
    // Étape 2 : « retour » ramène au choix du type sans quitter l'écran
    return PopScope(
      canPop: type == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _type = null);
      },
      child: type == null ? _buildTypeStep(context) : _buildForm(context, type),
    );
  }

  Widget _buildTypeStep(BuildContext context) => AuthScaffold(
    title: 'Créer un compte',
    subtitle: 'Étape 1 sur 2 · Quel type de compte ?',
    children: [
      for (final type in AccountType.values) ...[
        _AccountTypeCard(type: type, onTap: () => setState(() => _type = type)),
        const SizedBox(height: AppSpacing.md),
      ],
      const SizedBox(height: AppSpacing.sm),
      const GoogleButton(),
      const SizedBox(height: AppSpacing.sm),
      AuthSwitchLink(
        question: 'Déjà un compte ?',
        action: 'Se connecter',
        onPressed: () => context.pushReplacement(authLocation(context, Routes.login)),
      ),
    ],
  );

  Widget _buildForm(BuildContext context, AccountType type) {
    final form = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final message = form.generalMessage ?? form.fieldError('account_type');

    return AuthScaffold(
      title: 'Vos informations',
      subtitle: 'Étape 2 sur 2 · Compte ${type.label}',
      children: [
        if (type != AccountType.visitor) ...[
          FormInfoBanner(
            icon: Icons.storefront_outlined,
            message: type == AccountType.establishment
                ? "Après l'inscription, vous gérerez votre établissement depuis l'espace PLAN SHAP Business, sur le web."
                : "Après l'inscription, vous gérerez vos événements et votre billetterie depuis l'espace PLAN SHAP Business, sur le web.",
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _fullName,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  forceErrorText: form.fieldError('full_name'),
                  onChanged: (_) => controller.clearFieldError('full_name'),
                  decoration: const InputDecoration(labelText: 'Nom complet', hintText: 'Awa Koné'),
                  validator: (value) =>
                      (value == null || value.trim().length < 2) ? 'Indiquez votre nom complet' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                PhoneField(
                  controller: _phone,
                  errorText: form.fieldError('phone'),
                  onChanged: (_) => controller.clearFieldError('phone'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  forceErrorText: form.fieldError('email'),
                  onChanged: (_) => controller.clearFieldError('email'),
                  decoration: const InputDecoration(labelText: 'E-mail (facultatif)', hintText: 'nom@exemple.com'),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return null;
                    return isValidEmail(email) ? null : 'Adresse e-mail invalide';
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  controller: _password,
                  isNewPassword: true,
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
        SubmitButton(label: 'Créer mon compte', loading: form.isSubmitting, onPressed: _submit),
      ],
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({required this.type, required this.onTap});

  final AccountType type;
  final VoidCallback onTap;

  IconData get _icon => switch (type) {
    AccountType.visitor => Icons.explore_outlined,
    AccountType.establishment => Icons.storefront_outlined,
    AccountType.organizer => Icons.celebration_outlined,
  };

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.lgAll,
      side: const BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      onTap: onTap,
      customBorder: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Icon(_icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.label, style: AppTypography.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(type.description, style: AppTypography.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
          ],
        ),
      ),
    ),
  );
}
