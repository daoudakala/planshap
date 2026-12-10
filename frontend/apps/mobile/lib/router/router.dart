import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/features/reviews/presentation/space_reviews_screen.dart';

import '../features/auth/presentation/google_widgets.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/location/application/zone_controller.dart';
import '../features/location/presentation/zone_screens.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/spaces/presentation/space_detail_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/announcements/presentation/announcement_detail_screen.dart';
import '../features/events/presentation/event_detail_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/checkout/presentation/ticket_selection_screen.dart';
import '../features/checkout/presentation/order_screen.dart';
import '../features/tickets/presentation/ticket_screen.dart';
import '../features/tickets/presentation/tickets_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/account_forms.dart';
import '../features/profile/presentation/interests_screen.dart';
import '../features/profile/presentation/my_orders_screen.dart';
import '../features/scan/presentation/scan_events_screen.dart';
import '../features/scan/presentation/scanner_screen.dart';
import '../features/notifications/presentation/notification_preferences_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';

import '../shared/guest_prompt.dart';
import '../shared/system_screens.dart';
import '../shell/main_shell.dart';

/// Chemins de l'app (une seule source).
abstract final class Routes {
  static const splash = '/splash';
  static const suspended = '/suspended';

  // Zone de l'accueil
  static const zone = '/zone';
  static const zonePick = '/zone/pick';

  // Onglets
  static const home = '/home';
  static const explore = '/explore';
  static const tickets = '/tickets';
  static const profileEdit = '/profile/edit';
  static const profileInterests = '/profile/interests';
  static const profilePassword = '/profile/password';
  static const profileOrders = '/profile/orders';
  static const favorites = '/favorites';
  static const profile = '/profile';

  static const notifications = '/notifications';
  static const notificationPreferences = '/profile/notifications';

  static const scan = '/scan';
  static String scanEvent(String eventId) => '/scan/$eventId';
  // Authentification
  static const auth = '/auth';
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const authPhone = '/auth/phone';

  /// Routes qui exigent un compte (redirection vers /auth si non connecté).
  static const _accountPrefixes = ['/checkout', '/profile/', '/scan', '/notifications'];

  static bool requiresAccount(String path) => _accountPrefixes.any(path.startsWith);

  static bool isAuth(String path) => path == auth || path.startsWith('$auth/');

  static String withFrom(String path, String from) => Uri(path: path, queryParameters: {'from': from}).toString();

  static String spaceReviews(String slug) => '/spaces/$slug/reviews';

  // Fiches
  static String space(String slug) => '/spaces/$slug';
  static String event(String slug) => '/events/$slug';
  static String eventTickets(String slug) => '/events/$slug/tickets';
  static String order(String id) => '/orders/$id';
  static String ticket(String id) => '/tickets/$id';
  static String announcement(String slug) => '/announcements/$slug';

  /// Explorer avec paramètres d'entrée (lus par la feature Explorer). tab : spaces | events | feed.
  static String exploreWith({String? tab, String? category, String? cityId, bool focusSearch = false}) => Uri(
    path: explore,
    queryParameters: {'tab': ?tab, 'category': ?category, 'city': ?cityId, if (focusSearch) 'focus': 'search'},
  ).toString();
}

/// `from` accepté seulement vers une page interne (pas de redirection ouverte).
String? _safeFrom(String? value) {
  if (value == null || !value.startsWith('/') || value.startsWith('//')) {
    return null;
  }
  final path = Uri.parse(value).path;
  if (path == Routes.splash || path == Routes.suspended || Routes.isAuth(path)) {
    return null;
  }
  return value;
}

/// Redirections selon la session. Fonction pure : testée sans widget.
String? sessionRedirect(SessionState session, Uri uri) {
  final path = uri.path;
  final onSplash = path == Routes.splash;
  final onSuspended = path == Routes.suspended;
  final onAuth = Routes.isAuth(path);
  final from = _safeFrom(uri.queryParameters['from']);

  switch (session) {
    case SessionRestoring():
      return onSplash ? null : Routes.withFrom(Routes.splash, uri.toString());

    case SessionSuspended():
      return onSuspended ? null : Routes.suspended;

    case SessionSignedIn():
      if (onSplash || onAuth || onSuspended) return from ?? Routes.home;
      return null;

    case SessionSignedOut():
      if (onSplash || onSuspended) return from ?? Routes.home;
      if (Routes.requiresAccount(path)) {
        return Routes.withFrom(Routes.auth, uri.toString());
      }
      return null;

    case SessionOffline():
      if (onSplash || onSuspended) return from ?? Routes.home;
      return null;
  }
}

/// Premier lancement : « Où êtes-vous ? » avant l'accueil (jamais pour un lien direct).
String? zoneRedirect({required bool asked, required Uri uri}) =>
    (!asked && uri.path == Routes.home) ? Routes.zone : null;

/// Pont Riverpod → go_router : redirections réévaluées quand la session ou la zone changent.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Ref ref) {
    _subscriptions = [
      ref.listen<SessionState>(sessionProvider, (_, _) => notifyListeners()),
      ref.listen<bool>(zoneProvider.select((state) => state.asked), (_, _) => notifyListeners()),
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

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh(ref);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (_, state) =>
        sessionRedirect(ref.read(sessionProvider), state.uri) ??
        zoneRedirect(asked: ref.read(zoneProvider).asked, uri: state.uri),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.suspended, builder: (_, _) => const SuspendedScreen()),

      // --- Zone de l'accueil ---
      GoRoute(
        path: Routes.zone,
        builder: (_, _) => const ZoneOnboardingScreen(),
        routes: [GoRoute(path: 'pick', builder: (_, _) => const ZonePickerScreen())],
      ),

      // --- Barre du bas : chaque onglet garde sa pile ---
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.explore, builder: (_, _) => const ExploreScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.tickets,
                builder: (_, _) => const RequireAccount(
                  title: 'Mes billets',
                  icon: Icons.confirmation_number_outlined,
                  message: 'Connectez-vous pour retrouver vos billets et leurs QR codes.',
                  child: TicketsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.favorites,
                builder: (_, _) => const RequireAccount(
                  title: 'Favoris',
                  icon: Icons.favorite_border,
                  message: 'Connectez-vous pour garder vos lieux et événements préférés.',
                  child: FavoritesScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const RequireAccount(
                  title: 'Profil',
                  icon: Icons.person_outline,
                  message: 'Connectez-vous pour gérer votre compte et vos préférences.',
                  child: ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      // Notifications
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.notificationPreferences, builder: (_, _) => const NotificationPreferencesScreen()),

      // Mode scan (contrôle des billets)
      GoRoute(
        path: Routes.scan,
        builder: (_, _) => const ScanEventsScreen(),
        routes: [
          GoRoute(
            path: ':eventId',
            builder: (_, state) =>
                ScannerScreen(eventId: state.pathParameters['eventId']!, title: state.extra as String?),
          ),
        ],
      ),
      // Fiches publiques, affichées au-dessus de la barre d'onglets.
      GoRoute(
        path: '/spaces/:slug',
        builder: (_, state) => SpaceDetailScreen(slug: state.pathParameters['slug']!),
        routes: [
          GoRoute(
            path: 'reviews',
            builder: (_, state) => SpaceReviewsScreen(slug: state.pathParameters['slug']!),
          ),
        ],
      ),
      GoRoute(
        path: '/events/:slug',
        builder: (_, state) => EventDetailScreen(slug: state.pathParameters['slug']!),
        routes: [
          GoRoute(
            path: 'tickets',
            builder: (_, state) => TicketSelectionScreen(slug: state.pathParameters['slug']!),
          ),
        ],
      ),
      GoRoute(
        path: '/announcements/:slug',
        builder: (_, state) => AnnouncementDetailScreen(slug: state.pathParameters['slug']!),
      ),

      // Billetterie : commande et paiement, fiche billet.
      GoRoute(
        path: '/orders/:id',
        builder: (_, state) => OrderScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/tickets/:id',
        builder: (_, state) => TicketScreen(ticketId: state.pathParameters['id']!),
      ),
      // Profil : sous-écrans (au-dessus de la barre d'onglets).
      GoRoute(path: Routes.profileEdit, builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: Routes.profileInterests, builder: (_, _) => const InterestsScreen()),
      GoRoute(path: Routes.profilePassword, builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: Routes.profileOrders, builder: (_, _) => const MyOrdersScreen()),
      // --- Authentification ---
      GoRoute(
        path: Routes.auth,
        builder: (_, _) => const WelcomeScreen(),
        routes: [
          GoRoute(path: 'login', builder: (_, _) => const LoginScreen()),
          GoRoute(path: 'register', builder: (_, _) => const RegisterScreen()),
          GoRoute(path: 'phone', builder: (_, _) => const GooglePhoneScreen()),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
