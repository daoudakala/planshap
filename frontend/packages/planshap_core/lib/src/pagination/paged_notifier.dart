import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/api_exception.dart';
import 'paginated.dart';

/// État d'une liste infinie.
class PagedState<T> {
  PagedState({
    List<T>? items,
    this.total = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  }) : items = items ?? List<T>.empty();

  final List<T> items;
  final int total;
  final bool hasMore;

  /// Chargement de la 1re page (ou rafraîchissement).
  final bool isLoading;

  /// Chargement de la page suivante (indicateur en bas de liste).
  final bool isLoadingMore;
  final ApiException? error;

  /// Squelettes plein écran.
  bool get isFirstLoad => isLoading && items.isEmpty;

  /// ErrorState plein écran.
  bool get hasFirstPageError => error != null && items.isEmpty;

  /// Erreur en bas de liste (« Réessayer »), les éléments déjà chargés restent affichés.
  bool get hasMoreError => error != null && items.isNotEmpty;

  /// EmptyState.
  bool get isEmpty => !isLoading && error == null && items.isEmpty;

  PagedState<T> copyWith({
    List<T>? items,
    int? total,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    ApiException? error,
    bool clearError = false,
  }) => PagedState<T>(
    items: items ?? this.items,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Liste infinie générique (résultats de recherche, favoris, billets…).
///
/// La sous-classe implémente [fetch]. Pour recharger quand les filtres changent,
/// elle surveille le provider de filtres dans build() :
///
/// ```dart
/// class EventResults extends PagedNotifier<EventCard> {
///   @override
///   PagedState<EventCard> build() {
///     ref.watch(eventFiltersProvider); // nouveau filtre → nouvelle 1re page
///     return super.build();
///   }
///
///   @override
///   Future<Paginated<EventCard>> fetch(PageRequest request, CancelToken cancelToken) =>
///       ref.read(eventsRepositoryProvider).search(ref.read(eventFiltersProvider), request, cancelToken);
/// }
/// ```
abstract class PagedNotifier<T> extends Notifier<PagedState<T>> {
  /// Taille des pages (max 100 côté backend).
  int get pageSize => PageRequest.defaultLimit;

  CancelToken? _cancelToken;

  /// Incrémenté à chaque rafraîchissement : une réponse d'une génération périmée est ignorée.
  int _generation = 0;

  @protected
  Future<Paginated<T>> fetch(PageRequest request, CancelToken cancelToken);

  @override
  PagedState<T> build() {
    // Reconstruction (filtres modifiés) ou abandon de l'écran : requête en cours annulée
    ref.onDispose(() => _cancelToken?.cancel());
    Future.microtask(refresh);
    return PagedState<T>(isLoading: true);
  }

  /// 1re page (ouverture, tirer-pour-rafraîchir, « Réessayer » plein écran).
  Future<void> refresh() async {
    _cancelToken?.cancel();
    final token = _cancelToken = CancelToken();
    final generation = ++_generation;
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );

    try {
      final page = await fetch(PageRequest(limit: pageSize), token);
      if (!ref.mounted || generation != _generation) return;
      state = PagedState<T>(
        items: page.items,
        total: page.total,
        hasMore: page.hasMore,
      );
    } on ApiException catch (error) {
      if (!ref.mounted || generation != _generation || error.isCancelled) {
        return;
      }
      state = state.copyWith(isLoading: false, error: error);
    }
  }

  /// Page suivante (fin de liste atteinte, ou « Réessayer » en bas de liste).
  Future<void> loadMore() async {
    final current = state;
    if (current.isLoading || current.isLoadingMore || !current.hasMore) return;

    final generation = _generation;
    final token = _cancelToken ??= CancelToken();
    state = current.copyWith(isLoadingMore: true, clearError: true);

    try {
      final page = await fetch(
        PageRequest(limit: pageSize, offset: current.items.length),
        token,
      );
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        items: [...state.items, ...page.items],
        total: page.total,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } on ApiException catch (error) {
      if (!ref.mounted || generation != _generation || error.isCancelled) {
        return;
      }
      state = state.copyWith(isLoadingMore: false, error: error);
    }
  }

  /// « Réessayer » : 1re page si rien n'est affiché, sinon la page suivante.
  Future<void> retry() => state.items.isEmpty ? refresh() : loadMore();

  /// Mise à jour locale d'un élément (favori optimiste, statut modifié…).
  void updateWhere(bool Function(T item) test, T Function(T item) update) {
    state = state.copyWith(
      items: [for (final item in state.items) test(item) ? update(item) : item],
    );
  }

  /// Retrait local (élément retiré des favoris, annonce supprimée…).
  void removeWhere(bool Function(T item) test) {
    final items = state.items.where((item) => !test(item)).toList();
    final removed = state.items.length - items.length;
    state = state.copyWith(
      items: items,
      total: (state.total - removed).clamp(0, 1 << 31),
    );
  }
}
