import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

/// Listes infinies de l'onglet Favoris (compte requis : l'écran est derrière RequireAccount).
/// Rechargées à la connexion / déconnexion, et quand un favori est AJOUTÉ ailleurs.
/// Un favori retiré reste affiché (cœur vide) jusqu'au prochain rafraîchissement.

class FavoriteSpaces extends PagedNotifier<SpaceSummary> {
  @override
  PagedState<SpaceSummary> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<SpaceSummary>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(favoritesRepositoryProvider).spaces(page: request, cancelToken: cancelToken);
}

class FavoriteEvents extends PagedNotifier<EventSummary> {
  @override
  PagedState<EventSummary> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<EventSummary>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(favoritesRepositoryProvider).events(page: request, cancelToken: cancelToken);
}

class FavoriteAnnouncements extends PagedNotifier<AnnouncementSummary> {
  @override
  PagedState<AnnouncementSummary> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    return super.build();
  }

  @override
  Future<Paginated<AnnouncementSummary>> fetch(PageRequest request, CancelToken cancelToken) =>
      ref.read(favoritesRepositoryProvider).announcements(page: request, cancelToken: cancelToken);
}

final favoriteSpacesProvider = NotifierProvider<FavoriteSpaces, PagedState<SpaceSummary>>(FavoriteSpaces.new);

final favoriteEventsProvider = NotifierProvider<FavoriteEvents, PagedState<EventSummary>>(FavoriteEvents.new);

final favoriteAnnouncementsProvider = NotifierProvider<FavoriteAnnouncements, PagedState<AnnouncementSummary>>(
  FavoriteAnnouncements.new,
);
