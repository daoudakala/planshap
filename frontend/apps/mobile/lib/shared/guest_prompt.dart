import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../router/router.dart';

/// Onglet réservé aux comptes : affiche [child] si connecté, sinon une invitation.
class RequireAccount extends ConsumerWidget {
  const RequireAccount({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
    required this.child,
  });

  final String title;
  final IconData icon;
  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(sessionProvider) is SessionSignedIn) return child;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: GuestPrompt(icon: icon, message: message),
    );
  }
}

/// Invitation à se connecter ; après connexion, retour à la page actuelle (`from`).
class GuestPrompt extends StatelessWidget {
  const GuestPrompt({
    super.key,
    required this.message,
    this.icon = Icons.lock_outline_rounded,
    this.title = 'Connectez-vous',
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final from = GoRouterState.of(context).uri.toString();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(title, style: AppTypography.title, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(message, style: AppTypography.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.push(Routes.withFrom(Routes.login, from)),
                  child: const Text('Se connecter'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.push(Routes.withFrom(Routes.register, from)),
                  child: const Text('Créer un compte'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
