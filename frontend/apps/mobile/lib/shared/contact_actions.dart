import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'external_actions.dart';

/// Boutons Appeler · WhatsApp · Site web · Y aller. Seuls ceux qui ont une donnée
/// sont affichés ; rien du tout si aucune.
class ContactActions extends ConsumerWidget {
  const ContactActions({super.key, this.phone, this.whatsapp, this.website, this.coordinates, this.placeLabel});

  final String? phone;
  final String? whatsapp;
  final String? website;
  final Coordinates? coordinates;

  /// Nom affiché dans l'application de cartes.
  final String? placeLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(externalActionsProvider);

    Future<void> run(Future<bool> Function() action, String failure) async {
      final ok = await action();
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure)));
      }
    }

    final buttons = <Widget>[
      if (phone case final value?)
        _ContactButton(
          icon: Icons.call_outlined,
          label: 'Appeler',
          onTap: () => run(() => actions.call(value), "Impossible d'ouvrir le téléphone."),
        ),
      if (whatsapp case final value?)
        _ContactButton(
          icon: Icons.chat_outlined,
          label: 'WhatsApp',
          onTap: () => run(() => actions.whatsapp(value), "Impossible d'ouvrir WhatsApp."),
        ),
      if (website case final value?)
        _ContactButton(
          icon: Icons.language,
          label: 'Site web',
          onTap: () => run(() => actions.website(value), "Impossible d'ouvrir le site."),
        ),
      if (coordinates case final value?)
        _ContactButton(
          icon: Icons.directions_outlined,
          label: 'Y aller',
          onTap: () => run(() => actions.directions(value, label: placeLabel), "Impossible d'ouvrir l'itinéraire."),
        ),
    ];

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(children: [for (final b in buttons) Expanded(child: b)]);
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.avatarMd,
              height: AppSizes.avatarMd,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: Icon(icon, size: AppSizes.iconMd, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
