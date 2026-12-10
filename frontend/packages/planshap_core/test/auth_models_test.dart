import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  final userJson = {
    'id': '0b6f0d3e-7c1a-4b8e-9a51-2f3c1d9e8a10',
    'phone': '+2250700000001',
    'email': null,
    'full_name': 'Awa Koné',
    'avatar_url': null,
    'status': 'active',
    'roles': ['user', 'organizer', 'moderator'],
    'phone_verified_at': null,
    'email_verified_at': null,
    'created_at': '2026-12-01T10:15:00Z',
  };

  test('TokenPair : lecture du JSON du backend (snake_case)', () {
    final pair = TokenPair.fromJson({
      'access_token': 'aaa',
      'refresh_token': 'bbb',
      'token_type': 'bearer',
      'expires_in': 900,
      'user': userJson,
    });
    expect(pair.expiresIn, 900);
    expect(pair.user.fullName, 'Awa Koné');
    expect(pair.user.createdAt.isUtc, isTrue);
  });

  test('rôle inconnu toléré, rôles reconnus', () {
    final user = User.fromJson(userJson);
    expect(user.roles, [UserRole.user, UserRole.organizer, UserRole.unknown]);
    expect(user.roles.isOrganizer, isTrue);
    expect(user.roles.hasBusinessAccess, isTrue);
    expect(user.roles.isAdmin, isFalse);
  });

  test('super_admin compte comme administrateur', () {
    final admin = User.fromJson({...userJson, 'roles': ['user', 'super_admin']});
    expect(admin.roles.isAdmin, isTrue);
  });

  test('Me : JSON à plat + profil', () {
    final me = Me.fromJson({
      ...userJson,
      'profile': {
        'bio': null,
        'bio_public': false,
        'country_code': 'CI',
        'city_id': null,
        'commune_id': null,
        'neighborhood_id': null,
        'city_public': true,
        'language': 'fr',
        'birth_date': '1998-04-12',
        'preferred_activities': null,
      },
      'interest_ids': ['i1', 'i2'],
      'profile_completion': 60,
    });
    expect(me.profile?.countryCode, 'CI');
    expect(me.interestIds, hasLength(2));
    expect(me.toUser().fullName, 'Awa Koné');
  });

  test('InMemoryTokenStorage', () async {
    final storage = InMemoryTokenStorage();
    await storage.writeRefreshToken('r1');
    expect(await storage.readRefreshToken(), 'r1');
    await storage.clear();
    expect(await storage.readRefreshToken(), isNull);
  });
}