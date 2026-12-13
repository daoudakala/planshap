import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shell/dashboard_shell.dart';

String? redirect(AuthStatus status, String location, {DashboardAccess access = const DashboardAccess()}) =>
    dashboardRedirect(status: status, access: access, uri: Uri.parse(location));

const spacesOnly = DashboardAccess(spaces: true);
const organizerOnly = DashboardAccess(organizer: true);
const both = DashboardAccess(spaces: true, organizer: true);
const adminOnly = DashboardAccess(admin: true);
const adminOrganizer = DashboardAccess(organizer: true, admin: true);

void main() {
  group('Reprise de session', () {
    test('affiche le démarrage en gardant la page demandée', () {
      expect(redirect(AuthStatus.restoring, '/spaces/abc'), '/splash?from=%2Fspaces%2Fabc');
      expect(redirect(AuthStatus.restoring, '/splash'), isNull);
    });

    test('compte suspendu → /suspended', () {
      expect(redirect(AuthStatus.suspended, '/spaces'), '/suspended');
      expect(redirect(AuthStatus.suspended, '/suspended'), isNull);
    });

    test('serveur injoignable → /offline, puis retour à la page après reconnexion', () {
      expect(redirect(AuthStatus.offline, '/announcements'), '/offline?from=%2Fannouncements');
      expect(
        redirect(AuthStatus.signedIn, '/offline?from=%2Fannouncements', access: spacesOnly),
        '/announcements',
      );
    });
  });

  group('Non connecté', () {
    test('toute page → /login avec retour', () {
      expect(redirect(AuthStatus.signedOut, '/o/42/finance'), '/login?from=%2Fo%2F42%2Ffinance');
      expect(redirect(AuthStatus.signedOut, '/login'), isNull);
    });

    test('« / » et pages système ne sont pas gardées comme retour', () {
      expect(redirect(AuthStatus.signedOut, '/'), '/login');
      expect(redirect(AuthStatus.signedOut, '/no-access'), '/login');
    });

    test('le retour du démarrage est transmis à la connexion', () {
      expect(redirect(AuthStatus.signedOut, '/splash?from=%2Fspaces%2Fabc'), '/login?from=%2Fspaces%2Fabc');
    });
  });

  group('Connecté', () {
    test('sans rôle pro → /no-access', () {
      expect(redirect(AuthStatus.signedIn, '/spaces'), '/no-access');
      expect(redirect(AuthStatus.signedIn, '/no-access'), isNull);
    });

    test('« / » → premier espace disponible', () {
      expect(redirect(AuthStatus.signedIn, '/', access: spacesOnly), '/spaces');
      expect(redirect(AuthStatus.signedIn, '/', access: organizerOnly), '/o');
      expect(redirect(AuthStatus.signedIn, '/', access: both), '/spaces');
      expect(redirect(AuthStatus.signedIn, '/', access: adminOnly), '/admin');
      expect(redirect(AuthStatus.signedIn, '/', access: adminOrganizer), '/admin');
    });

    test('après connexion : retour à la page demandée', () {
      expect(redirect(AuthStatus.signedIn, '/login?from=%2Fspaces%2Fabc', access: spacesOnly), '/spaces/abc');
      expect(redirect(AuthStatus.signedIn, '/login', access: organizerOnly), '/o');
    });

    test('retour vers un espace interdit → page d’arrivée', () {
      expect(redirect(AuthStatus.signedIn, '/login?from=%2Fo%2F42', access: spacesOnly), '/spaces');
    });

    test('espace interdit (lien partagé, rôle retiré) → page d’arrivée', () {
      expect(redirect(AuthStatus.signedIn, '/announcements', access: organizerOnly), '/o');
      expect(redirect(AuthStatus.signedIn, '/o/42/events', access: spacesOnly), '/spaces');
    });

    test('création d’un organisateur ouverte à tout compte connecté', () {
      expect(redirect(AuthStatus.signedIn, '/o/new'), isNull);
      expect(redirect(AuthStatus.signedIn, '/o/new', access: spacesOnly), isNull);
      expect(redirect(AuthStatus.signedIn, '/o/new', access: organizerOnly), isNull);
      // Le reste de l'espace Organisateur reste fermé sans rôle
      expect(redirect(AuthStatus.signedIn, '/o'), '/no-access');
      expect(redirect(AuthStatus.signedIn, '/o', access: spacesOnly), '/spaces');
    });

    test('espace autorisé : pas de redirection', () {
      expect(redirect(AuthStatus.signedIn, '/spaces/abc', access: spacesOnly), isNull);
      expect(redirect(AuthStatus.signedIn, '/o/42/events/7', access: organizerOnly), isNull);
    });
  });

  group('Espace Admin', () {
    test('réservé aux administrateurs', () {
      expect(redirect(AuthStatus.signedIn, '/admin', access: adminOnly), isNull);
      expect(redirect(AuthStatus.signedIn, '/admin', access: both), '/spaces');
      expect(redirect(AuthStatus.signedIn, '/admin/events', access: organizerOnly), '/o');
      expect(redirect(AuthStatus.signedIn, '/admin'), '/no-access');
    });

    test('un admin seul n’a pas les espaces Business', () {
      expect(redirect(AuthStatus.signedIn, '/spaces', access: adminOnly), '/admin');
      expect(redirect(AuthStatus.signedIn, '/o/42', access: adminOnly), '/admin');
      // Création d'un organisateur : ouverte à tout compte connecté
      expect(redirect(AuthStatus.signedIn, '/o/new', access: adminOnly), isNull);
    });

    test('admin et organisateur : garde son espace Organisateur', () {
      expect(redirect(AuthStatus.signedIn, '/o/42/events', access: adminOrganizer), isNull);
      expect(redirect(AuthStatus.signedIn, '/login?from=%2Fo%2F42', access: adminOrganizer), '/o/42');
      expect(redirect(AuthStatus.signedIn, '/login', access: adminOrganizer), '/admin');
    });

    test('un préfixe voisin n’est pas l’espace Admin', () {
      expect(Routes.isAdminArea('/admin'), isTrue);
      expect(Routes.isAdminArea('/admin/users'), isTrue);
      expect(Routes.isAdminArea('/administration'), isFalse);
    });
  });

  group('Retour (from)', () {
    test('refuse les adresses externes et les pages système', () {
      expect(safeFrom('https://evil.example'), isNull);
      expect(safeFrom('//evil.example'), isNull);
      expect(safeFrom('/login'), isNull);
      expect(safeFrom('/'), isNull);
      expect(safeFrom('/spaces?page=2'), '/spaces?page=2');
    });

    test('un from externe est ignoré après connexion', () {
      expect(redirect(AuthStatus.signedIn, '/login?from=https%3A%2F%2Fevil.example', access: spacesOnly), '/spaces');
    });
  });

  group('Adresses organisateur', () {
    test('identifiant de l’organisateur ouvert', () {
      expect(Routes.organizerIdFrom('/o/42'), '42');
      expect(Routes.organizerIdFrom('/o/42/team'), '42');
      expect(Routes.organizerIdFrom('/o'), isNull);
      expect(Routes.organizerIdFrom('/o/new'), isNull);
      expect(Routes.organizerIdFrom('/spaces/42'), isNull);
    });

    test('changement d’organisateur : même rubrique, sans l’élément précis', () {
      expect(Routes.switchOrganizer('/o/a', 'b'), '/o/b');
      expect(Routes.switchOrganizer('/o/a/team', 'b'), '/o/b/team');
      expect(Routes.switchOrganizer('/o/a/events/7', 'b'), '/o/b/events');
    });
  });

  group('Barre latérale', () {
    List<String> labels(List<NavSection> sections, String title) =>
        sections.firstWhere((s) => s.title == title).items.map((i) => i.label).toList();

    test('sections selon les droits', () {
      expect(navSectionsFor(const DashboardAccess()), isEmpty);
      expect(navSectionsFor(spacesOnly).map((s) => s.title), ['Établissement', 'Organisateur']);
      expect(labels(navSectionsFor(spacesOnly), 'Organisateur'), ['Devenir organisateur']);
      expect(navSectionsFor(both).map((s) => s.title), ['Établissement', 'Organisateur']);
      expect(labels(navSectionsFor(both), 'Organisateur'), ['Mes organisateurs']);
      expect(navSectionsFor(adminOnly).map((s) => s.title), ['Administration', '\u00C0 valider', 'Partenaires', 'Finance', 'Mod\u00E9ration', 'Supervision', 'R\u00E9f\u00E9rentiels', 'Comptes']);
      expect(navSectionsFor(adminOrganizer).map((s) => s.title), ['Administration', '\u00C0 valider', 'Partenaires', 'Finance', 'Mod\u00E9ration', 'Supervision', 'R\u00E9f\u00E9rentiels', 'Comptes', 'Organisateur']);
      expect(labels(navSectionsFor(adminOnly), 'Administration'), ["Vue d'ensemble"]);
    });

    test('vue d’ensemble admin active seulement sur /admin', () {
      final overview = navSectionsFor(adminOnly).first.items.single;
      expect(overview.isSelected('/admin'), isTrue);
      expect(overview.isSelected('/admin/users'), isFalse);
    });

    test('organisateur ouvert : rubriques selon le rôle', () {
      expect(labels(navSectionsFor(organizerOnly, organizerId: '42', canManage: true), 'Organisateur'), [
        'Tableau de bord',
        'Événements',
        'Équipe',
        'Finance',
        'Profil',
      ]);
      // Contrôleur (ou rôle pas encore chargé)
      expect(labels(navSectionsFor(organizerOnly, organizerId: '42'), 'Organisateur'), [
        'Tableau de bord',
        'Équipe',
        'Profil',
      ]);
    });

    test('tableau de bord actif seulement sur sa propre adresse', () {
      final home = navSectionsFor(organizerOnly, organizerId: '42', canManage: true).single.items.first;
      expect(home.isSelected('/o/42'), isTrue);
      expect(home.isSelected('/o/42/team'), isFalse);
    });

    test('élément actif sur ses sous-pages, pas sur un préfixe voisin', () {
      const item = NavItem(label: 'Mes lieux', icon: Icons.storefront_outlined, path: '/spaces');
      expect(item.isSelected('/spaces'), isTrue);
      expect(item.isSelected('/spaces/abc'), isTrue);
      expect(item.isSelected('/spaces-archive'), isFalse);
    });
  });
}