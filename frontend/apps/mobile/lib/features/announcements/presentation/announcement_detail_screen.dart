import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/contact_actions.dart';
import '../../../shared/detail_scaffold.dart';
import '../../../shared/external_actions.dart';
import '../../../shared/formatting.dart';
import '../../../shared/presentation_video.dart';
import '../../../shared/favorite_action.dart';

/// Fiche annonce (GET /announcements/{slug}), publique.
class AnnouncementDetailScreen extends ConsumerWidget {
  const AnnouncementDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = announcementDetailProvider(slug);
    return DetailView<AnnouncementDetail>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      notFoundTitle: 'Annonce introuvable',
      builder: (context, announcement) =>
          _AnnouncementDetailBody(announcement: announcement, onRefresh: () => ref.refresh(provider.future)),
    );
  }
}

class _AnnouncementDetailBody extends ConsumerWidget {
  const _AnnouncementDetailBody({required this.announcement, required this.onRefresh});

  final AnnouncementDetail announcement;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = announcement.summary;
    final actions = ref.read(externalActionsProvider);
    final period = formatAnnouncementPeriod(a.startsAt, a.endsAt);
    final price = a.displayPrice;

    void openSpace() => context.push(Routes.space(a.space.slug));

    final phone = announcement.phone;
    final whatsapp = announcement.whatsapp;

    return DetailPage(
      images: [?a.imageUrl],
      shareUrl: announcement.shareUrl,
      shareTitle: a.title,
      favorite: FavoriteOverlayButton(kind: FavoriteKind.announcement, id: a.id, serverValue: a.isFavorite),
      onRefresh: onRefresh,
      bottomBar: DetailActionBar(
        actions: [
          OutlinedButton.icon(
            onPressed: openSpace,
            icon: const Icon(Icons.storefront_outlined),
            label: const Text('Voir le lieu'),
          ),
          if (whatsapp != null)
            FilledButton.icon(
              onPressed: () => actions.whatsapp(whatsapp, message: 'Bonjour, au sujet de « ${a.title} »'),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Contacter'),
            )
          else if (phone != null)
            FilledButton.icon(
              onPressed: () => actions.call(phone),
              icon: const Icon(Icons.call_outlined),
              label: const Text('Appeler'),
            ),
        ],
      ),
      children: [
        DetailHeading(
          overline: a.type.label,
          title: a.title,
          badges: [
            if (a.isPast) const StatusBadge(label: 'Terminé', dense: true),
            if (a.isFeatured) const StatusBadge(label: 'À la une', tone: BadgeTone.brand, dense: true),
            for (final category in a.categories) StatusBadge(label: category.name, dense: true),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (period != null) DetailInfoRow(icon: Icons.event_available_outlined, title: period),
        if (price != null)
          DetailInfoRow(icon: Icons.sell_outlined, title: price == 0 ? 'Gratuit' : 'À partir de ${formatFcfa(price)}'),
        DetailInfoRow(
          icon: Icons.storefront_outlined,
          title: a.space.name,
          subtitle: announcement.address == null ? a.locationLabel : '${announcement.address} · ${a.locationLabel}',
          onTap: openSpace,
        ),
        const SizedBox(height: AppSpacing.md),
        ContactActions(
          phone: phone,
          whatsapp: whatsapp,
          coordinates: announcement.coordinates,
          placeLabel: a.space.name,
        ),
        if (announcement.video case final video?)
          PresentationVideoSection(video: video, posterUrl: a.imageUrl, title: a.title),
        if (announcement.description case final description? when description.trim().isNotEmpty)
          DetailSection(title: 'Détails', child: ExpandableText(description)),
      ],
    );
  }
}
