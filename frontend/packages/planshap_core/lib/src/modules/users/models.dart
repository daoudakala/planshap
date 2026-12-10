import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Miroir de core/enums.UserRole. `unknown` : rôle ajouté côté serveur après cette version de l'app.
@JsonEnum(fieldRename: FieldRename.snake)
enum UserRole {
  user('Utilisateur'),
  spaceManager('Gestionnaire de lieu'),
  organizer('Organisateur'),
  admin('Administrateur'),
  superAdmin('Super administrateur'),
  unknown('Inconnu');

  const UserRole(this.label);
  final String label;
}

/// Miroir de core/enums.UserStatus (deactivated = compte supprimé, données anonymisées).
@JsonEnum(fieldRename: FieldRename.snake)
enum UserStatus {
  active('Actif'),
  suspended('Suspendu'),
  deactivated('Supprimé'),
  unknown('Inconnu');

  const UserStatus(this.label);
  final String label;
}

/// Raccourcis d'affichage. Le backend reste seul juge des droits.
extension UserRoleChecks on List<UserRole> {
  bool get isAdmin => contains(UserRole.admin) || contains(UserRole.superAdmin);
  bool get isSuperAdmin => contains(UserRole.superAdmin);
  bool get isSpaceManager => contains(UserRole.spaceManager);
  bool get isOrganizer => contains(UserRole.organizer);

  /// Accès à l'espace Business du dashboard.
  bool get hasBusinessAccess => isSpaceManager || isOrganizer;
}

/// UserOut.
@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String phone,
    String? email,
    required String fullName,
    String? avatarUrl,
    @JsonKey(unknownEnumValue: UserStatus.unknown) required UserStatus status,
    @JsonKey(unknownEnumValue: UserRole.unknown)
    @Default(<UserRole>[])
    List<UserRole> roles,
    DateTime? phoneVerifiedAt,
    DateTime? emailVerifiedAt,
    required DateTime createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

/// ProfileOut.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    String? bio,
    @Default(false) bool bioPublic,
    String? countryCode,
    String? cityId,
    String? communeId,
    String? neighborhoodId,
    @Default(false) bool cityPublic,
    @Default('fr') String language,
    DateTime? birthDate,
    String? preferredActivities,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}

/// MeOut (GET /me) : UserOut + profil + centres d'intérêt + complétion.
/// JSON « à plat » côté backend (héritage Pydantic) : mêmes champs que User, plus les siens.
@freezed
abstract class Me with _$Me {
  const Me._();

  const factory Me({
    required String id,
    required String phone,
    String? email,
    required String fullName,
    String? avatarUrl,
    @JsonKey(unknownEnumValue: UserStatus.unknown) required UserStatus status,
    @JsonKey(unknownEnumValue: UserRole.unknown)
    @Default(<UserRole>[])
    List<UserRole> roles,
    DateTime? phoneVerifiedAt,
    DateTime? emailVerifiedAt,
    required DateTime createdAt,
    Profile? profile,
    @Default(<String>[]) List<String> interestIds,
    @Default(0) int profileCompletion,
    /// false : compte créé avec Google, sans mot de passe (pas de « Changer le mot de passe »).
    @Default(true) bool hasPassword,
    @Default(false) bool googleLinked,
  }) = _Me;

  factory Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);

  /// Vue « compte » seule (ex. après un PATCH /me, ou pour un composant qui attend un User).
  User toUser() => User(
    id: id,
    phone: phone,
    email: email,
    fullName: fullName,
    avatarUrl: avatarUrl,
    status: status,
    roles: roles,
    phoneVerifiedAt: phoneVerifiedAt,
    emailVerifiedAt: emailVerifiedAt,
    createdAt: createdAt,
  );
}
