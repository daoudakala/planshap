import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

TokenPair _pair(String access, String refresh) => TokenPair(
      accessToken: access,
      refreshToken: refresh,
      expiresIn: 900,
      user: User(
        id: 'u1',
        phone: '+2250700000001',
        fullName: 'Awa Koné',
        status: UserStatus.active,
        createdAt: DateTime.utc(2026, 12, 1),
      ),
    );

void main() {
  test('plusieurs 401 simultanés → un seul appel /auth/refresh', () async {
    final storage = InMemoryTokenStorage('old-refresh');
    final completer = Completer<TokenPair>();
    var calls = 0;
    final manager = TokenManager(
      storage: storage,
      refresher: (_) {
        calls++;
        return completer.future;
      },
    );

    final results = Future.wait([manager.refresh(), manager.refresh(), manager.refresh()]);
    await Future<void>.delayed(Duration.zero);
    completer.complete(_pair('new-access', 'new-refresh'));

    final pairs = await results;
    expect(calls, 1);
    expect(pairs.every((pair) => pair?.accessToken == 'new-access'), isTrue);
    expect(manager.accessToken, 'new-access');
    expect(await storage.readRefreshToken(), 'new-refresh');
  });

  test('refresh refusé → session vidée + événement expired', () async {
    final storage = InMemoryTokenStorage('revoked');
    final manager = TokenManager(
      storage: storage,
      refresher: (_) async => throw const ApiException(
        code: 'unauthorized',
        message: 'Session expirée',
        statusCode: 401,
      ),
    );

    final event = manager.events.first;
    expect(await manager.refresh(), isNull);
    expect(await event, SessionEvent.expired);
    expect(await storage.readRefreshToken(), isNull);
  });

  test('pas de réseau → erreur relancée, refresh token conservé', () async {
    final storage = InMemoryTokenStorage('still-valid');
    final manager = TokenManager(
      storage: storage,
      refresher: (_) async => throw const ApiException(
        code: ApiException.networkError,
        message: 'Connexion impossible',
      ),
    );

    await expectLater(manager.refresh(), throwsA(isA<ApiException>()));
    expect(await storage.readRefreshToken(), 'still-valid');
  });

  test('sans refresh token : pas d\'appel réseau', () async {
    var calls = 0;
    final manager = TokenManager(
      storage: InMemoryTokenStorage(),
      refresher: (_) async {
        calls++;
        return _pair('a', 'r');
      },
    );
    expect(await manager.refresh(), isNull);
    expect(calls, 0);
  });
}