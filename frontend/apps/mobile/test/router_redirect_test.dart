import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/router/router.dart';

final _user = User(
  id: 'u1',
  phone: '+2250700000001',
  fullName: 'Awa Koné',
  status: UserStatus.active,
  createdAt: DateTime.utc(2026, 12, 1),
);

String? _redirect(SessionState session, String location) => sessionRedirect(session, Uri.parse(location));

/// Compare chemin + paramètre `from` (indépendant de l'encodage).
void _expectRedirect(String? result, String path, {String? from}) {
  expect(result, isNotNull);
  final uri = Uri.parse(result!);
  expect(uri.path, path);
  expect(uri.queryParameters['from'], from);
}

void main() {
  test('démarrage : écran de démarrage en gardant la page demandée', () {
    _expectRedirect(
      _redirect(const SessionRestoring(), '/events/festival-anoumabo'),
      '/splash',
      from: '/events/festival-anoumabo',
    );
    expect(_redirect(const SessionRestoring(), '/splash'), isNull);
  });

  test('fin du démarrage : retour à la page demandée', () {
    expect(_redirect(const SessionSignedOut(), '/splash?from=%2Fevents%2Fx'), '/events/x');
    expect(_redirect(SessionSignedIn(user: _user), '/splash'), '/home');
  });

  test('non connecté : pages publiques ouvertes, routes à compte → /auth', () {
    expect(_redirect(const SessionSignedOut(), '/explore'), isNull);
    expect(_redirect(const SessionSignedOut(), '/tickets'), isNull); // invitation, pas de redirection
    _expectRedirect(_redirect(const SessionSignedOut(), '/checkout/abc'), '/auth', from: '/checkout/abc');
  });

  test('connecté sur une page d\'auth → page d\'origine', () {
    expect(_redirect(SessionSignedIn(user: _user), '/auth/login?from=%2Ftickets'), '/tickets');
    expect(_redirect(SessionSignedIn(user: _user), '/auth/register'), '/home');
  });

  test('pas de redirection ouverte', () {
    expect(_redirect(SessionSignedIn(user: _user), '/auth/login?from=%2F%2Fevil.example'), '/home');
    expect(_redirect(SessionSignedIn(user: _user), '/auth/login?from=https%3A%2F%2Fevil.example'), '/home');
  });

  test('compte suspendu : toujours /suspended', () {
    expect(_redirect(const SessionSuspended(), '/home'), '/suspended');
    expect(_redirect(const SessionSuspended(), '/suspended'), isNull);
  });

  test('hors ligne : app utilisable', () {
    expect(_redirect(const SessionOffline(), '/home'), isNull);
    expect(_redirect(const SessionOffline(), '/splash'), '/home');
  });
}
