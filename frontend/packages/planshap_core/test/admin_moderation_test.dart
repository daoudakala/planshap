import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('SpaceManagerItem : membre de l’équipe d’un lieu', () {
    final owner = SpaceManagerItem.fromJson({
      'user_id': 'u-1',
      'full_name': 'Awa Kone',
      'phone': '+2250701020304',
      'email': null,
      'user_status': 'active',
      'role': 'owner',
      'created_at': '2026-12-12T10:00:00Z',
    });
    expect(owner.role, SpaceManagerRole.owner);
    expect(owner.userStatus, UserStatus.active);
    expect(owner.email, isNull);

    final unknown = SpaceManagerItem.fromJson({
      'user_id': 'u-2',
      'full_name': 'Moussa',
      'phone': '+2250701020305',
      'user_status': 'archived',
      'role': 'manager',
      'created_at': '2026-12-12T10:00:00Z',
    });
    expect(unknown.userStatus, UserStatus.unknown);
    expect(unknown.role, SpaceManagerRole.unknown);
  });

  test('page des listes de l\'administration', () {
    expect(adminPageSize, 20);
  });
}