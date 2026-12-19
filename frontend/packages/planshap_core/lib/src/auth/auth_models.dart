import 'package:freezed_annotation/freezed_annotation.dart';

import '../modules/users/models.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

/// Choix à l'inscription (écran « Quel type de compte ? »), miroir de core/enums.AccountType.
@JsonEnum(fieldRename: FieldRename.snake)
enum AccountType {
  visitor('Visiteur', 'Je découvre des lieux et des événements'),
  establishment('Établissement', 'Je gère un lieu (maquis, hôtel, plage…)'),
  organizer(
    'Organisateur',
    "J'organise des événements et je vends des billets",
  );

  const AccountType(this.label, this.description);
  final String label;
  final String description;
}

/// TokenPair : réponse de /auth/register, /login, /google et /refresh.
@freezed
abstract class TokenPair with _$TokenPair {
  const factory TokenPair({
    required String accessToken,
    /// null pour le dashboard Web : refresh token en cookie HttpOnly posé par le backend.
    String? refreshToken,
    @Default('bearer') String tokenType,

    /// Durée de validité de l'access token, en secondes.
    required int expiresIn,
    required User user,
  }) = _TokenPair;

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      _$TokenPairFromJson(json);
}
