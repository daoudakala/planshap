import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';

import '../features/announcements/application/announcement_editor.dart';
import '../features/announcements/presentation/announcement_edit_screen.dart';
import '../features/announcements/presentation/announcements_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/spaces/presentation/space_edit_screen.dart';
import '../features/spaces/presentation/spaces_screen.dart';
import '../shared/system_screens.dart';
import '../shell/dashboard_shell.dart';
import 'access.dart';

export 'access.dart' show Routes;

/// Pont Riverpod → go_router : redirections réévaluées quand le statut ou les droits changent
/// (pas à chaque relecture de /me qui ne change rien).
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Ref ref) {
    _subscriptions = [
      ref.listen<AuthStatus>(sessionProvider.select(authStatusOf), (_, _) => notifyListeners()),
      ref.listen<DashboardAccess>(sessionProvider.select(DashboardAccess.of), (_, _) => notifyListeners()),
    ];
  }

  late final List<ProviderSubscription<Object?>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }
}

GoRoute _page(String path, String title, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  builder: (_, _) => ComingSoonPage(title: title),
  routes: routes,
);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh(ref);

  final router = GoRouter(
    initialLocation: Routes.root,
    refreshListenable: refresh,
    redirect: (_, state) {
      final session = ref.read(sessionProvider);
      return dashboardRedirect(status: authStatusOf(session), access: DashboardAccess.of(session), uri: state.uri);
    },
    routes: [
      // « / » est toujours redirigé vers le premier espace disponible
      GoRoute(path: Routes.root, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.suspended, builder: (_, _) => const SuspendedScreen()),
      GoRoute(path: Routes.offline, builder: (_, _) => const OfflineScreen()),
      GoRoute(path: Routes.noAccess, builder: (_, _) => const NoAccessScreen()),

      // --- Espace pro : barre latérale + en-tête ---
      ShellRoute(
        builder: (_, state, child) => DashboardShell(location: state.uri.path, child: child),
        routes: [
          // Établissement
          GoRoute(
            path: Routes.spaces,
            builder: (_, _) => const SpacesScreen(),
            routes: [
              // « new » avant « :spaceId » (sinon « new » serait lu comme un identifiant)
              GoRoute(path: 'new', builder: (_, _) => const SpaceEditPage()),
              GoRoute(
                path: ':spaceId',
                builder: (_, state) => SpaceEditPage(spaceId: state.pathParameters['spaceId']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.announcements,
            // Filtres dans l'URL : ?space=…&status=…&page=…
            builder: (_, state) => AnnouncementsScreen(query: announcementsQueryFromUri(state.uri)),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, state) => AnnouncementEditPage(initialSpaceId: state.uri.queryParameters['space']),
              ),
              GoRoute(
                path: ':announcementId',
                builder: (_, state) => AnnouncementEditPage(announcementId: state.pathParameters['announcementId']!),
              ),
            ],
          ),

          // Organisateur
          _page(
            Routes.organizers,
            'Mes organisateurs',
            routes: [
              _page(
                ':orgId',
                'Tableau de bord',
                routes: [
                  _page('events', 'Événements', routes: [_page(':eventId', 'Événement')]),
                  _page('team', 'Équipe'),
                  _page('finance', 'Finance'),
                  _page('profile', 'Profil organisateur'),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (_, _) => const NotFoundScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
