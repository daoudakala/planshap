// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  fullName: json['full_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  status: $enumDecode(
    _$UserStatusEnumMap,
    json['status'],
    unknownValue: UserStatus.unknown,
  ),
  roles:
      (json['roles'] as List<dynamic>?)
          ?.map(
            (e) => $enumDecode(
              _$UserRoleEnumMap,
              e,
              unknownValue: UserRole.unknown,
            ),
          )
          .toList() ??
      const <UserRole>[],
  phoneVerifiedAt: json['phone_verified_at'] == null
      ? null
      : DateTime.parse(json['phone_verified_at'] as String),
  emailVerifiedAt: json['email_verified_at'] == null
      ? null
      : DateTime.parse(json['email_verified_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'email': instance.email,
  'full_name': instance.fullName,
  'avatar_url': instance.avatarUrl,
  'status': _$UserStatusEnumMap[instance.status]!,
  'roles': instance.roles.map((e) => _$UserRoleEnumMap[e]!).toList(),
  'phone_verified_at': instance.phoneVerifiedAt?.toIso8601String(),
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$UserStatusEnumMap = {
  UserStatus.active: 'active',
  UserStatus.suspended: 'suspended',
  UserStatus.deactivated: 'deactivated',
  UserStatus.unknown: 'unknown',
};

const _$UserRoleEnumMap = {
  UserRole.user: 'user',
  UserRole.spaceManager: 'space_manager',
  UserRole.organizer: 'organizer',
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.unknown: 'unknown',
};

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  bio: json['bio'] as String?,
  bioPublic: json['bio_public'] as bool? ?? false,
  countryCode: json['country_code'] as String?,
  cityId: json['city_id'] as String?,
  communeId: json['commune_id'] as String?,
  neighborhoodId: json['neighborhood_id'] as String?,
  cityPublic: json['city_public'] as bool? ?? false,
  language: json['language'] as String? ?? 'fr',
  birthDate: json['birth_date'] == null
      ? null
      : DateTime.parse(json['birth_date'] as String),
  preferredActivities: json['preferred_activities'] as String?,
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'bio': instance.bio,
  'bio_public': instance.bioPublic,
  'country_code': instance.countryCode,
  'city_id': instance.cityId,
  'commune_id': instance.communeId,
  'neighborhood_id': instance.neighborhoodId,
  'city_public': instance.cityPublic,
  'language': instance.language,
  'birth_date': instance.birthDate?.toIso8601String(),
  'preferred_activities': instance.preferredActivities,
};

_Me _$MeFromJson(Map<String, dynamic> json) => _Me(
  id: json['id'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  fullName: json['full_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  status: $enumDecode(
    _$UserStatusEnumMap,
    json['status'],
    unknownValue: UserStatus.unknown,
  ),
  roles:
      (json['roles'] as List<dynamic>?)
          ?.map(
            (e) => $enumDecode(
              _$UserRoleEnumMap,
              e,
              unknownValue: UserRole.unknown,
            ),
          )
          .toList() ??
      const <UserRole>[],
  phoneVerifiedAt: json['phone_verified_at'] == null
      ? null
      : DateTime.parse(json['phone_verified_at'] as String),
  emailVerifiedAt: json['email_verified_at'] == null
      ? null
      : DateTime.parse(json['email_verified_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
  profile: json['profile'] == null
      ? null
      : Profile.fromJson(json['profile'] as Map<String, dynamic>),
  interestIds:
      (json['interest_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  profileCompletion: (json['profile_completion'] as num?)?.toInt() ?? 0,
  hasPassword: json['has_password'] as bool? ?? true,
  googleLinked: json['google_linked'] as bool? ?? false,
);

Map<String, dynamic> _$MeToJson(_Me instance) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'email': instance.email,
  'full_name': instance.fullName,
  'avatar_url': instance.avatarUrl,
  'status': _$UserStatusEnumMap[instance.status]!,
  'roles': instance.roles.map((e) => _$UserRoleEnumMap[e]!).toList(),
  'phone_verified_at': instance.phoneVerifiedAt?.toIso8601String(),
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'profile': instance.profile?.toJson(),
  'interest_ids': instance.interestIds,
  'profile_completion': instance.profileCompletion,
  'has_password': instance.hasPassword,
  'google_linked': instance.googleLinked,
};
