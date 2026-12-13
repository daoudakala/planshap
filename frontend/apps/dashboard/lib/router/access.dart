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
  static String spaceStats(String id) => '/spaces/$id/stats';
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

  /// Liste complète, même avec un seul organisateur (sinon ouvert directement).
  static const organizersList = '/o?list=1';

  /// Création : ouverte à tout compte connecté (le backend ajoute le rôle organizer).
  static const organizerNew = '/o/new';
  static String organizer(String orgId) => '/o/$orgId';
  static String organizerEvents(String orgId) => '/o/$orgId/events';
  static String organizerEvent(String orgId, String eventId) => '/o/$orgId/events/$eventId';
  static String organizerEventNew(String orgId) => '/o/$orgId/events/new';

  // Billetterie d'un événement (onglets sous la fiche)
  static String organizerEventTickets(String orgId, String eventId) => '${organizerEvent(orgId, eventId)}/tickets';
  static String organizerEventStats(String orgId, String eventId) => '${organizerEvent(orgId, eventId)}/stats';

  /// Commandes : ?status=…&page=…
  static String organizerEventOrders(String orgId, String eventId, {String? status, int page = 1}) {
    final query = {'status': ?status, if (page > 1) 'page': '$page'};
    return Uri(
      path: '${organizerEvent(orgId, eventId)}/orders',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Participants : ?status=…&q=…&page=…
  static String organizerEventAttendees(String orgId, String eventId, {String? status, String? q, int page = 1}) {
    final search = q?.trim();
    final query = {
      'status': ?status,
      if (search != null && search.isNotEmpty) 'q': search,
      if (page > 1) 'page': '$page',
    };
    return Uri(
      path: '${organizerEvent(orgId, eventId)}/attendees',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Liste filtrée : ?status=…&page=… (paramètres vides omis).
  static String organizerEventsWith(String orgId, {String? status, int page = 1}) {
    final query = {'status': ?status, if (page > 1) 'page': '$page'};
    return Uri(path: organizerEvents(orgId), queryParameters: query.isEmpty ? null : query).toString();
  }

  static String organizerTeam(String orgId) => '/o/$orgId/team';
  static String organizerFinance(String orgId) => '/o/$orgId/finance';

  /// Vue d'ensemble : ?page=… (bilan par événement).
  static String organizerFinanceWith(String orgId, {int page = 1}) => _withQuery(
    organizerFinance(orgId),
    {if (page > 1) 'page': '$page'},
  );

  /// Historique (grand livre) : ?type=…&page=…
  static String organizerFinanceLedger(String orgId, {String? type, int page = 1}) => _withQuery(
    '${organizerFinance(orgId)}/ledger',
    {'type': ?type, if (page > 1) 'page': '$page'},
  );

  /// Retraits : ?page=…
  static String organizerFinanceWithdrawals(String orgId, {int page = 1}) => _withQuery(
    '${organizerFinance(orgId)}/withdrawals',
    {if (page > 1) 'page': '$page'},
  );

  static String organizerFinancePayoutMethods(String orgId) => '${organizerFinance(orgId)}/payout-methods';

  static String _withQuery(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();
  static String organizerProfile(String orgId) => '/o/$orgId/profile';

  // Espace Admin
  static const admin = '/admin';

  /// Valeur du filtre de statut pour « tous les statuts » (sans filtre : la file « à valider »).
  static const allStatuses = 'all';

  static const adminEvents = '/admin/events';
  static String adminEvent(String id) => '$adminEvents/$id';

  /// File des événements : ?status=…&q=…&organizer=…&page=… (statut absent = en attente de validation).
  static String adminEventsWith({String? status, String? q, String? organizer, int page = 1}) => _withQuery(
    adminEvents,
    {
      'status': ?status,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      'organizer': ?organizer,
      if (page > 1) 'page': '$page',
    },
  );

  static const adminOrganizers = '/admin/organizers';
  static String adminOrganizer(String id) => '$adminOrganizers/$id';

  /// Organisateurs : ?status=…&level=…&q=…&page=… (statut absent = actifs).
  static String adminOrganizersWith({String? status, int? level, String? q, int page = 1}) => _withQuery(
    adminOrganizers,
    {
      'status': ?status,
      if (level != null) 'level': '$level',
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (page > 1) 'page': '$page',
    },
  );

  // Finance (administration)
  static const adminWithdrawals = '/admin/finance/withdrawals';

  /// Retraits : ?status=…&organizer=…&page=… (statut absent = en attente).
  static String adminWithdrawalsWith({String? status, String? organizer, int page = 1}) => _withQuery(
    adminWithdrawals,
    {'status': ?status, 'organizer': ?organizer, if (page > 1) 'page': '$page'},
  );

  static const adminPayoutMethods = '/admin/finance/payout-methods';

  /// Moyens de retrait : ?status=…&page=… (statut absent = à vérifier).
  static String adminPayoutMethodsWith({String? status, int page = 1}) =>
      _withQuery(adminPayoutMethods, {'status': ?status, if (page > 1) 'page': '$page'});

  static const adminRefunds = '/admin/finance/refunds';
  static String adminRefundsWith({int page = 1}) => _withQuery(adminRefunds, {if (page > 1) 'page': '$page'});

  static const adminCommissions = '/admin/finance/commissions';

  /// Règles de commission : ?history=1 (désactivées comprises) &page=…
  static String adminCommissionsWith({bool history = false, int page = 1}) =>
      _withQuery(adminCommissions, {if (history) 'history': '1', if (page > 1) 'page': '$page'});

  // Modération du contenu
  static const adminReports = '/admin/moderation/reports';

  /// Signalements : ?all=1 (historique complet) &page=… (sans : les signalements ouverts).
  static String adminReportsWith({bool all = false, int page = 1}) =>
      _withQuery(adminReports, {if (all) 'all': '1', if (page > 1) 'page': '$page'});

  static const adminReviews = '/admin/moderation/reviews';

  /// Avis : ?status=…&space=…&page=… (statut absent = masqués ; `all` = tous).
  static String adminReviewsWith({String? status, String? space, int page = 1}) =>
      _withQuery(adminReviews, {'status': ?status, 'space': ?space, if (page > 1) 'page': '$page'});

  static const adminAnnouncements = '/admin/moderation/announcements';

  /// Annonces : ?status=…&q=…&space=…&page=… (statut absent = publiées ; `all` = toutes).
  static String adminAnnouncementsWith({String? status, String? q, String? space, int page = 1}) => _withQuery(
    adminAnnouncements,
    {
      'status': ?status,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      'space': ?space,
      if (page > 1) 'page': '$page',
    },
  );

  // Référentiels
  static const adminGeo = '/admin/geo';
  static const adminCatalog = '/admin/catalog';

  /// Géographie : ?region=…&city=…&commune=… (colonnes ouvertes).
  static String adminGeoWith({String? region, String? city, String? commune}) => _withQuery(
    adminGeo,
    {'region': ?region, 'city': ?city, 'commune': ?commune},
  );

  /// Catalogue : ?tab=… (défaut : catégories de lieux omis), ?category=… (types d'une catégorie).
  static String adminCatalogWith({String? tab, String? category}) => _withQuery(
    adminCatalog,
    {'tab': ?tab, 'category': ?category},
  );

  // Supervision
  static const adminOrders = '/admin/orders';
  static String adminOrder(String id) => '$adminOrders/$id';

  /// Commandes : ?reference=…&status=…&event=…&refund=1&page=… (sans filtre : toutes).
  static String adminOrdersWith({String? reference, String? status, String? event, bool refund = false, int page = 1}) =>
      _withQuery(adminOrders, {
        'reference': ?reference,
        'status': ?status,
        'event': ?event,
        if (refund) 'refund': '1',
        if (page > 1) 'page': '$page',
      });

  static const adminPayments = '/admin/payments';

  /// Paiements : ?reference=…&status=…&provider=…&page=….
  static String adminPaymentsWith({String? reference, String? status, String? provider, int page = 1}) =>
      _withQuery(adminPayments, {
        'reference': ?reference,
        'status': ?status,
        'provider': ?provider,
        if (page > 1) 'page': '$page',
      });

  static const adminAudit = '/admin/audit';

  /// Journal : ?resource=…&outcome=…&from=…&to=…&actor=…&target=…&page=….
  static String adminAuditWith({
    String? resource,
    String? outcome,
    String? from,
    String? to,
    String? actor,
    String? target,
    int page = 1,
  }) => _withQuery(adminAudit, {
    'resource': ?resource,
    'outcome': ?outcome,
    'from': ?from,
    'to': ?to,
    'actor': ?actor,
    'target': ?target,
    if (page > 1) 'page': '$page',
  });

  // Comptes
  static const adminUsers = '/admin/users';
  static String adminUser(String id) => '$adminUsers/$id';

  /// Utilisateurs : ?q=…&role=…&status=…&page=… (sans filtre : tous les comptes).
  static String adminUsersWith({String? q, String? role, String? status, int page = 1}) => _withQuery(
    adminUsers,
    {
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      'role': ?role,
      'status': ?status,
      if (page > 1) 'page': '$page',
    },
  );

  static const adminSpaces = '/admin/spaces';
  static String adminSpace(String id) => '$adminSpaces/$id';

  /// File des lieux : ?status=…&q=…&city=…&category=…&page=… (statut absent = en attente).
  static String adminSpacesWith({String? status, String? q, String? city, String? category, int page = 1}) =>
      _withQuery(adminSpaces, {
        'status': ?status,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        'city': ?city,
        'category': ?category,
        if (page > 1) 'page': '$page',
      });

  /// Pages hors espace pro (pas de barre latérale).
  static const _system = {splash, login, suspended, offline, noAccess};

  static bool isSystem(String path) => _system.contains(path);

  static bool isSpacesArea(String path) =>
      path == spaces || path.startsWith('$spaces/') || path == announcements || path.startsWith('$announcements/');

  static bool isOrganizerArea(String path) => path == organizers || path.startsWith('$organizers/');

  static bool isAdminArea(String path) => path == admin || path.startsWith('$admin/');

  static String withFrom(String path, String from) => Uri(path: path, queryParameters: {'from': from}).toString();

  /// Organisateur ouvert dans l'adresse (`/o/<id>/…`), null sur `/o` et `/o/new`.
  static String? organizerIdFrom(String path) {
    final segments = Uri.parse(path).pathSegments;
    if (segments.length < 2 || segments.first != 'o' || segments[1] == 'new' || segments[1].isEmpty) return null;
    return segments[1];
  }

  /// Même rubrique chez un autre organisateur : « /o/a/events/42 » → « /o/b/events »
  /// (un événement précis appartient au premier organisateur : on revient à la liste).
  static String switchOrganizer(String path, String organizerId) {
    final segments = Uri.parse(path).pathSegments;
    final section = segments.length > 2 ? segments[2] : null;
    return section == null ? organizer(organizerId) : '${organizer(organizerId)}/$section';
  }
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
  const DashboardAccess({this.spaces = false, this.organizer = false, this.admin = false, this.superAdmin = false});

  /// Lecture des rôles du compte connecté (aucun droit sinon).
  factory DashboardAccess.of(SessionState session) {
    if (session is! SessionSignedIn) return const DashboardAccess();
    final roles = session.user.roles;
    return DashboardAccess(
      spaces: roles.contains(UserRole.spaceManager),
      organizer: roles.isOrganizer,
      admin: roles.isAdmin,
      superAdmin: roles.isSuperAdmin,
    );
  }

  /// Compte Établissement (gestion de lieux et d'annonces).
  final bool spaces;

  /// Compte Organisateur (événements, billetterie, équipe, finance).
  final bool organizer;

  /// Espace Admin (admin ou super-administrateur).
  final bool admin;

  /// Super-administrateur : seul à gérer les comptes d'administration (rôles, suspension d'un admin).
  final bool superAdmin;

  bool get hasBusiness => spaces || organizer;

  /// Au moins un espace du dashboard.
  bool get hasAny => hasBusiness || admin;

  /// Page d'arrivée : l'administration d'abord, sinon le premier espace Business disponible.
  String get home => admin
      ? Routes.admin
      : spaces
      ? Routes.spaces
      : (organizer ? Routes.organizers : Routes.noAccess);

  bool allows(String path) {
    if (path == Routes.organizerNew) return true;
    if (Routes.isAdminArea(path)) return admin;
    if (Routes.isSpacesArea(path)) return spaces;
    if (Routes.isOrganizerArea(path)) return organizer;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardAccess &&
      other.spaces == spaces &&
      other.organizer == organizer &&
      other.admin == admin &&
      other.superAdmin == superAdmin;

  @override
  int get hashCode => Object.hash(spaces, organizer, admin, superAdmin);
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
      // Sans rôle pro ni admin : seule la création d'un organisateur est ouverte
      if (!access.hasAny) return (path == Routes.noAccess || path == Routes.organizerNew) ? null : Routes.noAccess;
      if (path == Routes.root || Routes.isSystem(path)) {
        return (from != null && access.allows(Uri.parse(from).path)) ? from : access.home;
      }
      // Espace auquel le compte n'a pas droit (lien partagé, rôle retiré) : page d'arrivée
      return access.allows(path) ? null : access.home;
  }
}