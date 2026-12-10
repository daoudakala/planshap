import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/system_screens.dart';

/// Badge de statut d'un lieu (couleur de marque une fois publié).
class SpaceStatusBadge extends StatelessWidget {
  const SpaceStatusBadge({super.key, required this.status});

  final SpaceStatus status;

  @override
  Widget build(BuildContext context) => status == SpaceStatus.published
      ? StatusBadge(label: status.label, tone: BadgeTone.brand, dense: true)
      : StatusBadge(label: status.label, dense: true);
}

/// /spaces : mes lieux, en grille de cartes.
class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(mySpacesProvider);
    final page = async.value;

    Widget body;
    if (page != null) {
      body = page.items.isEmpty
          ? EmptyState(
              icon: Icons.storefront_outlined,
              title: 'Aucun lieu pour l’instant',
              message: 'Créez la fiche de votre établissement : elle sera publiée après validation.',
              actionLabel: 'Créer mon premier lieu',
              onAction: () => context.go(Routes.spaceNew),
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(mySpacesProvider.future),
              child: GridView.extent(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
                maxCrossAxisExtent: 340,
                mainAxisSpacing: AppSpacing.lg,
                crossAxisSpacing: AppSpacing.lg,
                childAspectRatio: 0.92,
                children: [for (final space in page.items) _SpaceCard(space: space)],
              ),
            );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(mySpacesProvider),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Mes lieux',
          subtitle: 'Les fiches de vos établissements dans PLAN SHAP.',
          actions: [
            FilledButton.icon(
              onPressed: () => context.go(Routes.spaceNew),
              icon: const Icon(Icons.add),
              label: const Text('Nouveau lieu'),
            ),
          ],
        ),
        Expanded(child: body),
      ],
    );
  }
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard({required this.space});

  final SpaceBusiness space;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final summary = space.summary;
    final location = summary.communeName == null ? summary.cityName : '${summary.communeName}, ${summary.cityName}';
    final placeholder = ColoredBox(
      color: AppColors.primarySoft,
      child: Center(
        child: Icon(Icons.storefront_outlined, color: AppColors.primary, size: AppSizes.avatarMd),
      ),
    );

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: const BorderSide(color: AppColors.divider),
      ),
      child: InkWell(
        onTap: () => context.go(Routes.space(space.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: summary.coverUrl == null
                  ? placeholder
                  : Image.network(summary.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      space.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(location, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        SpaceStatusBadge(status: space.status),
                        const Spacer(),
                        const Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${space.viewCount}', style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                    if (space.rejectionReason case final reason?) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        reason,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
