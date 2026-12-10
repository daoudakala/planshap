import 'package:planshap_core/planshap_core.dart';

/// Chemins du dashboard (une seule source).
abstract final class Routes {
  static const root = '/';
  static const splash = '/splash';
  static const login = '/login';
  static const suspended = '/suspended';
  static const offline = '/offline';
  static const noAccess = '/no-access';

  // Espace Établissement
  static const spaces = '/spaces';
  static const spaceNew = '/spaces/new';
  static String space(String id) => '/spaces/$id';
  static const announcements = '/announcements';
  static String announcement(String id) => '/announcements/$id';

  /// Nouvelle annonce, lieu présélectionné si fourni (depuis la fiche d'un lieu).
  static String announcementNew({String? spaceId}) =>
      Uri(path: '$announcements/new', queryParameters: spaceId == null ? null : {'space': spaceId}).toString();

  /// Liste filtrée : ?space=…&status=…&page=… (paramètres vides omis).
  static String announcementsWith({String? spaceId, String? status, int page = 1}) {
    final query = {'space': ?spaceId, 'status': ?status, if (page > 1) 'page': '$page'};
    return Uri(path: announcements, queryParameters: query.isEmpty ? null : query).toString();
  }

  // Espace Organisateur : l'organisateur choisi fait partie de l'adresse
  static const organizers = '/o';
  static String organizer(String orgId) => '/o/$orgId';
  static String organizerEvents(String orgId) => '/o/$orgId/events';
  static String organizerEvent(String orgId, String eventId) => '/o/$orgId/events/$eventId';
  static String organizerTeam(String orgId) => '/o/$orgId/team';
  static String organizerFinance(String orgId) => '/o/$orgId/finance';
  static String organizerProfile(String orgId) => '/o/$orgId/profile';

  /// Pages hors espace pro (pas de barre latérale).
  static const _system = {splash, login, suspended, offline, noAccess};

  static bool isSystem(String path) => _system.contains(path);

  static bool isSpacesArea(String path) =>
      path == spaces || path.startsWith('$spaces/') || path == announcements || path.startsWith('$announcements/');

  static bool isOrganizerArea(String path) => path == organizers || path.startsWith('$organizers/');

  static String withFrom(String path, String from) => Uri(path: path, queryParameters: {'from': from}).toString();
}

/// État de session réduit à ce dont dépendent les redirections (testable sans modèles du core).
enum AuthStatus { restoring, signedOut, suspended, offline, signedIn }

AuthStatus authStatusOf(SessionState session) => switch (session) {
  SessionRestoring() => AuthStatus.restoring,
  SessionSignedOut() => AuthStatus.signedOut,
  SessionSuspended() => AuthStatus.suspended,
  SessionOffline() => AuthStatus.offline,
  SessionSignedIn() => AuthStatus.signedIn,
};

/// Espaces auxquels le compte a droit. Seul endroit du dashboard qui lit les rôles.
class DashboardAccess {
  const DashboardAccess({this.spaces = false, this.organizer = false, this.admin = false});

  /// Lecture des rôles du compte connecté (aucun droit sinon).
  factory DashboardAccess.of(SessionState session) {
    if (session is! SessionSignedIn) return const DashboardAccess();
    final roles = session.user.roles;
    return DashboardAccess(
      spaces: roles.contains(UserRole.spaceManager),
      organizer: roles.isOrganizer,
      admin: roles.isAdmin,
    );
  }

  /// Compte Établissement (gestion de lieux et d'annonces).
  final bool spaces;

  /// Compte Organisateur (événements, billetterie, équipe, finance).
  final bool organizer;

  /// Espace Admin : à venir (pour l'instant, un admin sans rôle pro voit « accès réservé »).
  final bool admin;

  bool get hasBusiness => spaces || organizer;

  /// Page d'arrivée : premier espace disponible.
  String get home => spaces ? Routes.spaces : (organizer ? Routes.organizers : Routes.noAccess);

  bool allows(String path) {
    if (Routes.isSpacesArea(path)) return spaces;
    if (Routes.isOrganizerArea(path)) return organizer;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardAccess && other.spaces == spaces && other.organizer == organizer && other.admin == admin;

  @override
  int get hashCode => Object.hash(spaces, organizer, admin);
}

/// `from` accepté seulement vers une page interne non système (pas de redirection ouverte).
String? safeFrom(String? value) {
  if (value == null || !value.startsWith('/') || value.startsWith('//')) return null;
  final path = Uri.parse(value).path;
  if (path == Routes.root || Routes.isSystem(path)) return null;
  return value;
}

/// Redirections du dashboard. Fonction pure : testée sans widget.
String? dashboardRedirect({required AuthStatus status, required DashboardAccess access, required Uri uri}) {
  final path = uri.path;
  final from = safeFrom(uri.queryParameters['from']);
  // Page demandée, gardée pour y revenir après connexion (jamais une page système)
  final here = Routes.isSystem(path) ? from : safeFrom(uri.toString());

  String to(String target) => here == null ? target : Routes.withFrom(target, here);

  switch (status) {
    case AuthStatus.restoring:
      return path == Routes.splash ? null : to(Routes.splash);

    case AuthStatus.suspended:
      return path == Routes.suspended ? null : Routes.suspended;

    case AuthStatus.offline:
      return path == Routes.offline ? null : to(Routes.offline);

    case AuthStatus.signedOut:
      return path == Routes.login ? null : to(Routes.login);

    case AuthStatus.signedIn:
      if (!access.hasBusiness) return path == Routes.noAccess ? null : Routes.noAccess;
      if (path == Routes.root || Routes.isSystem(path)) {
        return (from != null && access.allows(Uri.parse(from).path)) ? from : access.home;
      }
      // Espace auquel le compte n'a pas droit (lien partagé, rôle retiré) : page d'arrivée
      return access.allows(path) ? null : access.home;
  }
}
