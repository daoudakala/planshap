import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/admin/application/admin_moderation.dart';
import 'package:planshap_dashboard/features/admin/presentation/admin_commissions_screen.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shell/dashboard_shell.dart';

void main() {
  group('File des événements dans l’adresse', () {
    test('sans statut : la file à valider', () {
      final query = adminEventsQueryFromUri(Uri.parse('/admin/events'));
      expect(query, (status: EventStatus.pendingReview, q: null, organizerId: null, offset: 0));
    });

    test('tous les statuts, statut précis, statut inconnu', () {
      expect(adminEventsQueryFromUri(Uri.parse('/admin/events?status=all')).status, isNull);
      expect(adminEventsQueryFromUri(Uri.parse('/admin/events?status=published')).status, EventStatus.published);
      expect(adminEventsQueryFromUri(Uri.parse('/admin/events?status=bogus')).status, EventStatus.pendingReview);
    });

    test('recherche nettoyée et page', () {
      final query = adminEventsQueryFromUri(Uri.parse('/admin/events?q=%20zouglou%20&page=3'));
      expect((query.q, query.offset), ('zouglou', 40));
      expect(adminEventsQueryFromUri(Uri.parse('/admin/events?q=%20%20')).q, isNull);
    });

    test('aller-retour', () {
      for (final location in [
        '/admin/events',
        '/admin/events?status=all',
        '/admin/events?status=suspended&q=nuit&page=2',
        '/admin/events?status=all&organizer=org-1',
      ]) {
        final query = adminEventsQueryFromUri(Uri.parse(location));
        expect(adminEventsLocation(query, page: offsetPage(query.offset)), location);
      }
    });
  });

  group('File des lieux dans l’adresse', () {
    test('filtres', () {
      final query = adminSpacesQueryFromUri(Uri.parse('/admin/spaces?status=all&city=c1&category=k1&q=maquis'));
      expect(query, (status: null, q: 'maquis', cityId: 'c1', categoryId: 'k1', offset: 0));
      expect(adminSpacesQueryFromUri(Uri.parse('/admin/spaces')).status, SpaceStatus.pendingReview);
    });

    test('aller-retour', () {
      for (final location in ['/admin/spaces', '/admin/spaces?status=published&city=c1&page=2']) {
        final query = adminSpacesQueryFromUri(Uri.parse(location));
        expect(adminSpacesLocation(query, page: offsetPage(query.offset)), location);
      }
    });
  });

  group('Organisateurs dans l’adresse', () {
    test('actifs par défaut, tous, suspendus, niveau', () {
      expect(adminOrganizersQueryFromUri(Uri.parse('/admin/organizers')), (
        status: OrganizerStatus.active,
        level: null,
        q: null,
        offset: 0,
      ));
      expect(adminOrganizersQueryFromUri(Uri.parse('/admin/organizers?status=all')).status, isNull);
      final query = adminOrganizersQueryFromUri(Uri.parse('/admin/organizers?status=suspended&level=4&q=prod'));
      expect((query.status, query.level, query.q), (OrganizerStatus.suspended, VerificationLevel.sellingEnabled, 'prod'));
      expect(adminOrganizersQueryFromUri(Uri.parse('/admin/organizers?level=9')).level, isNull);
    });

    test('aller-retour', () {
      for (final location in [
        '/admin/organizers',
        '/admin/organizers?status=all&level=3',
        '/admin/organizers?status=suspended&q=zouglou&page=2',
      ]) {
        final query = adminOrganizersQueryFromUri(Uri.parse(location));
        expect(adminOrganizersLocation(query, page: offsetPage(query.offset)), location);
      }
    });
  });

  group('Changement de niveau', () {
    const level2 = VerificationLevel.contactVerified;
    const level3 = VerificationLevel.identityVerified;
    const level4 = VerificationLevel.sellingEnabled;

    test('note obligatoire seulement quand le niveau baisse', () {
      expect(verificationNoteRequired(level4, level2), isTrue);
      expect(verificationNoteRequired(level2, level4), isFalse);
      expect(verificationNoteRequired(level3, level3), isFalse);
    });

    test('vente payante ouverte ou coupée', () {
      expect(verificationConsequence(level3, level4), contains('pourra vendre'));
      expect(verificationConsequence(level4, level2), contains('arr'));
      expect(verificationConsequence(level2, level3), isNull);
    });
  });

  group('Finance dans l’adresse', () {
    test('retraits : en attente par défaut, organisateur', () {
      expect(adminWithdrawalsQueryFromUri(Uri.parse('/admin/finance/withdrawals')), (
        status: WithdrawalStatus.pending,
        organizerId: null,
        offset: 0,
      ));
      expect(
        adminWithdrawalsQueryFromUri(Uri.parse('/admin/finance/withdrawals?status=bogus')).status,
        WithdrawalStatus.pending,
      );
      for (final location in [
        '/admin/finance/withdrawals',
        '/admin/finance/withdrawals?status=processing&organizer=org-1&page=2',
      ]) {
        final query = adminWithdrawalsQueryFromUri(Uri.parse(location));
        expect(adminWithdrawalsLocation(query, page: offsetPage(query.offset)), location);
      }
    });

    test('moyens de retrait : à vérifier par défaut', () {
      expect(
        adminPayoutMethodsQueryFromUri(Uri.parse('/admin/finance/payout-methods')).status,
        PayoutMethodStatus.pendingVerification,
      );
      for (final location in ['/admin/finance/payout-methods', '/admin/finance/payout-methods?status=verified']) {
        final query = adminPayoutMethodsQueryFromUri(Uri.parse(location));
        expect(adminPayoutMethodsLocation(query, page: offsetPage(query.offset)), location);
      }
    });

    test('commissions : actives par défaut, historique', () {
      expect(adminCommissionsQueryFromUri(Uri.parse('/admin/finance/commissions')).activeOnly, isTrue);
      expect(adminCommissionsQueryFromUri(Uri.parse('/admin/finance/commissions?history=1')).activeOnly, isFalse);
      for (final location in ['/admin/finance/commissions', '/admin/finance/commissions?history=1&page=2']) {
        final query = adminCommissionsQueryFromUri(Uri.parse(location));
        expect(adminCommissionsLocation(query, page: offsetPage(query.offset)), location);
      }
    });
  });

  group('Modération dans l’adresse', () {
    test('signalements : ouverts par défaut, historique', () {
      expect(adminReportsQueryFromUri(Uri.parse('/admin/moderation/reports')), (all: false, offset: 0));
      for (final location in ['/admin/moderation/reports', '/admin/moderation/reports?all=1&page=2']) {
        final query = adminReportsQueryFromUri(Uri.parse(location));
        expect(adminReportsLocation(query, page: offsetPage(query.offset)), location);
      }
    });

    test('avis : masqués par défaut, tous, lieu', () {
      expect(adminReviewsQueryFromUri(Uri.parse('/admin/moderation/reviews')).status, ReviewModerationStatus.hidden);
      expect(adminReviewsQueryFromUri(Uri.parse('/admin/moderation/reviews?status=all')).status, isNull);
      for (final location in [
        '/admin/moderation/reviews',
        '/admin/moderation/reviews?status=all&space=sp-1',
        '/admin/moderation/reviews?status=published&page=3',
      ]) {
        final query = adminReviewsQueryFromUri(Uri.parse(location));
        expect(adminReviewsLocation(query, page: offsetPage(query.offset)), location);
      }
    });

    test('annonces : publiées par défaut, toutes, recherche, lieu', () {
      expect(
        adminAnnouncementsQueryFromUri(Uri.parse('/admin/moderation/announcements')).status,
        AnnouncementStatus.published,
      );
      for (final location in [
        '/admin/moderation/announcements',
        '/admin/moderation/announcements?status=removed&q=promo&space=sp-1',
        '/admin/moderation/announcements?status=all&page=2',
      ]) {
        final query = adminAnnouncementsQueryFromUri(Uri.parse(location));
        expect(adminAnnouncementsLocation(query, page: offsetPage(query.offset)), location);
      }
    });

    test('note en étoiles', () {
      expect(ratingStars(4), '\u2605\u2605\u2605\u2605\u2606');
      expect(ratingStars(0), '\u2606\u2606\u2606\u2606\u2606');
      expect(ratingStars(9), '\u2605\u2605\u2605\u2605\u2605');
    });
  });

  group('Saisies financières', () {
    test('montant d’ajustement signé', () {
      expect(parseSignedAmount('10 000'), 10000);
      expect(parseSignedAmount('-3000'), -3000);
      expect(parseSignedAmount('\u2212 5\u00A0000'), -5000);
      expect(parseSignedAmount('0'), isNull);
      expect(parseSignedAmount('abc'), isNull);
    });

    test('taux de commission', () {
      expect(isValidCommissionPercent('7,5'), isTrue);
      expect(isValidCommissionPercent('0'), isTrue);
      expect(isValidCommissionPercent('50'), isTrue);
      expect(isValidCommissionPercent('60'), isFalse);
      expect(isValidCommissionPercent('-1'), isFalse);
      expect(isValidCommissionPercent(''), isFalse);
    });

    test('cible d’une règle', () {
      CommissionRule rule(String scope, {String? organizer, String? event}) => CommissionRule.fromJson({
        'id': 'r',
        'scope': scope,
        'percent': '5',
        'created_at': '2026-12-12T10:00:00Z',
        'organizer_name': organizer,
        'event_title': event,
      });
      expect(commissionTarget(rule('global')), 'Toute la plateforme');
      expect(commissionTarget(rule('organizer', organizer: 'Zouglou Prod')), 'Zouglou Prod');
      expect(commissionTarget(rule('event', organizer: 'Zouglou Prod', event: 'Nuit')), 'Nuit (Zouglou Prod)');
    });
  });

  group('Comptes dans l’adresse', () {
    AdminUsersQuery read(String location) => adminUsersQueryFromUri(Uri.parse(location));

    test('sans filtre : tous les comptes', () {
      expect(read('/admin/users'), (q: null, role: null, status: null, offset: 0));
      expect(adminUsersLocation((q: null, role: null, status: null, offset: 0)), '/admin/users');
    });

    test('recherche, rôle, statut, page', () {
      final query = read('/admin/users?q=%20Awa%20&role=space_manager&status=suspended&page=2');
      expect(query, (q: 'Awa', role: UserRole.spaceManager, status: UserStatus.suspended, offset: adminPageSize));
    });

    test('valeurs inconnues ignorées (« user » n’est pas un filtre)', () {
      expect(read('/admin/users?role=user&status=banned'), (q: null, role: null, status: null, offset: 0));
      expect(read('/admin/users?role=moderator').role, isNull);
    });

    test('allers-retours', () {
      for (final query in <AdminUsersQuery>[
        (q: 'kone', role: UserRole.organizer, status: null, offset: 0),
        (q: null, role: UserRole.superAdmin, status: UserStatus.deactivated, offset: 0),
        (q: null, role: null, status: UserStatus.active, offset: 0),
      ]) {
        expect(read(adminUsersLocation(query)), query);
      }
      expect(adminUsersLocation((q: null, role: null, status: null, offset: 0), page: 3), '/admin/users?page=3');
    });
  });

  group('Rôles d’un compte', () {
    test('visiteur toujours envoyé, rôles Business cochés', () {
      expect(
        adminRolesToSend(current: [UserRole.user], checked: {UserRole.organizer}, superAdmin: false),
        [UserRole.user, UserRole.organizer],
      );
      expect(
        adminRolesToSend(current: [UserRole.user, UserRole.spaceManager], checked: {}, superAdmin: false),
        [UserRole.user],
      );
    });

    test('admin simple : rôles d’administration du compte conservés, cases ignorées', () {
      expect(
        adminRolesToSend(
          current: [UserRole.user, UserRole.admin],
          checked: {UserRole.organizer, UserRole.superAdmin},
          superAdmin: false,
        ),
        [UserRole.user, UserRole.organizer, UserRole.admin],
      );
    });

    test('super-administrateur : rôles d’administration selon les cases', () {
      expect(
        adminRolesToSend(current: [UserRole.user, UserRole.admin], checked: {UserRole.superAdmin}, superAdmin: true),
        [UserRole.user, UserRole.superAdmin],
      );
    });

    test('résumé du changement', () {
      expect(adminRolesChange([UserRole.user], [UserRole.user]), isNull);
      expect(
        adminRolesChange([UserRole.user, UserRole.spaceManager], [UserRole.user, UserRole.organizer]),
        'Ajout : Organisateur. Retrait : Établissement.',
      );
      // Rôle inconnu (ajouté côté serveur) : jamais annoncé comme retiré
      expect(adminRolesChange([UserRole.user, UserRole.unknown], [UserRole.user]), isNull);
    });
  });

  test('paramètre de statut : file par défaut omise, tous = all', () {
    expect(statusParam('pending_review', pendingWire: 'pending_review'), isNull);
    expect(statusParam(null, pendingWire: 'pending_review'), 'all');
    expect(statusParam('published', pendingWire: 'pending_review'), 'published');
  });

  test('barre latérale : rubrique « À valider »', () {
    final sections = navSectionsFor(const DashboardAccess(admin: true));
    final toReview = sections.firstWhere((s) => s.items.any((i) => i.path == Routes.adminEvents));
    expect(toReview.items.map((i) => i.path), [Routes.adminEvents, Routes.adminSpaces]);
    // Actif aussi sur la fiche d'un élément
    expect(toReview.items.first.isSelected('/admin/events/42'), isTrue);
    expect(navSectionsFor(const DashboardAccess(organizer: true)).any((s) => s.items.any((i) => i.path == Routes.adminEvents)), isFalse);
  });
}

/// Page d'un décalage (pages de 20).
int offsetPage(int offset) => offset ~/ adminPageSize + 1;