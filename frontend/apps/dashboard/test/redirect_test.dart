import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_dashboard/router/access.dart';
import 'package:planshap_dashboard/shell/dashboard_shell.dart';

String? redirect(AuthStatus status, String location, {DashboardAccess access = const DashboardAccess()}) =>
    dashboardRedirect(status: status, access: access, uri: Uri.parse(location));

const spacesOnly = DashboardAccess(spaces: true);
const organizerOnly = DashboardAccess(organizer: true);
const both = DashboardAccess(spaces: true, organizer: true);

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
      expect(redirect(AuthStatus.signedIn, '/offline?from=%2Fannouncements', access: spacesOnly), '/announcements');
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
      expect(redirect(AuthStatus.signedIn, '/spaces', access: const DashboardAccess(admin: true)), '/no-access');
    });

    test('« / » → premier espace disponible', () {
      expect(redirect(AuthStatus.signedIn, '/', access: spacesOnly), '/spaces');
      expect(redirect(AuthStatus.signedIn, '/', access: organizerOnly), '/o');
      expect(redirect(AuthStatus.signedIn, '/', access: both), '/spaces');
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

    test('espace autorisé : pas de redirection', () {
      expect(redirect(AuthStatus.signedIn, '/spaces/abc', access: spacesOnly), isNull);
      expect(redirect(AuthStatus.signedIn, '/o/42/events/7', access: organizerOnly), isNull);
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

  group('Barre latérale', () {
    test('sections selon les droits', () {
      expect(navSectionsFor(const DashboardAccess()), isEmpty);
      expect(navSectionsFor(spacesOnly).map((s) => s.title), ['Établissement']);
      expect(navSectionsFor(both).map((s) => s.title), ['Établissement', 'Organisateur']);
    });

    test('élément actif sur ses sous-pages, pas sur un préfixe voisin', () {
      const item = NavItem(label: 'Mes lieux', icon: Icons.storefront_outlined, path: '/spaces');
      expect(item.isSelected('/spaces'), isTrue);
      expect(item.isSelected('/spaces/abc'), isTrue);
      expect(item.isSelected('/spaces-archive'), isFalse);
    });
  });
}
