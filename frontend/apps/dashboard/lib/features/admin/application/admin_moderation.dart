import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../../router/access.dart';
import '../../../shared/paged_list.dart';

// ---------------------------------------------------------------------------
// Filtres des files, lus depuis l'URL (fonctions pures, testées)
// ---------------------------------------------------------------------------

String? _text(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Statut lu dans l'URL : absent ou inconnu → la file « à valider » ; `all` → tous (null).
T? _status<T extends Enum>(String? param, List<T> values, String Function(T) wire, T pending, T unknown) {
  if (param == Routes.allStatuses) return null;
  return values.where((s) => s != unknown && wire(s) == param).firstOrNull ?? pending;
}

/// Valeur du paramètre `status` d'une adresse : la file à valider est la valeur par défaut (omise),
/// « tous les statuts » s'écrit `all`.
String? statusParam(String? wire, {required String pendingWire}) => wire == null
    ? Routes.allStatuses
    : wire == pendingWire
    ? null
    : wire;

/// /admin/events?status=…&q=…&organizer=…&page=…
AdminEventsQuery adminEventsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _status(params['status'], EventStatus.values, (s) => s.wire, EventStatus.pendingReview, EventStatus.unknown),
    q: _text(params['q']),
    organizerId: _text(params['organizer']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

/// /admin/spaces?status=…&q=…&city=…&category=…&page=…
AdminSpacesQuery adminSpacesQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _status(params['status'], SpaceStatus.values, (s) => s.wire, SpaceStatus.pendingReview, SpaceStatus.unknown),
    q: _text(params['q']),
    cityId: _text(params['city']),
    categoryId: _text(params['category']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

/// Adresse d'une file d'événements à partir de critères (aller-retour avec adminEventsQueryFromUri).
String adminEventsLocation(AdminEventsQuery query, {int page = 1}) => Routes.adminEventsWith(
  status: statusParam(query.status?.wire, pendingWire: EventStatus.pendingReview.wire),
  q: query.q,
  organizer: query.organizerId,
  page: page,
);

String adminSpacesLocation(AdminSpacesQuery query, {int page = 1}) => Routes.adminSpacesWith(
  status: statusParam(query.status?.wire, pendingWire: SpaceStatus.pendingReview.wire),
  q: query.q,
  city: query.cityId,
  category: query.categoryId,
  page: page,
);

/// /admin/organizers?status=…&level=…&q=…&page=… (statut absent = actifs ; `all` = tous).
AdminOrganizersQuery adminOrganizersQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  final levelValue = int.tryParse(params['level'] ?? '');
  return (
    status: _status(params['status'], OrganizerStatus.values, (s) => s.wire, OrganizerStatus.active, OrganizerStatus.unknown),
    level: VerificationLevel.values.where((l) => l != VerificationLevel.unknown && l.value == levelValue).firstOrNull,
    q: _text(params['q']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminOrganizersLocation(AdminOrganizersQuery query, {int page = 1}) => Routes.adminOrganizersWith(
  status: statusParam(query.status?.wire, pendingWire: OrganizerStatus.active.wire),
  level: query.level?.value,
  q: query.q,
  page: page,
);

/// Valeur d'un filtre de statut sans « tous » (le backend filtre toujours) : absent ou inconnu → `fallback`.
T _requiredStatus<T extends Enum>(String? param, List<T> values, String Function(T) wire, T fallback, T unknown) =>
    values.where((s) => s != unknown && wire(s) == param).firstOrNull ?? fallback;

/// /admin/finance/withdrawals?status=…&organizer=…&page=…
AdminWithdrawalsQuery adminWithdrawalsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _requiredStatus(
      params['status'],
      WithdrawalStatus.values,
      (s) => s.wire,
      WithdrawalStatus.pending,
      WithdrawalStatus.unknown,
    ),
    organizerId: _text(params['organizer']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminWithdrawalsLocation(AdminWithdrawalsQuery query, {int page = 1}) => Routes.adminWithdrawalsWith(
  status: query.status == WithdrawalStatus.pending ? null : query.status.wire,
  organizer: query.organizerId,
  page: page,
);

/// /admin/finance/payout-methods?status=…&page=…
AdminPayoutMethodsQuery adminPayoutMethodsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _requiredStatus(
      params['status'],
      PayoutMethodStatus.values,
      (s) => s.wire,
      PayoutMethodStatus.pendingVerification,
      PayoutMethodStatus.unknown,
    ),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminPayoutMethodsLocation(AdminPayoutMethodsQuery query, {int page = 1}) => Routes.adminPayoutMethodsWith(
  status: query.status == PayoutMethodStatus.pendingVerification ? null : query.status.wire,
  page: page,
);

/// /admin/finance/commissions?history=1&page=…
AdminCommissionRulesQuery adminCommissionsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (activeOnly: params['history'] != '1', offset: offsetOfPage(params['page'], adminPageSize));
}

String adminCommissionsLocation(AdminCommissionRulesQuery query, {int page = 1}) =>
    Routes.adminCommissionsWith(history: !query.activeOnly, page: page);

/// /admin/moderation/reports?all=1&page=…
AdminReportsQuery adminReportsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (all: params['all'] == '1', offset: offsetOfPage(params['page'], adminPageSize));
}

String adminReportsLocation(AdminReportsQuery query, {int page = 1}) =>
    Routes.adminReportsWith(all: query.all, page: page);

/// /admin/moderation/reviews?status=…&space=…&page=… (absent = masqués ; `all` = tous).
AdminReviewsQuery adminReviewsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _status(
      params['status'],
      ReviewModerationStatus.values,
      (s) => s.wire,
      ReviewModerationStatus.hidden,
      ReviewModerationStatus.unknown,
    ),
    spaceId: _text(params['space']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminReviewsLocation(AdminReviewsQuery query, {int page = 1}) => Routes.adminReviewsWith(
  status: statusParam(query.status?.wire, pendingWire: ReviewModerationStatus.hidden.wire),
  space: query.spaceId,
  page: page,
);

/// /admin/moderation/announcements?status=…&q=…&space=…&page=… (absent = publiées ; `all` = toutes).
AdminAnnouncementsQuery adminAnnouncementsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: _status(
      params['status'],
      AnnouncementStatus.values,
      (s) => s.wire,
      AnnouncementStatus.published,
      AnnouncementStatus.unknown,
    ),
    q: _text(params['q']),
    spaceId: _text(params['space']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminAnnouncementsLocation(AdminAnnouncementsQuery query, {int page = 1}) => Routes.adminAnnouncementsWith(
  status: statusParam(query.status?.wire, pendingWire: AnnouncementStatus.published.wire),
  q: query.q,
  space: query.spaceId,
  page: page,
);

/// Rôles proposés dans le filtre et la fiche d'un compte (« user » : tout le monde l'a).
const adminFilterRoles = [UserRole.organizer, UserRole.spaceManager, UserRole.admin, UserRole.superAdmin];

/// Rôles Business, modifiables par tout admin.
const adminBusinessRoles = [UserRole.organizer, UserRole.spaceManager];

/// Rôles d'administration, réservés au super-administrateur.
const adminPrivilegedRoles = [UserRole.admin, UserRole.superAdmin];

/// Libellé d'un rôle dans l'espace Admin.
String adminRoleLabel(UserRole role) => switch (role) {
  UserRole.user => 'Visiteur',
  UserRole.spaceManager => 'Établissement',
  UserRole.organizer => 'Organisateur',
  UserRole.admin => 'Admin',
  UserRole.superAdmin => 'Super admin',
  UserRole.unknown => 'Inconnu',
};

/// /admin/users?q=…&role=…&status=…&page=… (absent ou inconnu = tous).
AdminUsersQuery adminUsersQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    q: _text(params['q']),
    role: adminFilterRoles.where((r) => userRoleWire(r) == params['role']).firstOrNull,
    status: UserStatus.values
        .where((s) => s != UserStatus.unknown && userStatusWire(s) == params['status'])
        .firstOrNull,
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminUsersLocation(AdminUsersQuery query, {int page = 1}) => Routes.adminUsersWith(
  q: query.q,
  role: query.role == null ? null : userRoleWire(query.role!),
  status: query.status == null ? null : userStatusWire(query.status!),
  page: page,
);

/// Rôles à envoyer : « user » toujours ; rôles Business cochés ; rôles d'administration cochés
/// seulement pour un super-administrateur (sinon ceux du compte sont conservés tels quels).
List<UserRole> adminRolesToSend({
  required List<UserRole> current,
  required Set<UserRole> checked,
  required bool superAdmin,
}) {
  final wanted = {
    UserRole.user,
    for (final role in adminBusinessRoles)
      if (checked.contains(role)) role,
    for (final role in adminPrivilegedRoles)
      if (superAdmin ? checked.contains(role) : current.contains(role)) role,
  };
  return [
    for (final role in UserRole.values)
      if (wanted.contains(role)) role,
  ];
}

/// Résumé d'un changement de rôles (« Ajout : Organisateur. Retrait : Établissement. »), null sans changement.
String? adminRolesChange(List<UserRole> current, List<UserRole> next) {
  final added = [
    for (final role in next)
      if (!current.contains(role) && role != UserRole.user) adminRoleLabel(role),
  ];
  final removed = [
    for (final role in current)
      if (!next.contains(role) && role != UserRole.user && role != UserRole.unknown) adminRoleLabel(role),
  ];
  if (added.isEmpty && removed.isEmpty) return null;
  return [
    if (added.isNotEmpty) 'Ajout : ${added.join(', ')}.',
    if (removed.isNotEmpty) 'Retrait : ${removed.join(', ')}.',
  ].join(' ');
}

/// Note d'un avis en étoiles : « ★★☆☆☆ ».
String ratingStars(int rating) {
  final value = rating < 0 ? 0 : (rating > 5 ? 5 : rating);
  return '\u2605' * value + '\u2606' * (5 - value);
}

/// Montant d'un ajustement saisi (« 10 000 », « -3000 », « − 5 000 ») ; null si invalide ou nul.
int? parseSignedAmount(String text) {
  final cleaned = text.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '').replaceAll('\u2212', '-');
  final value = int.tryParse(cleaned);
  return value == null || value == 0 ? null : value;
}

/// Taux de commission valide (0 à 50, virgule acceptée).
bool isValidCommissionPercent(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value >= 0 && value <= 50;
}

/// Note obligatoire quand le niveau baisse (l'organisateur doit savoir pourquoi).
bool verificationNoteRequired(VerificationLevel from, VerificationLevel to) => to.value < from.value;

/// Conséquence à confirmer d'un changement de niveau (vente payante ouverte ou coupée), sinon null.
String? verificationConsequence(VerificationLevel from, VerificationLevel to) {
  const selling = VerificationLevel.sellingEnabled;
  if (to == selling && from != selling) return 'L’organisateur pourra vendre des billets payants.';
  if (from == selling && to != selling) {
    return 'La vente de billets payants s’arrête : les billets payants ne seront plus en vente.';
  }
  return null;
}

// ---------------------------------------------------------------------------
// Actions de modération (seul accès en écriture côté dashboard)
// ---------------------------------------------------------------------------

class AdminModerationState {
  const AdminModerationState({this.busy = false, this.error, this.missing = const []});

  final bool busy;
  final ApiException? error;

  /// Informations manquantes (`details.missing` de event_incomplete / space_incomplete).
  final List<String> missing;

  String? get message => error?.userMessage;
}

class AdminModerationController extends Notifier<AdminModerationState> {
  @override
  AdminModerationState build() => const AdminModerationState();

  AdminModerationRepository get repository => ref.read(adminModerationRepositoryProvider);

  /// Exécute une action ; en cas de succès, relit files, compteurs et fiches concernées.
  Future<bool> run(Future<Object?> Function(AdminModerationRepository repository) action, {
    String? eventId,
    String? spaceId,
    String? organizerId,
    String? userId,
    bool finance = false,
    bool content = false,
  }) async {
    if (state.busy) return false;
    state = const AdminModerationState(busy: true);
    try {
      await action(repository);
      ref.invalidate(adminQueuesProvider);
      ref.invalidate(adminOverviewProvider);
      if (eventId != null) {
        ref.invalidate(adminEventsProvider);
        ref.invalidate(adminEventProvider(eventId));
      }
      if (spaceId != null) {
        ref.invalidate(adminSpacesProvider);
        ref.invalidate(adminSpaceProvider(spaceId));
        ref.invalidate(adminSpaceManagersProvider(spaceId));
      }
      if (organizerId != null) {
        ref.invalidate(adminOrganizersProvider);
        ref.invalidate(adminOrganizerProvider(organizerId));
        // Suspension / réactivation : ses événements changent de visibilité
        ref.invalidate(adminEventsProvider);
        ref.invalidate(adminOrganizerBalanceProvider(organizerId));
      }
      if (userId != null) {
        ref.invalidate(adminUsersProvider);
        ref.invalidate(adminUserProvider(userId));
      }
      if (content) {
        ref.invalidate(adminReportsProvider);
        ref.invalidate(adminReviewsProvider);
        ref.invalidate(adminAnnouncementsProvider);
      }
      if (finance) {
        ref.invalidate(adminWithdrawalsProvider);
        ref.invalidate(adminPayoutMethodsProvider);
        ref.invalidate(adminCommissionRulesProvider);
        ref.invalidate(adminRefundRequiredProvider);
        ref.invalidate(adminOrganizerBalanceProvider);
      }
      // Ses propres rôles : la session (et donc la barre latérale) suit
      final session = ref.read(sessionProvider);
      if (userId != null && session is SessionSignedIn && session.user.id == userId) {
        await ref.read(sessionProvider.notifier).refreshMe();
      }
      if (ref.mounted) state = const AdminModerationState();
      return true;
    } on ApiException catch (error) {
      if (ref.mounted) {
        final details = error.details;
        final missing = details is Map && details['missing'] is List
            ? [for (final item in details['missing'] as List) item.toString()]
            : const <String>[];
        state = AdminModerationState(error: error, missing: missing);
      }
      return false;
    }
  }

  void clear() {
    if (state.error != null) state = const AdminModerationState();
  }
}

final adminModerationProvider = NotifierProvider.autoDispose<AdminModerationController, AdminModerationState>(
  AdminModerationController.new,
);