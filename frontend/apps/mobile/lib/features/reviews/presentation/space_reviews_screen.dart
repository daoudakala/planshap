import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../application/review_actions.dart';
import 'review_widgets.dart';

/// Tous les avis d'un lieu (/spaces/:slug/reviews). L'id du lieu vient de sa fiche.
class SpaceReviewsScreen extends ConsumerWidget {
  const SpaceReviewsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(spaceDetailProvider(slug));
    final space = detail.value;

    return Scaffold(
      appBar: AppBar(title: Text(space == null ? 'Avis' : 'Avis · ${space.summary.name}')),
      body: space != null
          ? _ReviewsBody(spaceId: space.summary.id, slug: slug, spaceName: space.summary.name)
          : detail.hasError
          ? ErrorState(onRetry: () => ref.invalidate(spaceDetailProvider(slug)))
          : const LoadingState(),
    );
  }
}

class _ReviewsBody extends ConsumerWidget {
  const _ReviewsBody({required this.spaceId, required this.slug, required this.spaceName});

  final String spaceId;
  final String slug;
  final String spaceName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final header = ref.watch(spaceReviewsProvider(spaceId)).value;
    final listProvider = spaceReviewListProvider(spaceId);
    final state = ref.watch(listProvider);
    final notifier = ref.read(listProvider.notifier);
    final mine = header?.myReview;

    if (state.hasFirstPageError) return ErrorState(message: state.error?.userMessage, onRetry: notifier.refresh);

    final items = state.items;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(spaceReviewsProvider(spaceId));
        await notifier.refresh();
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 600 && !state.hasMoreError) notifier.loadMore();
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          children: [
            if (header != null && header.summary.count > 0) RatingSummaryView(summary: header.summary),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: () =>
                  openReviewEditor(context, ref, spaceId: spaceId, slug: slug, spaceName: spaceName, existing: mine),
              icon: Icon(mine == null ? Icons.rate_review_outlined : Icons.edit_outlined),
              label: Text(mine == null ? 'Donner mon avis' : 'Modifier mon avis'),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (mine != null) ReviewTile(review: mine, spaceId: spaceId, slug: slug, spaceName: spaceName),
            for (final review in items) ReviewTile(review: review, spaceId: spaceId, slug: slug, spaceName: spaceName),
            if (state.isFirstLoad || state.isLoadingMore)
              const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingState()),
            if (state.hasMoreError)
              Center(
                child: TextButton.icon(
                  onPressed: notifier.loadMore,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ),
            if (state.isEmpty && mine == null)
              const EmptyState(title: 'Aucun avis pour le moment', icon: Icons.rate_review_outlined),
          ],
        ),
      ),
    );
  }
}
