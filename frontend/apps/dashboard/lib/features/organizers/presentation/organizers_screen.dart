import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/system_screens.dart';

/// Badge du niveau de vérification (couleur de marque quand la vente payante est autorisée).
class VerificationBadge extends StatelessWidget {
  const VerificationBadge({super.key, required this.level});

  final VerificationLevel level;

  @override
  Widget build(BuildContext context) => level == VerificationLevel.sellingEnabled
      ? StatusBadge(label: 'Niveau ${level.value} · ${level.label}', tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: 'Niveau ${level.value} · ${level.label}', dense: true);
}

/// /o : mes organisateurs. Un seul → ouvert directement, sauf `?list=1` (choix explicite).
class OrganizersScreen extends ConsumerStatefulWidget {
  const OrganizersScreen({super.key, this.showList = false});

  final bool showList;

  @override
  ConsumerState<OrganizersScreen> createState() => _OrganizersScreenState();
}

class _OrganizersScreenState extends ConsumerState<OrganizersScreen> {
  bool _redirected = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myOrganizersProvider);
    final organizers = async.value;

    if (organizers != null && organizers.length == 1 && !widget.showList && !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.organizer(organizers.single.id));
      });
    }

    Widget body;
    if (organizers != null) {
      body = organizers.isEmpty
          ? EmptyState(
              icon: Icons.groups_outlined,
              title: 'Aucun organisateur',
              message: 'Créez votre profil organisateur pour publier des événements et vendre des billets.',
              actionLabel: 'Créer mon profil organisateur',
              onAction: () => context.go(Routes.organizerNew),
            )
          : GridView.extent(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
              maxCrossAxisExtent: 360,
              mainAxisSpacing: AppSpacing.lg,
              crossAxisSpacing: AppSpacing.lg,
              childAspectRatio: 2.1,
              children: [for (final organizer in organizers) _OrganizerCard(organizer: organizer)],
            );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(myOrganizersProvider),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Mes organisateurs',
          subtitle: 'Les structures dont vous faites partie, avec votre rôle.',
          actions: [
            FilledButton.icon(
              onPressed: () => context.go(Routes.organizerNew),
              icon: const Icon(Icons.add),
              label: const Text('Créer un organisateur'),
            ),
          ],
        ),
        Expanded(child: body),
      ],
    );
  }
}

class _OrganizerCard extends StatelessWidget {
  const _OrganizerCard({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll, side: const BorderSide(color: AppColors.divider)),
      child: InkWell(
        onTap: () => context.go(Routes.organizer(organizer.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: ImagePreview(url: organizer.logoUrl, aspectRatio: 1, icon: Icons.groups_outlined),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      organizer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      [organizer.myRole?.label ?? 'Administrateur', ?organizer.cityName].join(' · '),
                      style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        VerificationBadge(level: organizer.verificationLevel),
                        if (organizer.status == OrganizerStatus.suspended)
                          StatusBadge(label: organizer.status.label, dense: true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}