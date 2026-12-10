import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../application/google_auth.dart';
import 'auth_widgets.dart';

/// Séparateur « ou » entre e-mail/téléphone et Google.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider()),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text('ou', style: AppTypography.caption),
      ),
      const Expanded(child: Divider()),
    ],
  );
}

/// « Continuer avec Google » (masqué si Google n'est pas configuré).
class GoogleButton extends ConsumerWidget {
  const GoogleButton({super.key, this.withDivider = true});

  /// Ajoute le séparateur « ou » au-dessus du bouton.
  final bool withDivider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(googleAuthServiceProvider).isAvailable) {
      return const SizedBox.shrink();
    }

    final form = ref.watch(googleSignInControllerProvider);
    final message = form.generalMessage;

    Future<void> onPressed() async {
      final outcome = await ref.read(googleSignInControllerProvider.notifier).signIn();
      if (outcome == GoogleSignInOutcome.needsPhone && context.mounted) {
        await context.push(authLocation(context, Routes.authPhone));
      }
      // signedIn : le router ramène à la page d'origine
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (withDivider) ...[const OrDivider(), const SizedBox(height: AppSpacing.md)],
        OutlinedButton.icon(
          onPressed: form.isSubmitting ? null : onPressed,
          icon: form.isSubmitting
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.account_circle_outlined),
          label: const Text('Continuer avec Google'),
        ),
        if (message != null) ...[const SizedBox(height: AppSpacing.sm), FormErrorBanner(message: message)],
      ],
    );
  }
}

/// /auth/phone : 1er passage avec Google, le backend exige un téléphone (phone_required).
class GooglePhoneScreen extends ConsumerStatefulWidget {
  const GooglePhoneScreen({super.key});

  @override
  ConsumerState<GooglePhoneScreen> createState() => _GooglePhoneScreenState();
}

class _GooglePhoneScreenState extends ConsumerState<GooglePhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  AccountType _type = AccountType.visitor;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(googleSignInControllerProvider.notifier)
        .completeWithPhone(accountType: _type, phone: normalizeCiPhone(_phone.text));
  }

  @override
  Widget build(BuildContext context) {
    // Arrivée sans passage par Google (lien direct, app relancée) : rien à finaliser
    if (ref.watch(pendingGoogleSignInProvider) == null) {
      return AuthScaffold(
        title: 'Connexion Google',
        subtitle: 'Cette étape a expiré. Reprenez la connexion avec Google.',
        children: [
          FilledButton(
            onPressed: () => context.pushReplacement(authLocation(context, Routes.login)),
            child: const Text('Revenir à la connexion'),
          ),
        ],
      );
    }

    final form = ref.watch(googleSignInControllerProvider);
    final controller = ref.read(googleSignInControllerProvider.notifier);
    final message = form.generalMessage;

    return AuthScaffold(
      title: 'Dernière étape',
      subtitle: 'Pour finaliser votre compte, indiquez votre numéro de téléphone.',
      children: [
        Text('Type de compte', style: AppTypography.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        ChipWrap<AccountType>(
          multiSelect: false,
          items: [for (final type in AccountType.values) FilterChipItem(value: type, label: type.label)],
          selected: {_type},
          // Sélection unique obligatoire : re-toucher le chip actif ne le désélectionne pas
          onChanged: (selection) {
            if (selection.isNotEmpty) setState(() => _type = selection.first);
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(_type.description, style: AppTypography.bodySmall),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: PhoneField(
            controller: _phone,
            textInputAction: TextInputAction.done,
            errorText: form.fieldError('phone'),
            onChanged: (_) => controller.clearFieldError('phone'),
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
        if (message != null) ...[const SizedBox(height: AppSpacing.lg), FormErrorBanner(message: message)],
        const SizedBox(height: AppSpacing.xl),
        SubmitButton(label: 'Continuer', loading: form.isSubmitting, onPressed: _submit),
      ],
    );
  }
}
