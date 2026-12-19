import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

TokenPair _pair(String access, {String? refresh}) => TokenPair.fromJson({
  'access_token': access,
  'refresh_token': refresh,
  'token_type': 'bearer',
  'expires_in': 900,
  'user': {
    'id': 'u-1',
    'phone': '+2250700000001',
    'email': null,
    'full_name': 'Awa Test',
    'avatar_url': null,
    'status': 'active',
    'roles': ['user'],
    'phone_verified_at': null,
    'email_verified_at': null,
    'created_at': '2026-12-13T10:00:00Z',
  },
});

void main() {
  group('Mode cookie (dashboard Web)', () {
    test('le refresh part sans jeton : le navigateur envoie le cookie', () async {
      String? sent = 'unset';
      final manager = TokenManager(
        storage: const CookieTokenStorage(),
        refresher: (token) async {
          sent = token;
          return _pair('a-2');
        },
      );
      final pair = await manager.refresh();
      expect(sent, isNull);
      expect(pair?.accessToken, 'a-2');
      expect(manager.accessToken, 'a-2');
      expect(manager.usesCookie, isTrue);
    });

    test('pas de session au démarrage : silencieux, sans « session expirée »', () async {
      final manager = TokenManager(
        storage: const CookieTokenStorage(),
        refresher: (_) async => throw const ApiException(code: 'invalid_refresh_token', message: 'x', statusCode: 401),
      );
      final events = <SessionEvent>[];
      manager.events.listen(events.add);
      expect(await manager.refresh(), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(events, isEmpty);
    });

    test('session ouverte qui expire : signalée', () async {
      var calls = 0;
      final manager = TokenManager(
        storage: const CookieTokenStorage(),
        refresher: (_) async {
          calls++;
          throw const ApiException(code: 'invalid_refresh_token', message: 'x', statusCode: 401);
        },
      );
      final events = <SessionEvent>[];
      manager.events.listen(events.add);
      await manager.save(_pair('a-1'));
      expect(await manager.refresh(), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      expect(events, [SessionEvent.expired]);
      expect(manager.accessToken, isNull);
    });
  });

  test('mobile : refresh token stocké et renvoyé comme avant', () async {
    final storage = InMemoryTokenStorage();
    String? sent;
    final manager = TokenManager(
      storage: storage,
      refresher: (token) async {
        sent = token;
        return _pair('a-2', refresh: 'r-2');
      },
    );
    expect(await manager.refresh(), isNull, reason: 'aucun jeton stocké : pas d’appel');
    await manager.save(_pair('a-1', refresh: 'r-1'));
    expect(await storage.readRefreshToken(), 'r-1');
    await manager.refresh();
    expect(sent, 'r-1');
    expect(await storage.readRefreshToken(), 'r-2');
  });
}