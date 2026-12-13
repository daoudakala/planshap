import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic> _user({List<String> roles = const ['user'], String status = 'active'}) => {
  'id': 'u-1',
  'phone': '+2250700000001',
  'email': 'awa@example.com',
  'full_name': 'Awa Kon\u00E9',
  'avatar_url': null,
  'status': status,
  'roles': roles,
  'phone_verified_at': '2026-12-01T10:00:00Z',
  'email_verified_at': null,
  'created_at': '2026-12-01T10:00:00Z',
  'last_login_at': '2026-12-12T08:30:00Z',
  'updated_at': '2026-12-12T08:30:00Z',
  'has_password': true,
  'google_linked': false,
};

void main() {
  test('UserAdmin : compte, connexion, rôles', () {
    final user = UserAdmin.fromJson(_user(roles: ['user', 'organizer', 'space_manager']));
    expect(user.id, 'u-1');
    expect(user.user.fullName, 'Awa Kon\u00E9');
    expect(user.user.roles, [UserRole.user, UserRole.organizer, UserRole.spaceManager]);
    expect((user.hasPassword, user.googleLinked), (true, false));
    expect(user.lastLoginAt, DateTime.utc(2026, 12, 12, 8, 30));
    expect(user.isAdministrator, isFalse);
    expect(UserAdmin.fromJson(_user(roles: ['user', 'super_admin'])).isAdministrator, isTrue);
  });

  test('UserAdmin : statut ou rôle inconnus, champs absents', () {
    final user = UserAdmin.fromJson({
      ..._user(roles: ['user', 'moderator'], status: 'banned'),
      'has_password': null,
      'google_linked': null,
      'last_login_at': null,
    }..removeWhere((_, value) => value == null));
    expect(user.user.status, UserStatus.unknown);
    expect(user.user.roles, contains(UserRole.unknown));
    expect((user.hasPassword, user.googleLinked, user.lastLoginAt), (false, false, null));
  });

  test('valeurs envoyées au backend', () {
    expect(
      [for (final role in UserRole.values) userRoleWire(role)],
      ['user', 'space_manager', 'organizer', 'admin', 'super_admin', 'unknown'],
    );
    expect(userStatusWire(UserStatus.suspended), 'suspended');
    expect(userStatusWire(UserStatus.active), 'active');
  });
}