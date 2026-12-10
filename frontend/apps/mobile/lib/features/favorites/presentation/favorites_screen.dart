import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/model_cards.dart';
import '../application/favorite_lists.dart';
import '../application/favorites_controller.dart';

/// Onglet Favoris : Lieux · Événements · Annonces (villes plus tard).
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  static const _kinds = [FavoriteKind.space, FavoriteKind.event, FavoriteKind.announcement];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(favoritesSummaryProvider).value;

    String tabLabel(FavoriteKind kind) {
      final count = summary?.countFor(kind) ?? 0;
      return count > 0 ? '${kind.label} ($count)' : kind.label;
    }

    return DefaultTabController(
      length: _kinds.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favoris'),
          bottom: TabBar(tabs: [for (final kind in _kinds) Tab(text: tabLabel(kind))]),
        ),
        body: TabBarView(
          children: [
            _FavoriteList<SpaceSummary>(
              provider: favoriteSpacesProvider,
              itemBuilder: (context, space) => spaceCardFor(context, space, width: double.infinity),
              emptyTitle: 'Aucun lieu favori',
              emptyMessage: "Touchez le cœur d'un lieu pour le retrouver ici.",
              exploreTab: 'spaces',
            ),
            _FavoriteList<EventSummary>(
              provider: favoriteEventsProvider,
              itemBuilder: (context, event) => eventCardFor(context, event, width: double.infinity),
              emptyTitle: 'Aucun événement favori',
              emptyMessage: "Touchez le cœur d'un événement pour le retrouver ici.",
              exploreTab: 'events',
            ),
            _FavoriteList<AnnouncementSummary>(
              provider: favoriteAnnouncementsProvider,
              itemBuilder: (context, announcement) =>
                  announcementCardFor(context, announcement, width: double.infinity),
              emptyTitle: 'Aucune annonce favorite',
              emptyMessage: "Touchez le cœur d'une annonce pour la retrouver ici.",
              exploreTab: 'feed',
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteList<T> extends ConsumerWidget {
  const _FavoriteList({
    required this.provider,
    required this.itemBuilder,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.exploreTab,
  });

  final NotifierProvider<PagedNotifier<T>, PagedState<T>> provider;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyTitle;
  final String emptyMessage;
  final String exploreTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    if (state.isFirstLoad) return const LoadingState();
    if (state.hasFirstPageError) {
      return ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);
    }
    if (state.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: Icons.favorite_border,
        actionLabel: 'Explorer',
        onAction: () => context.go(Routes.exploreWith(tab: exploreTab)),
      );
    }

    final items = state.items;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(favoritesSummaryProvider);
        await notifier.refresh();
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 600 && !state.hasMoreError) notifier.loadMore();
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
          itemBuilder: (context, index) {
            if (index < items.length) return itemBuilder(context, items[index]);
            if (state.isLoadingMore) {
              return const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingState());
            }
            if (state.hasMoreError) {
              return Center(
                child: TextButton.icon(
                  onPressed: notifier.loadMore,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
