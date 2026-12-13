import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';

import '../features/admin/application/admin_moderation.dart';
import '../features/admin/application/admin_referentials.dart';
import '../features/admin/application/admin_supervision.dart';
import '../features/admin/presentation/admin_announcements_screen.dart';
import '../features/admin/presentation/admin_audit_screen.dart';
import '../features/admin/presentation/admin_catalog_screen.dart';
import '../features/admin/presentation/admin_commissions_screen.dart';
import '../features/admin/presentation/admin_events_screen.dart';
import '../features/admin/presentation/admin_geo_screen.dart';
import '../features/admin/presentation/admin_orders_screen.dart';
import '../features/admin/presentation/admin_organizers_screen.dart';
import '../features/admin/presentation/admin_overview_screen.dart';
import '../features/admin/presentation/admin_payments_screen.dart';
import '../features/admin/presentation/admin_payout_methods_screen.dart';
import '../features/admin/presentation/admin_refunds_screen.dart';
import '../features/admin/presentation/admin_reports_screen.dart';
import '../features/admin/presentation/admin_reviews_screen.dart';
import '../features/admin/presentation/admin_spaces_screen.dart';
import '../features/admin/presentation/admin_users_screen.dart';
import '../features/admin/presentation/admin_withdrawals_screen.dart';
import '../features/announcements/application/announcement_editor.dart';
import '../features/announcements/presentation/announcement_edit_screen.dart';
import '../features/announcements/presentation/announcements_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/events/application/event_editor.dart';
import '../features/events/presentation/event_edit_screen.dart';
import '../features/events/presentation/event_stats_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/finance/application/finance_editor.dart';
import '../features/finance/presentation/finance_overview_screen.dart';
import '../features/finance/presentation/ledger_screen.dart';
import '../features/finance/presentation/payout_methods_screen.dart';
import '../features/finance/presentation/withdrawals_screen.dart';
import '../features/organizers/presentation/organizer_edit_screen.dart';
import '../features/organizers/presentation/organizer_home_screen.dart';
import '../features/organizers/presentation/organizers_screen.dart';
import '../features/organizers/presentation/team_screen.dart';
import '../features/spaces/presentation/space_edit_screen.dart';
import '../features/spaces/presentation/space_stats_screen.dart';
import '../features/spaces/presentation/spaces_screen.dart';
import '../features/ticketing/application/ticketing_editor.dart';
import '../features/ticketing/presentation/attendees_screen.dart';
import '../features/ticketing/presentation/orders_screen.dart';
import '../features/ticketing/presentation/ticket_types_screen.dart';
import '../shared/leave_warning.dart';
import '../shared/paged_list.dart';
import '../shared/stats_widgets.dart';
import '../shared/system_screens.dart';
import '../shared/unsaved_changes.dart';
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

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh(ref);
  // Fermeture de l'onglet avec un formulaire modifié : alerte du navigateur
  installLeaveWarning();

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
          // Administration (réservée aux admins : voir DashboardAccess.allows)
          GoRoute(
            path: Routes.admin,
            builder: (_, state) => AdminOverviewScreen(days: statsDaysFromUri(state.uri)),
            routes: [
              GoRoute(
                path: 'events',
                builder: (_, state) => AdminEventsScreen(query: adminEventsQueryFromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':eventId',
                    builder: (_, state) => AdminEventScreen(
                      key: ValueKey('admin-event|${state.pathParameters['eventId']}'),
                      eventId: state.pathParameters['eventId']!,
                    ),
                  ),
                ],
              ),
              // Modération du contenu
              GoRoute(
                path: 'moderation/reports',
                builder: (_, state) => AdminReportsScreen(query: adminReportsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'moderation/reviews',
                builder: (_, state) => AdminReviewsScreen(query: adminReviewsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'moderation/announcements',
                builder: (_, state) => AdminAnnouncementsScreen(query: adminAnnouncementsQueryFromUri(state.uri)),
              ),
              // Finance
              GoRoute(
                path: 'finance/withdrawals',
                builder: (_, state) => AdminWithdrawalsScreen(query: adminWithdrawalsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'finance/payout-methods',
                builder: (_, state) => AdminPayoutMethodsScreen(query: adminPayoutMethodsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'finance/refunds',
                builder: (_, state) =>
                    AdminRefundsScreen(offset: offsetOfPage(state.uri.queryParameters['page'], adminPageSize)),
              ),
              GoRoute(
                path: 'finance/commissions',
                builder: (_, state) => AdminCommissionsScreen(query: adminCommissionsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'organizers',
                builder: (_, state) => AdminOrganizersScreen(query: adminOrganizersQueryFromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':organizerId',
                    builder: (_, state) => AdminOrganizerScreen(
                      key: ValueKey('admin-organizer|${state.pathParameters['organizerId']}'),
                      organizerId: state.pathParameters['organizerId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'orders',
                builder: (_, state) => AdminOrdersScreen(query: adminOrdersQueryFromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':orderId',
                    builder: (_, state) => AdminOrderScreen(
                      key: ValueKey('admin-order|${state.pathParameters['orderId']}'),
                      orderId: state.pathParameters['orderId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'payments',
                builder: (_, state) => AdminPaymentsScreen(query: adminPaymentsQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'audit',
                builder: (_, state) => AdminAuditScreen(query: adminAuditQueryFromUri(state.uri)),
              ),
              GoRoute(
                path: 'geo',
                builder: (_, state) => AdminGeoScreen(selection: geoSelectionFromUri(state.uri)),
              ),
              GoRoute(
                path: 'catalog',
                builder: (_, state) => AdminCatalogScreen(selection: catalogSelectionFromUri(state.uri)),
              ),
              GoRoute(
                path: 'users',
                builder: (_, state) => AdminUsersScreen(query: adminUsersQueryFromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':userId',
                    builder: (_, state) => AdminUserScreen(
                      key: ValueKey('admin-user|${state.pathParameters['userId']}'),
                      userId: state.pathParameters['userId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'spaces',
                builder: (_, state) => AdminSpacesScreen(query: adminSpacesQueryFromUri(state.uri)),
                routes: [
                  GoRoute(
                    path: ':spaceId',
                    builder: (_, state) => AdminSpaceScreen(
                      key: ValueKey('admin-space|${state.pathParameters['spaceId']}'),
                      spaceId: state.pathParameters['spaceId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Établissement
          GoRoute(
            path: Routes.spaces,
            builder: (_, _) => const SpacesScreen(),
            routes: [
              // « new » avant « :spaceId » (sinon « new » serait lu comme un identifiant)
              GoRoute(path: 'new', onExit: confirmLeaveIfUnsaved, builder: (_, _) => const SpaceEditPage()),
              GoRoute(
                path: ':spaceId',
                onExit: confirmLeaveIfUnsaved,
                builder: (_, state) => SpaceEditPage(spaceId: state.pathParameters['spaceId']!),
                routes: [
                  GoRoute(
                    path: 'stats',
                    builder: (_, state) =>
                        SpaceStatsScreen(spaceId: state.pathParameters['spaceId']!, days: statsDaysFromUri(state.uri)),
                  ),
                ],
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
                onExit: confirmLeaveIfUnsaved,
                builder: (_, state) => AnnouncementEditPage(initialSpaceId: state.uri.queryParameters['space']),
              ),
              GoRoute(
                path: ':announcementId',
                onExit: confirmLeaveIfUnsaved,
                builder: (_, state) => AnnouncementEditPage(announcementId: state.pathParameters['announcementId']!),
              ),
            ],
          ),

          // Organisateur
          GoRoute(
            path: Routes.organizers,
            // ?list=1 : liste même avec un seul organisateur (sinon ouvert directement)
            builder: (_, state) => OrganizersScreen(showList: state.uri.queryParameters['list'] == '1'),
            routes: [
              GoRoute(path: 'new', onExit: confirmLeaveIfUnsaved, builder: (_, _) => const OrganizerEditPage()),
              GoRoute(
                path: ':orgId',
                builder: (_, state) => OrganizerHomeScreen(
                  organizerId: state.pathParameters['orgId']!,
                  days: statsDaysFromUri(state.uri),
                ),
                routes: [
                  GoRoute(
                    path: 'events',
                    // Filtres dans l'URL : ?status=…&page=…
                    builder: (_, state) =>
                        EventsScreen(query: eventsQueryFromUri(state.pathParameters['orgId']!, state.uri)),
                    routes: [
                      GoRoute(
                        path: 'new',
                        onExit: confirmLeaveIfUnsaved,
                        builder: (_, state) => EventEditPage(organizerId: state.pathParameters['orgId']!),
                      ),
                      GoRoute(
                        path: ':eventId',
                        onExit: confirmLeaveIfUnsaved,
                        builder: (_, state) => EventEditPage(
                          organizerId: state.pathParameters['orgId']!,
                          eventId: state.pathParameters['eventId']!,
                        ),
                        // Onglets de billetterie (filtres dans l'URL)
                        routes: [
                          GoRoute(
                            path: 'tickets',
                            builder: (_, state) => TicketTypesScreen(
                              organizerId: state.pathParameters['orgId']!,
                              eventId: state.pathParameters['eventId']!,
                            ),
                          ),
                          GoRoute(
                            path: 'orders',
                            builder: (_, state) => OrdersScreen(
                              organizerId: state.pathParameters['orgId']!,
                              query: ordersQueryFromUri(state.pathParameters['eventId']!, state.uri),
                            ),
                          ),
                          GoRoute(
                            path: 'stats',
                            builder: (_, state) => EventStatsScreen(
                              organizerId: state.pathParameters['orgId']!,
                              eventId: state.pathParameters['eventId']!,
                              days: statsDaysFromUri(state.uri),
                            ),
                          ),
                          GoRoute(
                            path: 'attendees',
                            builder: (_, state) => AttendeesScreen(
                              organizerId: state.pathParameters['orgId']!,
                              query: ticketsQueryFromUri(state.pathParameters['eventId']!, state.uri),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'team',
                    builder: (_, state) => TeamScreen(organizerId: state.pathParameters['orgId']!),
                  ),
                  GoRoute(
                    path: 'finance',
                    // Onglets de la finance (page et filtres dans l'URL)
                    builder: (_, state) => FinanceOverviewScreen(
                      query: eventFinancesQueryFromUri(state.pathParameters['orgId']!, state.uri),
                    ),
                    routes: [
                      GoRoute(
                        path: 'ledger',
                        builder: (_, state) =>
                            LedgerScreen(query: ledgerQueryFromUri(state.pathParameters['orgId']!, state.uri)),
                      ),
                      GoRoute(
                        path: 'withdrawals',
                        builder: (_, state) => WithdrawalsScreen(
                          query: withdrawalsQueryFromUri(state.pathParameters['orgId']!, state.uri),
                        ),
                      ),
                      GoRoute(
                        path: 'payout-methods',
                        builder: (_, state) => PayoutMethodsScreen(organizerId: state.pathParameters['orgId']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'profile',
                    onExit: confirmLeaveIfUnsaved,
                    builder: (_, state) => OrganizerEditPage(organizerId: state.pathParameters['orgId']!),
                  ),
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