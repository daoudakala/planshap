import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../location/application/zone_controller.dart';

/// Données de l'accueil (GET /home).
/// Rechargées quand la zone change ou quand on se connecte / déconnecte
/// (favoris propres au compte). Requête en cours annulée si elle est remplacée.
final homeProvider = FutureProvider<HomeData>((ref) {
  final zone = ref.watch(zoneProvider.select((s) => s.zone));
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));

  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);

  return ref
      .watch(feedRepositoryProvider)
      .home(
        lat: zone.latitude,
        lng: zone.longitude,
        cityId: zone.cityId,
        communeId: zone.communeId,
        cancelToken: cancelToken,
      );
});
