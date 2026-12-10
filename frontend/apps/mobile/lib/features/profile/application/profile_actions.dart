import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../tickets/application/my_tickets.dart';
import '../../scan/application/scan_controller.dart';
import '../../notifications/application/push_service.dart';

/// Nombre de billets à venir (compteur du Profil).
final upcomingTicketCountProvider = FutureProvider.autoDispose<int>((ref) async {
  if (!ref.watch(sessionProvider.select((s) => s is SessionSignedIn))) return 0;
  final page = await ref
      .watch(ticketingRepositoryProvider)
      .myTickets(scope: TicketScope.upcoming, page: const PageRequest(limit: 1));
  return page.total;
});

/// Nombre de commandes (compteur du Profil).
final orderCountProvider = FutureProvider.autoDispose<int>((ref) async {
  if (!ref.watch(sessionProvider.select((s) => s is SessionSignedIn))) return 0;
  final page = await ref.watch(ticketingRepositoryProvider).myOrders(page: const PageRequest(limit: 1));
  return page.total;
});

/// Actions de session du Profil. Les données sensibles gardées sur l'appareil (billets)
/// sont effacées explicitement, que l'onglet Mes billets ait été ouvert ou non.
class ProfileActions {
  ProfileActions(this._ref);

  final Ref _ref;

  Future<void> logout({bool everywhere = false}) async {
    await _ref.read(pushServiceProvider).unregister();
    await _ref.read(ticketCacheProvider).clearAll();
    await _ref.read(scanDatabaseProvider).clearAll();
    await _ref.read(sessionProvider.notifier).logout(everywhere: everywhere);
  }

  /// DELETE /me (anonymisation) puis oubli de la session locale.
  /// Une ApiException remonte à l'écran : rien n'est effacé si la suppression a échoué.
  Future<void> deleteAccount() async {
    await _ref.read(usersRepositoryProvider).deleteAccount();
    await logout();
  }
}

final profileActionsProvider = Provider<ProfileActions>(ProfileActions.new);
