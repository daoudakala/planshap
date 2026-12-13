import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/contact_actions.dart';
import '../../../shared/detail_scaffold.dart';
import '../../../shared/external_actions.dart';
import '../../../shared/opening_hours.dart';
import '../../../shared/presentation_video.dart';
import '../../../shared/favorite_action.dart';
import '../../reviews/presentation/review_widgets.dart';

/// Fiche lieu (GET /spaces/{slug}), publique.
class SpaceDetailScreen extends ConsumerWidget {
  const SpaceDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spaceDetailProvider(slug);
    return DetailView<SpaceDetail>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      notFoundTitle: 'Lieu introuvable',
      builder: (context, space) => _SpaceDetailBody(space: space, onRefresh: () => ref.refresh(provider.future)),
    );
  }
}

String _rating(num value) => value.toStringAsFixed(1).replaceAll('.', ',');

class _SpaceDetailBody extends ConsumerWidget {
  const _SpaceDetailBody({required this.space, required this.onRefresh});

  final SpaceDetail space;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = space.summary;
    final text = Theme.of(context).textTheme;
    final actions = ref.read(externalActionsProvider);

    final gallery = space.sortedGallery.map((m) => m.url).toList();
    final images = gallery.isNotEmpty ? gallery : [?s.coverUrl];

    final place = [?space.neighborhoodName, ?s.communeName, s.cityName].join(', ');

    final openNow = s.isOpenNow;
    final coordinates = space.coordinates;

    return DetailPage(
      images: images,
      shareUrl: space.shareUrl,
      shareTitle: s.name,
      favorite: FavoriteOverlayButton(kind: FavoriteKind.space, id: s.id, serverValue: s.isFavorite),
      onRefresh: onRefresh,
      bottomBar: _bottomBar(context, actions),
      children: [
        DetailHeading(
          overline: s.typeName ?? s.category.name,
          title: s.name,
          badges: [
            if (s.ratingCount > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.warning),
                  const SizedBox(width: AppSpacing.xxs),
                  Text('${_rating(s.ratingAvg)} (${s.ratingCount} avis)', style: text.bodySmall),
                ],
              ),
            if (openNow != null)
              Text(
                openNow ? 'Ouvert maintenant' : 'Fermé',
                style: text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: openNow ? AppColors.success : AppColors.textSecondary,
                ),
              ),
            if (s.isFeatured) const StatusBadge(label: 'À la une', tone: BadgeTone.brand, dense: true),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ContactActions(
          phone: space.phone,
          whatsapp: space.whatsapp,
          website: space.website,
          coordinates: coordinates,
          placeLabel: s.name,
        ),
        const SizedBox(height: AppSpacing.sm),
        DetailInfoRow(
          icon: Icons.place_outlined,
          title: space.address ?? place,
          subtitle: space.address == null ? null : place,
          onTap: coordinates == null ? null : () => actions.directions(coordinates, label: s.name),
        ),
        if (space.video case final video?)
          PresentationVideoSection(video: video, posterUrl: s.coverUrl, title: s.name),
        if (space.description case final description? when description.trim().isNotEmpty)
          DetailSection(title: 'À propos', child: ExpandableText(description)),
        if (space.openingHours.isNotEmpty || space.openingSummary != null)
          DetailSection(
            title: 'Horaires',
            child: OpeningHoursSection(space: space),
          ),
        if (space.services.isNotEmpty)
          DetailSection(
            title: 'Services',
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final service in space.services) Chip(label: Text(service.name))],
            ),
          ),
        // Lot 3b : « Événements à venir ici » et « Annonces du lieu ».
        SpaceReviewsSection(spaceId: s.id, slug: s.slug, spaceName: s.name),
      ],
    );
  }

  Widget? _bottomBar(BuildContext context, ExternalActions actions) {
    final phone = space.phone;
    final coordinates = space.coordinates;
    if (phone == null && coordinates == null) return null;

    return DetailActionBar(
      actions: [
        if (coordinates != null)
          OutlinedButton.icon(
            onPressed: () => actions.directions(coordinates, label: space.summary.name),
            icon: const Icon(Icons.directions_outlined),
            label: const Text('Y aller'),
          ),
        if (phone != null)
          FilledButton.icon(
            onPressed: () => actions.call(phone),
            icon: const Icon(Icons.call_outlined),
            label: const Text('Appeler'),
          ),
      ],
    );
  }
}
