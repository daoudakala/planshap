import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'detail_scaffold.dart';
import 'model_cards.dart';

const _relatedPage = PageRequest(limit: 6);

/// Événements d'un lieu (fiche lieu › « Événements à venir ici »).
final spaceEventsProvider = FutureProvider.autoDispose.family<List<EventSummary>, String>((ref, spaceId) async {
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  final page = await ref
      .watch(eventsRepositoryProvider)
      .search(
        SearchFilters(spaceId: spaceId),
        page: _relatedPage,
        cancelToken: cancelToken,
      );
  return page.items;
});

/// Annonces d'un lieu (fiche lieu › « Annonces du lieu »).
final spaceAnnouncementsProvider = FutureProvider.autoDispose.family<List<AnnouncementSummary>, String>((
  ref,
  spaceId,
) async {
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  final page = await ref
      .watch(announcementsRepositoryProvider)
      .search(
        SearchFilters(spaceId: spaceId),
        page: _relatedPage,
        cancelToken: cancelToken,
      );
  return page.items;
});

/// Sections liées d'un lieu. Discrètes : rien n'est affiché pendant le chargement,
/// en cas d'erreur ou si la liste est vide (la fiche reste utilisable).
class SpaceRelatedSections extends ConsumerWidget {
  const SpaceRelatedSections({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(spaceEventsProvider(spaceId)).value ?? const [];
    final announcements = ref.watch(spaceAnnouncementsProvider(spaceId)).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (events.isNotEmpty)
          DetailSection(
            title: 'Événements à venir ici',
            child: _Row(children: [for (final e in events) eventCardFor(context, e)]),
          ),
        if (announcements.isNotEmpty)
          DetailSection(
            title: 'Annonces du lieu',
            child: _Row(children: [for (final a in announcements) announcementCardFor(context, a)]),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: AppSpacing.md), children[i]],
      ],
    ),
  );
}
