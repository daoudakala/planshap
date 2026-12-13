import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/system_screens.dart';
import 'organizer_dashboard.dart';
import 'organizers_screen.dart';

/// Chargement commun aux pages d'un organisateur : 404 / 403 → « introuvable ».
class OrganizerLoader extends ConsumerWidget {
  const OrganizerLoader({super.key, required this.organizerId, required this.title, required this.builder});

  final String organizerId;
  final String title;
  final Widget Function(BuildContext context, OrganizerBusiness organizer) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myOrganizerProvider(organizerId));
    final organizer = async.value;
    if (organizer != null) return builder(context, organizer);

    if (async.hasError) {
      final error = async.error;
      final missing = error is ApiException && (error.isNotFound || error.isForbidden);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(title: title),
          Expanded(
            child: missing
                ? EmptyState(
                    icon: Icons.groups_outlined,
                    title: 'Organisateur introuvable',
                    message: 'Cet organisateur n’existe pas ou vous ne faites pas partie de son équipe.',
                    actionLabel: 'Mes organisateurs',
                    onAction: () => context.go(Routes.organizersList),
                  )
                : ErrorState(
                    message: error is ApiException ? error.userMessage : null,
                    onRetry: () => ref.invalidate(myOrganizerProvider(organizerId)),
                  ),
          ),
        ],
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// /o/:orgId : tableau de bord (statistiques de la période ?days=…, vérification, raccourcis).
/// Contrôleur : pas de statistiques (refus du backend), seulement la vérification et les raccourcis.
class OrganizerHomeScreen extends StatelessWidget {
  const OrganizerHomeScreen({super.key, required this.organizerId, this.days = defaultStatsDays});

  final String organizerId;
  final int days;

  @override
  Widget build(BuildContext context) => OrganizerLoader(
    organizerId: organizerId,
    title: 'Tableau de bord',
    builder: (context, organizer) => _Home(organizer: organizer, days: days),
  );
}

class _Home extends StatelessWidget {
  const _Home({required this.organizer, required this.days});

  final OrganizerBusiness organizer;
  final int days;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final role = organizer.myRole;
    final levels = VerificationLevel.values.where((l) => l != VerificationLevel.unknown);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: organizer.name, subtitle: role?.label ?? 'Administrateur PLAN SHAP'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: role.canManage ? 1200 : formMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (organizer.status == OrganizerStatus.suspended)
                      StatusBanner(
                        title: 'Organisateur suspendu',
                        description: 'Création et publication d’événements, et vente de billets, sont bloquées.',
                        alert: true,
                        lines: [if (organizer.suspensionReason case final reason?) 'Motif : $reason'],
                      ),
                    if (role.canManage) OrganizerDashboardSection(organizerId: organizer.id, days: days),
                    FormSection(
                      title: 'Vérification',
                      subtitle: organizer.canSellTickets
                          ? 'Vente de billets payants autorisée.'
                          : 'Vente de billets payants : à partir du niveau 4. Les événements gratuits restent possibles.',
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: VerificationBadge(level: organizer.verificationLevel),
                        ),
                        for (final level in levels)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                organizer.verificationLevel.value >= level.value
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: AppSizes.iconMd,
                                color: organizer.verificationLevel.value >= level.value
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Niveau ${level.value} · ${level.label}',
                                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    Text(level.description, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        if (organizer.verificationNote case final note?)
                          Text('Note de l’équipe PLAN SHAP : $note', style: text.bodyMedium),
                      ],
                    ),
                    FormSection(
                      title: 'Raccourcis',
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            if (role.canManage)
                              OutlinedButton.icon(
                                onPressed: () => context.go(Routes.organizerEvents(organizer.id)),
                                icon: const Icon(Icons.event_outlined),
                                label: const Text('Événements'),
                              ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(Routes.organizerTeam(organizer.id)),
                              icon: const Icon(Icons.group_outlined),
                              label: const Text('Équipe'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(Routes.organizerProfile(organizer.id)),
                              icon: const Icon(Icons.badge_outlined),
                              label: Text(role.canManage ? 'Modifier le profil' : 'Voir le profil'),
                            ),
                          ],
                        ),
                        if (!role.canManage)
                          Text(
                            'En tant que contrôleur, vous vérifiez les billets à l’entrée avec l’application mobile '
                            'PLAN SHAP (Profil › Espace pro › Contrôler les billets).',
                            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}