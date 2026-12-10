import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import 'explore_filters.dart';

/// Listes infinies d'Explorer : chaque liste surveille les filtres de son onglet
/// (nouveau filtre → 1re page, requête précédente annulée) et le statut connecté (is_favorite).

class SpaceResults extends PagedNotifier<SpaceSummary> {
  @override
  PagedState<SpaceSummary> build() {
    ref.watch(exploreFiltersProvider(ExploreTab.spaces));
    ref.watch(sessionProvider.select((session) => session is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<SpaceSummary>> fetch(PageRequest request, CancelToken cancelToken) => ref
      .read(spacesRepositoryProvider)
      .search(ref.read(exploreFiltersProvider(ExploreTab.spaces)), page: request, cancelToken: cancelToken);
}

class EventResults extends PagedNotifier<EventSummary> {
  @override
  PagedState<EventSummary> build() {
    ref.watch(exploreFiltersProvider(ExploreTab.events));
    ref.watch(sessionProvider.select((session) => session is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<EventSummary>> fetch(PageRequest request, CancelToken cancelToken) => ref
      .read(eventsRepositoryProvider)
      .search(ref.read(exploreFiltersProvider(ExploreTab.events)), page: request, cancelToken: cancelToken);
}

/// Onglet « Annonces » : flux unifié (événements + annonces).
class FeedResults extends PagedNotifier<FeedCard> {
  @override
  PagedState<FeedCard> build() {
    ref.watch(exploreFiltersProvider(ExploreTab.feed));
    ref.watch(sessionProvider.select((session) => session is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<FeedCard>> fetch(PageRequest request, CancelToken cancelToken) => ref
      .read(feedRepositoryProvider)
      .feed(ref.read(exploreFiltersProvider(ExploreTab.feed)), page: request, cancelToken: cancelToken);
}

final spaceResultsProvider = NotifierProvider<SpaceResults, PagedState<SpaceSummary>>(SpaceResults.new);

final eventResultsProvider = NotifierProvider<EventResults, PagedState<EventSummary>>(EventResults.new);

final feedResultsProvider = NotifierProvider<FeedResults, PagedState<FeedCard>>(FeedResults.new);
