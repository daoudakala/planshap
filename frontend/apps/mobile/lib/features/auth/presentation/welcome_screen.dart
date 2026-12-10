import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import 'auth_widgets.dart';
import 'google_widgets.dart';

/// /auth : point d'entrée (route à compte demandée sans être connecté).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: const Icon(Icons.place_rounded, size: 40, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'PLAN SHAP',
                  textAlign: TextAlign.center,
                  style: AppTypography.display.copyWith(color: AppColors.primary, letterSpacing: 1),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  "Découvrez les meilleurs lieux et événements de Côte d'Ivoire, "
                  'et réservez vos billets en quelques secondes.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => context.push(authLocation(context, Routes.login)),
                  child: const Text('Se connecter'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => context.push(authLocation(context, Routes.register)),
                  child: const Text('Créer un compte'),
                ),
                const SizedBox(height: AppSpacing.md),
                const GoogleButton(),
                TextButton(
                  onPressed: () => continueAsGuest(context),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                  child: const Text('Continuer sans compte'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
