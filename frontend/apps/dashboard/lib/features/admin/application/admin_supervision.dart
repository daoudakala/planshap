import 'package:planshap_core/planshap_core.dart';

import '../../../router/access.dart';
import '../../../shared/paged_list.dart';

String? _text(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Référence de commande saisie : majuscules, sans espaces autour.
String? _reference(String? value) => _text(value)?.toUpperCase();

// ---------------------------------------------------------------------------
// Commandes
// ---------------------------------------------------------------------------

/// /admin/orders?reference=…&status=…&event=…&refund=1&page=… (sans filtre : toutes).
AdminOrdersQuery adminOrdersQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: OrderStatus.values.where((s) => s != OrderStatus.unknown && s.wire == params['status']).firstOrNull,
    eventId: _text(params['event']),
    reference: _reference(params['reference']),
    refundRequired: params['refund'] == '1',
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminOrdersLocation(AdminOrdersQuery query, {int page = 1}) => Routes.adminOrdersWith(
  reference: query.reference,
  status: query.status?.wire,
  event: query.eventId,
  refund: query.refundRequired,
  page: page,
);

// ---------------------------------------------------------------------------
// Paiements
// ---------------------------------------------------------------------------

/// /admin/payments?reference=…&status=…&provider=…&page=….
AdminPaymentsQuery adminPaymentsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  return (
    status: PaymentStatus.values.where((s) => s != PaymentStatus.unknown && s.wire == params['status']).firstOrNull,
    provider: _text(params['provider'])?.toLowerCase(),
    orderReference: _reference(params['reference']),
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminPaymentsLocation(AdminPaymentsQuery query, {int page = 1}) => Routes.adminPaymentsWith(
  reference: query.orderReference,
  status: query.status?.wire,
  provider: query.provider,
  page: page,
);

// ---------------------------------------------------------------------------
// Journal
// ---------------------------------------------------------------------------

/// Ressources du journal (premier segment après /admin) et leur libellé.
const auditResources = {
  'spaces': 'Lieux',
  'events': 'Événements',
  'organizers': 'Organisateurs',
  'finance': 'Finance',
  'users': 'Comptes',
  'geo': 'Géographie',
  'catalog': 'Catalogue',
  'reviews': 'Avis',
  'announcements': 'Annonces',
  'orders': 'Commandes',
  'payments': 'Paiements',
};

String auditResourceLabel(String resource) => auditResources[resource] ?? resource;

/// Jour « 2026-12-13 » de l'adresse ; null s'il est invalide.
DateTime? parseIsoDay(String? value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value?.trim() ?? '');
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  // 2026-02-31 → refusé (DateTime le décalerait au 3 mars)
  return date.month == month && date.day == day ? date : null;
}

/// /admin/audit?resource=…&outcome=success|failure&from=…&to=…&actor=…&target=…&page=…
/// (période inversée : bornes échangées).
AdminAuditQuery adminAuditQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  var from = parseIsoDay(params['from']);
  var to = parseIsoDay(params['to']);
  if (from != null && to != null && from.isAfter(to)) (from, to) = (to, from);
  return (
    actorId: _text(params['actor']),
    resource: auditResources.containsKey(params['resource']) ? params['resource'] : null,
    targetId: _text(params['target']),
    success: switch (params['outcome']) {
      'success' => true,
      'failure' => false,
      _ => null,
    },
    from: from,
    to: to,
    offset: offsetOfPage(params['page'], adminPageSize),
  );
}

String adminAuditLocation(AdminAuditQuery query, {int page = 1}) => Routes.adminAuditWith(
  resource: query.resource,
  outcome: query.success == null ? null : (query.success! ? 'success' : 'failure'),
  from: query.from == null ? null : isoDay(query.from!),
  to: query.to == null ? null : isoDay(query.to!),
  actor: query.actorId,
  target: query.targetId,
  page: page,
);

/// Journal filtré sur une cible (fiche d'un compte, d'un lieu…).
String auditOfTarget(String targetId) => Routes.adminAuditWith(target: targetId);

/// Journal filtré sur un acteur (actions d'un admin).
String auditOfActor(String actorId) => Routes.adminAuditWith(actor: actorId);

/// Libellés des actions connues (« MÉTHODE /admin/… » du backend).
const _auditActions = {
  'POST /admin/spaces': 'Création d’un lieu',
  'PATCH /admin/spaces/{space_id}': 'Modification d’un lieu',
  'POST /admin/spaces/{space_id}/publish': 'Publication d’un lieu',
  'POST /admin/spaces/{space_id}/reject': 'Refus d’un lieu',
  'POST /admin/spaces/{space_id}/suspend': 'Suspension d’un lieu',
  'POST /admin/spaces/{space_id}/archive': 'Archivage d’un lieu',
  'PUT /admin/spaces/{space_id}/featured': 'Lieu à la une',
  'POST /admin/spaces/{space_id}/managers': 'Équipe d’un lieu : ajout ou rôle',
  'DELETE /admin/spaces/{space_id}/managers/{user_id}': 'Équipe d’un lieu : retrait',
  'POST /admin/events/{event_id}/publish': 'Publication d’un événement',
  'POST /admin/events/{event_id}/reject': 'Refus d’un événement',
  'POST /admin/events/{event_id}/suspend': 'Suspension d’un événement',
  'POST /admin/events/{event_id}/cancel': 'Annulation d’un événement',
  'POST /admin/events/{event_id}/close': 'Clôture d’un événement',
  'PUT /admin/events/{event_id}/featured': 'Événement à la une',
  'PUT /admin/organizers/{organizer_id}/verification': 'Vérification d’un organisateur',
  'POST /admin/organizers/{organizer_id}/suspend': 'Suspension d’un organisateur',
  'POST /admin/organizers/{organizer_id}/reactivate': 'Réactivation d’un organisateur',
  'POST /admin/reviews/reports/{report_id}/resolve': 'Traitement d’un signalement',
  'POST /admin/reviews/{review_id}/hide': 'Masquage d’un avis',
  'POST /admin/reviews/{review_id}/restore': 'Rétablissement d’un avis',
  'POST /admin/announcements/{announcement_id}/remove': 'Retrait d’une annonce',
  'POST /admin/announcements/{announcement_id}/restore': 'Rétablissement d’une annonce',
  'PUT /admin/announcements/{announcement_id}/featured': 'Annonce à la une',
  'POST /admin/finance/commission-rules': 'Nouvelle règle de commission',
  'POST /admin/finance/commission-rules/{rule_id}/deactivate': 'Désactivation d’une règle de commission',
  'POST /admin/finance/adjustments': 'Ajustement de solde',
  'POST /admin/finance/payout-methods/{method_id}/verify': 'Vérification d’un moyen de retrait',
  'POST /admin/finance/payout-methods/{method_id}/disable': 'Désactivation d’un moyen de retrait',
  'POST /admin/finance/withdrawals/{withdrawal_id}/process': 'Traitement d’un retrait',
  'POST /admin/finance/orders/{order_id}/refund': 'Remboursement d’une commande',
  'POST /admin/finance/events/{event_id}/refund': 'Remboursement d’un événement',
  'POST /admin/catalog/categories': 'Nouvelle catégorie de lieux',
  'PATCH /admin/catalog/categories/{category_id}': 'Modification d’une catégorie de lieux',
  'POST /admin/catalog/space-types': 'Nouveau type de lieu',
  'PATCH /admin/catalog/space-types/{type_id}': 'Modification d’un type de lieu',
  'POST /admin/catalog/services': 'Nouveau service',
  'PATCH /admin/catalog/services/{service_id}': 'Modification d’un service',
  'POST /admin/catalog/event-categories': 'Nouvelle catégorie d’événements',
  'PATCH /admin/catalog/event-categories/{category_id}': 'Modification d’une catégorie d’événements',
  'POST /admin/catalog/interests': 'Nouveau centre d’intérêt',
  'PATCH /admin/catalog/interests/{interest_id}': 'Modification d’un centre d’intérêt',
  'POST /admin/geo/regions': 'Nouvelle région',
  'PATCH /admin/geo/regions/{region_id}': 'Modification d’une région',
  'POST /admin/geo/cities': 'Nouvelle ville',
  'PATCH /admin/geo/cities/{city_id}': 'Modification d’une ville',
  'POST /admin/geo/communes': 'Nouvelle commune',
  'PATCH /admin/geo/communes/{commune_id}': 'Modification d’une commune',
  'POST /admin/geo/neighborhoods': 'Nouveau quartier',
  'PATCH /admin/geo/neighborhoods/{neighborhood_id}': 'Modification d’un quartier',
  'PUT /admin/users/{user_id}/status': 'Statut d’un compte',
  'PUT /admin/users/{user_id}/roles': 'Rôles d’un compte',
};

/// Libellé d'une action ; null si elle n'est pas connue (afficher alors méthode et chemin).
String? auditActionLabel(AuditLogEntry entry) => _auditActions['${entry.method} ${entry.path}'];