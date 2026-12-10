import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('AccountUpdate : seuls les champs fournis, espaces retirés', () {
    expect(const AccountUpdate(fullName: '  Awa Koné ').toJson(), {'full_name': 'Awa Koné'});
    expect(const AccountUpdate().toJson(), isEmpty);
  });

  test('ProfileFormUpdate : date au format AAAA-MM-JJ, vide = null', () {
    final json = ProfileFormUpdate(
      bio: '   ',
      bioPublic: true,
      birthDate: DateTime(1995, 3, 7),
      preferredActivities: ' Concerts ',
    ).toJson();
    expect(json, {
      'bio': null,
      'bio_public': true,
      'birth_date': '1995-03-07',
      'preferred_activities': 'Concerts',
    });
  });
}