import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../router/router.dart';

/// true si connecté ; sinon feuille « Connexion requise » (retour ici après connexion,
/// sans exécuter l'action automatiquement) et false.
Future<bool> ensureSignedIn(
  BuildContext context,
  WidgetRef ref, {
  required String message,
  String title = 'Connexion requise',
  IconData icon = Icons.lock_outline,
}) async {
  if (ref.read(sessionProvider) is SessionSignedIn) return true;

  final from = GoRouterState.of(context).uri.toString();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final text = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(icon, size: AppSizes.avatarMd, color: AppColors.primary),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(Uri(path: Routes.auth, queryParameters: {'from': from}).toString());
                },
                child: const Text('Se connecter'),
              ),
              TextButton(onPressed: () => Navigator.of(sheetContext).pop(), child: const Text('Plus tard')),
            ],
          ),
        ),
      );
    },
  );
  return false;
}
