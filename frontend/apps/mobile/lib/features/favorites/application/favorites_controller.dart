import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'favorite_lists.dart';

enum FavoriteToggleResult { done, needsAccount, failed }

/// Choix faits pendant la session, par élément (`spaces:{id}` → true/false).
/// Un cœur affiche ce choix s'il existe, sinon le `isFavorite` renvoyé par le serveur :
/// toutes les cartes et fiches d'un même élément restent d'accord sans rechargement.
/// Remis à zéro à la connexion / déconnexion.
class FavoritesController extends Notifier<Map<String, bool>> {
  final _pending = <String>{};

  static String keyFor(FavoriteKind kind, String id) => '${kind.path}:$id';

  @override
  Map<String, bool> build() {
    ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    _pending.clear();
    return const {};
  }

  /// Mise à jour optimiste ; retour à l'état précédent si le serveur refuse.
  Future<FavoriteToggleResult> toggle(FavoriteKind kind, String id, {required bool current}) async {
    if (ref.read(sessionProvider) is! SessionSignedIn) return FavoriteToggleResult.needsAccount;

    final key = keyFor(kind, id);
    if (!_pending.add(key)) return FavoriteToggleResult.done; // appui répété pendant l'appel

    final target = !current;
    state = {...state, key: target};
    try {
      await ref.read(favoritesRepositoryProvider).set(kind, id, favorite: target);
      ref.invalidate(favoritesSummaryProvider);
      // Ajout : la liste de l'onglet Favoris est rechargée. Retrait : elle garde l'élément
      // (cœur vide) jusqu'au prochain rafraîchissement, pour permettre d'annuler.
      if (target) {
        switch (kind) {
          case FavoriteKind.space:
            ref.invalidate(favoriteSpacesProvider);
          case FavoriteKind.event:
            ref.invalidate(favoriteEventsProvider);
          case FavoriteKind.announcement:
            ref.invalidate(favoriteAnnouncementsProvider);
          case FavoriteKind.city:
            break;
        }
      }
      return FavoriteToggleResult.done;
    } on ApiException {
      if (ref.mounted) state = {...state, key: current};
      return FavoriteToggleResult.failed;
    } finally {
      _pending.remove(key);
    }
  }
}

final favoritesProvider = NotifierProvider<FavoritesController, Map<String, bool>>(FavoritesController.new);

/// État affiché d'un cœur : choix de la session, sinon valeur du serveur.
bool watchIsFavorite(WidgetRef ref, FavoriteKind kind, String id, {required bool server}) =>
    ref.watch(favoritesProvider.select((m) => m[FavoritesController.keyFor(kind, id)])) ?? server;

/// Compteurs (onglets Favoris, Profil). null sans compte.
final favoritesSummaryProvider = FutureProvider.autoDispose<FavoritesSummary?>((ref) {
  final signedIn = ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  if (!signedIn) return null;
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  return ref.watch(favoritesRepositoryProvider).summary(cancelToken: cancelToken);
});
