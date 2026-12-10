import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

Map<String, dynamic> _map(Object? json) => Map<String, dynamic>.from(json! as Map);

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// UserUpdate — PATCH /me. Seuls les champs fournis sont envoyés (le backend ignore les absents).
/// Le téléphone ne se modifie pas ici (flux OTP à venir côté backend).
class AccountUpdate {
  const AccountUpdate({this.fullName, this.email, this.avatarUrl});

  final String? fullName;
  final String? email;
  final String? avatarUrl;

  Map<String, Object?> toJson() => {
    'full_name': ?fullName?.trim(),
    'email': ?email?.trim(),
    'avatar_url': ?avatarUrl,
  };
}

/// ProfileUpdate — PATCH /me/profile, champs du formulaire « Modifier mon profil ».
/// Tous ces champs sont envoyés (vide = effacé) ; ville / commune / langue ne sont pas touchées.
class ProfileFormUpdate {
  const ProfileFormUpdate({this.bio, this.bioPublic = false, this.birthDate, this.preferredActivities});

  final String? bio;
  final bool bioPublic;
  final DateTime? birthDate;
  final String? preferredActivities;

  static String? _clean(String? value) {
    final text = value?.trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  Map<String, Object?> toJson() => {
    'bio': _clean(bio),
    'bio_public': bioPublic,
    'birth_date': birthDate == null ? null : _isoDate(birthDate!),
    'preferred_activities': _clean(preferredActivities),
  };
}

/// /me : compte, profil, centres d'intérêt, suppression (anonymisation).
class UsersRepository {
  UsersRepository(this._api);

  final ApiClient _api;

  Future<Me> me() => _api.get('/me', parse: (json) => Me.fromJson(_map(json)));

  Future<Me> updateAccount(AccountUpdate update) =>
      _api.patch('/me', body: update.toJson(), parse: (json) => Me.fromJson(_map(json)));

  Future<Me> updateProfile(ProfileFormUpdate update) =>
      _api.patch('/me/profile', body: update.toJson(), parse: (json) => Me.fromJson(_map(json)));

  /// PUT /me/interests : remplace la liste (catégories d'événements, 30 au plus).
  Future<Me> setInterests(List<String> interestIds) => _api.put(
    '/me/interests',
    body: {'interest_ids': interestIds},
    parse: (json) => Me.fromJson(_map(json)),
  );

  /// DELETE /me : compte anonymisé côté serveur. La session locale doit ensuite être oubliée.
  Future<void> deleteAccount() => _api.delete<void>('/me', parse: ApiClient.noContent);
}

final usersRepositoryProvider = Provider<UsersRepository>((ref) => UsersRepository(ref.watch(apiClientProvider)));