import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';

/// Page d'origine transmise entre les écrans d'auth (`?from=`).
String? authFrom(BuildContext context) => GoRouterState.of(context).uri.queryParameters['from'];

/// Chemin d'un autre écran d'auth en gardant `from`.
String authLocation(BuildContext context, String path) {
  final from = authFrom(context);
  return from == null ? path : Routes.withFrom(path, from);
}

/// Numéro saisi → format envoyé au backend (qui normalise en E.164, région CI).
/// « 07 07 12 34 56 » → « +2250707123456 » ; « +33… » ou « 0033… » gardés comme numéros étrangers.
String normalizeCiPhone(String input) {
  final compact = input.replaceAll(RegExp(r'[\s.\-()]'), '');
  if (compact.startsWith('+')) return compact;
  if (compact.startsWith('00')) return '+${compact.substring(2)}';
  if (compact.startsWith('225') && compact.length == 13) return '+$compact';
  return '+225$compact';
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());

/// Mise en page commune des écrans d'auth.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AppTypography.headline),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle!, style: AppTypography.bodySmall),
                ],
                const SizedBox(height: AppSpacing.xl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Téléphone ivoirien par défaut (+225 affiché).
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.phone,
    autofillHints: const [AutofillHints.telephoneNumber],
    textInputAction: textInputAction,
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')), LengthLimitingTextInputFormatter(20)],
    forceErrorText: errorText,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    decoration: const InputDecoration(labelText: 'Téléphone', hintText: '07 07 12 34 56', prefixText: '+225 '),
    validator: (value) {
      final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return 'Indiquez votre numéro de téléphone';
      if (digits.length < 8) return 'Numéro incomplet';
      return null;
    },
  );
}

/// Mot de passe avec bouton afficher / masquer.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Mot de passe',
    this.isNewPassword = false,
    this.errorText,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;

  /// Création de compte : le gestionnaire de mots de passe propose d'en générer un.
  final bool isNewPassword;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _obscure,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [widget.isNewPassword ? AutofillHints.newPassword : AutofillHints.password],
    textInputAction: widget.textInputAction,
    forceErrorText: widget.errorText,
    onChanged: widget.onChanged,
    onFieldSubmitted: widget.onFieldSubmitted,
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Afficher' : 'Masquer',
        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    ),
    validator: (value) => (value == null || value.isEmpty) ? 'Indiquez votre mot de passe' : null,
  );
}

/// Erreur générale (hors champs) au-dessus du bouton.
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(color: AppColors.errorSoft, borderRadius: AppRadius.mdAll),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline_rounded, size: AppSizes.iconMd, color: AppColors.error),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(message, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
        ),
      ],
    ),
  );
}

/// Information (ex. espace Business pour les comptes pro).
class FormInfoBanner extends StatelessWidget {
  const FormInfoBanner({super.key, required this.message, this.icon = Icons.info_outline_rounded});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(color: AppColors.infoSoft, borderRadius: AppRadius.mdAll),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSizes.iconMd, color: AppColors.info),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(message, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
        ),
      ],
    ),
  );
}

/// Bouton principal avec indicateur d'envoi.
class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, required this.label, required this.loading, required this.onPressed});

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: loading ? null : onPressed,
    child: loading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.textTertiary),
          )
        : Text(label),
  );
}

/// « Pas encore de compte ? Créer un compte »
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.question, required this.action, required this.onPressed});

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(question, style: AppTypography.bodySmall),
      TextButton(onPressed: onPressed, child: Text(action)),
    ],
  );
}

/// Revenir à l'app sans compte.
void continueAsGuest(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.home);
  }
}
