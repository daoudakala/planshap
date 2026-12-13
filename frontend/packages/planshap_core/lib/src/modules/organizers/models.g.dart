// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrganizerBusiness _$OrganizerBusinessFromJson(Map<String, dynamic> json) =>
    _OrganizerBusiness(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      logoUrl: json['logo_url'] as String?,
      cityName: json['city_name'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      cityId: json['city_id'] as String?,
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      legalName: json['legal_name'] as String?,
      rccm: json['rccm'] as String?,
      taxNumber: json['tax_number'] as String?,
      verificationLevel: $enumDecode(
        _$VerificationLevelEnumMap,
        json['verification_level'],
        unknownValue: VerificationLevel.unknown,
      ),
      verificationNote: json['verification_note'] as String?,
      verifiedAt: json['verified_at'] == null
          ? null
          : DateTime.parse(json['verified_at'] as String),
      canSellTickets: json['can_sell_tickets'] as bool? ?? false,
      status: $enumDecode(
        _$OrganizerStatusEnumMap,
        json['status'],
        unknownValue: OrganizerStatus.unknown,
      ),
      suspensionReason: json['suspension_reason'] as String?,
      myRole: $enumDecodeNullable(
        _$OrganizerMemberRoleEnumMap,
        json['my_role'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$OrganizerBusinessToJson(
  _OrganizerBusiness instance,
) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'description': instance.description,
  'logo_url': instance.logoUrl,
  'city_name': instance.cityName,
  'is_verified': instance.isVerified,
  'city_id': instance.cityId,
  'phone': instance.phone,
  'whatsapp': instance.whatsapp,
  'email': instance.email,
  'website': instance.website,
  'legal_name': instance.legalName,
  'rccm': instance.rccm,
  'tax_number': instance.taxNumber,
  'verification_level': _$VerificationLevelEnumMap[instance.verificationLevel]!,
  'verification_note': instance.verificationNote,
  'verified_at': instance.verifiedAt?.toIso8601String(),
  'can_sell_tickets': instance.canSellTickets,
  'status': _$OrganizerStatusEnumMap[instance.status]!,
  'suspension_reason': instance.suspensionReason,
  'my_role': _$OrganizerMemberRoleEnumMap[instance.myRole],
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$VerificationLevelEnumMap = {
  VerificationLevel.accountCreated: 1,
  VerificationLevel.contactVerified: 2,
  VerificationLevel.identityVerified: 3,
  VerificationLevel.sellingEnabled: 4,
  VerificationLevel.unknown: 0,
};

const _$OrganizerStatusEnumMap = {
  OrganizerStatus.active: 'active',
  OrganizerStatus.suspended: 'suspended',
  OrganizerStatus.unknown: 'unknown',
};

const _$OrganizerMemberRoleEnumMap = {
  OrganizerMemberRole.owner: 'owner',
  OrganizerMemberRole.manager: 'manager',
  OrganizerMemberRole.controller: 'controller',
  OrganizerMemberRole.unknown: 'unknown',
};

_OrganizerMember _$OrganizerMemberFromJson(Map<String, dynamic> json) =>
    _OrganizerMember(
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: $enumDecode(
        _$OrganizerMemberRoleEnumMap,
        json['role'],
        unknownValue: OrganizerMemberRole.controller,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$OrganizerMemberToJson(_OrganizerMember instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'full_name': instance.fullName,
      'phone': instance.phone,
      'email': instance.email,
      'avatar_url': instance.avatarUrl,
      'role': _$OrganizerMemberRoleEnumMap[instance.role]!,
      'created_at': instance.createdAt.toIso8601String(),
    };
