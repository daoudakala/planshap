// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrganizerBusiness {

 String get id; String get slug; String get name; String? get description; String? get logoUrl; String? get cityName; bool get isVerified; String? get cityId; String? get phone; String? get whatsapp; String? get email; String? get website; String? get legalName; String? get rccm; String? get taxNumber;@JsonKey(unknownEnumValue: VerificationLevel.unknown) VerificationLevel get verificationLevel; String? get verificationNote; DateTime? get verifiedAt; bool get canSellTickets;@JsonKey(unknownEnumValue: OrganizerStatus.unknown) OrganizerStatus get status; String? get suspensionReason;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrganizerMemberRole? get myRole; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of OrganizerBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizerBusinessCopyWith<OrganizerBusiness> get copyWith => _$OrganizerBusinessCopyWithImpl<OrganizerBusiness>(this as OrganizerBusiness, _$identity);

  /// Serializes this OrganizerBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizerBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.email, email) || other.email == email)&&(identical(other.website, website) || other.website == website)&&(identical(other.legalName, legalName) || other.legalName == legalName)&&(identical(other.rccm, rccm) || other.rccm == rccm)&&(identical(other.taxNumber, taxNumber) || other.taxNumber == taxNumber)&&(identical(other.verificationLevel, verificationLevel) || other.verificationLevel == verificationLevel)&&(identical(other.verificationNote, verificationNote) || other.verificationNote == verificationNote)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.canSellTickets, canSellTickets) || other.canSellTickets == canSellTickets)&&(identical(other.status, status) || other.status == status)&&(identical(other.suspensionReason, suspensionReason) || other.suspensionReason == suspensionReason)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,name,description,logoUrl,cityName,isVerified,cityId,phone,whatsapp,email,website,legalName,rccm,taxNumber,verificationLevel,verificationNote,verifiedAt,canSellTickets,status,suspensionReason,myRole,createdAt,updatedAt]);

@override
String toString() {
  return 'OrganizerBusiness(id: $id, slug: $slug, name: $name, description: $description, logoUrl: $logoUrl, cityName: $cityName, isVerified: $isVerified, cityId: $cityId, phone: $phone, whatsapp: $whatsapp, email: $email, website: $website, legalName: $legalName, rccm: $rccm, taxNumber: $taxNumber, verificationLevel: $verificationLevel, verificationNote: $verificationNote, verifiedAt: $verifiedAt, canSellTickets: $canSellTickets, status: $status, suspensionReason: $suspensionReason, myRole: $myRole, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $OrganizerBusinessCopyWith<$Res>  {
  factory $OrganizerBusinessCopyWith(OrganizerBusiness value, $Res Function(OrganizerBusiness) _then) = _$OrganizerBusinessCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String? description, String? logoUrl, String? cityName, bool isVerified, String? cityId, String? phone, String? whatsapp, String? email, String? website, String? legalName, String? rccm, String? taxNumber,@JsonKey(unknownEnumValue: VerificationLevel.unknown) VerificationLevel verificationLevel, String? verificationNote, DateTime? verifiedAt, bool canSellTickets,@JsonKey(unknownEnumValue: OrganizerStatus.unknown) OrganizerStatus status, String? suspensionReason,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrganizerMemberRole? myRole, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$OrganizerBusinessCopyWithImpl<$Res>
    implements $OrganizerBusinessCopyWith<$Res> {
  _$OrganizerBusinessCopyWithImpl(this._self, this._then);

  final OrganizerBusiness _self;
  final $Res Function(OrganizerBusiness) _then;

/// Create a copy of OrganizerBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? cityName = freezed,Object? isVerified = null,Object? cityId = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? email = freezed,Object? website = freezed,Object? legalName = freezed,Object? rccm = freezed,Object? taxNumber = freezed,Object? verificationLevel = null,Object? verificationNote = freezed,Object? verifiedAt = freezed,Object? canSellTickets = null,Object? status = null,Object? suspensionReason = freezed,Object? myRole = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,cityName: freezed == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String?,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,legalName: freezed == legalName ? _self.legalName : legalName // ignore: cast_nullable_to_non_nullable
as String?,rccm: freezed == rccm ? _self.rccm : rccm // ignore: cast_nullable_to_non_nullable
as String?,taxNumber: freezed == taxNumber ? _self.taxNumber : taxNumber // ignore: cast_nullable_to_non_nullable
as String?,verificationLevel: null == verificationLevel ? _self.verificationLevel : verificationLevel // ignore: cast_nullable_to_non_nullable
as VerificationLevel,verificationNote: freezed == verificationNote ? _self.verificationNote : verificationNote // ignore: cast_nullable_to_non_nullable
as String?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canSellTickets: null == canSellTickets ? _self.canSellTickets : canSellTickets // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrganizerStatus,suspensionReason: freezed == suspensionReason ? _self.suspensionReason : suspensionReason // ignore: cast_nullable_to_non_nullable
as String?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizerBusiness].
extension OrganizerBusinessPatterns on OrganizerBusiness {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizerBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizerBusiness() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizerBusiness value)  $default,){
final _that = this;
switch (_that) {
case _OrganizerBusiness():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizerBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizerBusiness() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String? description,  String? logoUrl,  String? cityName,  bool isVerified,  String? cityId,  String? phone,  String? whatsapp,  String? email,  String? website,  String? legalName,  String? rccm,  String? taxNumber, @JsonKey(unknownEnumValue: VerificationLevel.unknown)  VerificationLevel verificationLevel,  String? verificationNote,  DateTime? verifiedAt,  bool canSellTickets, @JsonKey(unknownEnumValue: OrganizerStatus.unknown)  OrganizerStatus status,  String? suspensionReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrganizerMemberRole? myRole,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizerBusiness() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.description,_that.logoUrl,_that.cityName,_that.isVerified,_that.cityId,_that.phone,_that.whatsapp,_that.email,_that.website,_that.legalName,_that.rccm,_that.taxNumber,_that.verificationLevel,_that.verificationNote,_that.verifiedAt,_that.canSellTickets,_that.status,_that.suspensionReason,_that.myRole,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String? description,  String? logoUrl,  String? cityName,  bool isVerified,  String? cityId,  String? phone,  String? whatsapp,  String? email,  String? website,  String? legalName,  String? rccm,  String? taxNumber, @JsonKey(unknownEnumValue: VerificationLevel.unknown)  VerificationLevel verificationLevel,  String? verificationNote,  DateTime? verifiedAt,  bool canSellTickets, @JsonKey(unknownEnumValue: OrganizerStatus.unknown)  OrganizerStatus status,  String? suspensionReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrganizerMemberRole? myRole,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizerBusiness():
return $default(_that.id,_that.slug,_that.name,_that.description,_that.logoUrl,_that.cityName,_that.isVerified,_that.cityId,_that.phone,_that.whatsapp,_that.email,_that.website,_that.legalName,_that.rccm,_that.taxNumber,_that.verificationLevel,_that.verificationNote,_that.verifiedAt,_that.canSellTickets,_that.status,_that.suspensionReason,_that.myRole,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String? description,  String? logoUrl,  String? cityName,  bool isVerified,  String? cityId,  String? phone,  String? whatsapp,  String? email,  String? website,  String? legalName,  String? rccm,  String? taxNumber, @JsonKey(unknownEnumValue: VerificationLevel.unknown)  VerificationLevel verificationLevel,  String? verificationNote,  DateTime? verifiedAt,  bool canSellTickets, @JsonKey(unknownEnumValue: OrganizerStatus.unknown)  OrganizerStatus status,  String? suspensionReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrganizerMemberRole? myRole,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizerBusiness() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.description,_that.logoUrl,_that.cityName,_that.isVerified,_that.cityId,_that.phone,_that.whatsapp,_that.email,_that.website,_that.legalName,_that.rccm,_that.taxNumber,_that.verificationLevel,_that.verificationNote,_that.verifiedAt,_that.canSellTickets,_that.status,_that.suspensionReason,_that.myRole,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizerBusiness extends OrganizerBusiness {
  const _OrganizerBusiness({required this.id, required this.slug, required this.name, this.description, this.logoUrl, this.cityName, this.isVerified = false, this.cityId, this.phone, this.whatsapp, this.email, this.website, this.legalName, this.rccm, this.taxNumber, @JsonKey(unknownEnumValue: VerificationLevel.unknown) required this.verificationLevel, this.verificationNote, this.verifiedAt, this.canSellTickets = false, @JsonKey(unknownEnumValue: OrganizerStatus.unknown) required this.status, this.suspensionReason, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.myRole, required this.createdAt, required this.updatedAt}): super._();
  factory _OrganizerBusiness.fromJson(Map<String, dynamic> json) => _$OrganizerBusinessFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String? description;
@override final  String? logoUrl;
@override final  String? cityName;
@override@JsonKey() final  bool isVerified;
@override final  String? cityId;
@override final  String? phone;
@override final  String? whatsapp;
@override final  String? email;
@override final  String? website;
@override final  String? legalName;
@override final  String? rccm;
@override final  String? taxNumber;
@override@JsonKey(unknownEnumValue: VerificationLevel.unknown) final  VerificationLevel verificationLevel;
@override final  String? verificationNote;
@override final  DateTime? verifiedAt;
@override@JsonKey() final  bool canSellTickets;
@override@JsonKey(unknownEnumValue: OrganizerStatus.unknown) final  OrganizerStatus status;
@override final  String? suspensionReason;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  OrganizerMemberRole? myRole;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of OrganizerBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizerBusinessCopyWith<_OrganizerBusiness> get copyWith => __$OrganizerBusinessCopyWithImpl<_OrganizerBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizerBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizerBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.email, email) || other.email == email)&&(identical(other.website, website) || other.website == website)&&(identical(other.legalName, legalName) || other.legalName == legalName)&&(identical(other.rccm, rccm) || other.rccm == rccm)&&(identical(other.taxNumber, taxNumber) || other.taxNumber == taxNumber)&&(identical(other.verificationLevel, verificationLevel) || other.verificationLevel == verificationLevel)&&(identical(other.verificationNote, verificationNote) || other.verificationNote == verificationNote)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.canSellTickets, canSellTickets) || other.canSellTickets == canSellTickets)&&(identical(other.status, status) || other.status == status)&&(identical(other.suspensionReason, suspensionReason) || other.suspensionReason == suspensionReason)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,name,description,logoUrl,cityName,isVerified,cityId,phone,whatsapp,email,website,legalName,rccm,taxNumber,verificationLevel,verificationNote,verifiedAt,canSellTickets,status,suspensionReason,myRole,createdAt,updatedAt]);

@override
String toString() {
  return 'OrganizerBusiness(id: $id, slug: $slug, name: $name, description: $description, logoUrl: $logoUrl, cityName: $cityName, isVerified: $isVerified, cityId: $cityId, phone: $phone, whatsapp: $whatsapp, email: $email, website: $website, legalName: $legalName, rccm: $rccm, taxNumber: $taxNumber, verificationLevel: $verificationLevel, verificationNote: $verificationNote, verifiedAt: $verifiedAt, canSellTickets: $canSellTickets, status: $status, suspensionReason: $suspensionReason, myRole: $myRole, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizerBusinessCopyWith<$Res> implements $OrganizerBusinessCopyWith<$Res> {
  factory _$OrganizerBusinessCopyWith(_OrganizerBusiness value, $Res Function(_OrganizerBusiness) _then) = __$OrganizerBusinessCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String? description, String? logoUrl, String? cityName, bool isVerified, String? cityId, String? phone, String? whatsapp, String? email, String? website, String? legalName, String? rccm, String? taxNumber,@JsonKey(unknownEnumValue: VerificationLevel.unknown) VerificationLevel verificationLevel, String? verificationNote, DateTime? verifiedAt, bool canSellTickets,@JsonKey(unknownEnumValue: OrganizerStatus.unknown) OrganizerStatus status, String? suspensionReason,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrganizerMemberRole? myRole, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$OrganizerBusinessCopyWithImpl<$Res>
    implements _$OrganizerBusinessCopyWith<$Res> {
  __$OrganizerBusinessCopyWithImpl(this._self, this._then);

  final _OrganizerBusiness _self;
  final $Res Function(_OrganizerBusiness) _then;

/// Create a copy of OrganizerBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? cityName = freezed,Object? isVerified = null,Object? cityId = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? email = freezed,Object? website = freezed,Object? legalName = freezed,Object? rccm = freezed,Object? taxNumber = freezed,Object? verificationLevel = null,Object? verificationNote = freezed,Object? verifiedAt = freezed,Object? canSellTickets = null,Object? status = null,Object? suspensionReason = freezed,Object? myRole = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_OrganizerBusiness(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,cityName: freezed == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String?,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,legalName: freezed == legalName ? _self.legalName : legalName // ignore: cast_nullable_to_non_nullable
as String?,rccm: freezed == rccm ? _self.rccm : rccm // ignore: cast_nullable_to_non_nullable
as String?,taxNumber: freezed == taxNumber ? _self.taxNumber : taxNumber // ignore: cast_nullable_to_non_nullable
as String?,verificationLevel: null == verificationLevel ? _self.verificationLevel : verificationLevel // ignore: cast_nullable_to_non_nullable
as VerificationLevel,verificationNote: freezed == verificationNote ? _self.verificationNote : verificationNote // ignore: cast_nullable_to_non_nullable
as String?,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canSellTickets: null == canSellTickets ? _self.canSellTickets : canSellTickets // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrganizerStatus,suspensionReason: freezed == suspensionReason ? _self.suspensionReason : suspensionReason // ignore: cast_nullable_to_non_nullable
as String?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$OrganizerMember {

 String get userId; String get fullName; String get phone; String? get email; String? get avatarUrl;// Rôle inconnu : traité comme le moins privilégié
@JsonKey(unknownEnumValue: OrganizerMemberRole.controller) OrganizerMemberRole get role; DateTime get createdAt;
/// Create a copy of OrganizerMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizerMemberCopyWith<OrganizerMember> get copyWith => _$OrganizerMemberCopyWithImpl<OrganizerMember>(this as OrganizerMember, _$identity);

  /// Serializes this OrganizerMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizerMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.role, role) || other.role == role)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,phone,email,avatarUrl,role,createdAt);

@override
String toString() {
  return 'OrganizerMember(userId: $userId, fullName: $fullName, phone: $phone, email: $email, avatarUrl: $avatarUrl, role: $role, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $OrganizerMemberCopyWith<$Res>  {
  factory $OrganizerMemberCopyWith(OrganizerMember value, $Res Function(OrganizerMember) _then) = _$OrganizerMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String fullName, String phone, String? email, String? avatarUrl,@JsonKey(unknownEnumValue: OrganizerMemberRole.controller) OrganizerMemberRole role, DateTime createdAt
});




}
/// @nodoc
class _$OrganizerMemberCopyWithImpl<$Res>
    implements $OrganizerMemberCopyWith<$Res> {
  _$OrganizerMemberCopyWithImpl(this._self, this._then);

  final OrganizerMember _self;
  final $Res Function(OrganizerMember) _then;

/// Create a copy of OrganizerMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? avatarUrl = freezed,Object? role = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OrganizerMember].
extension OrganizerMemberPatterns on OrganizerMember {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizerMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizerMember() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizerMember value)  $default,){
final _that = this;
switch (_that) {
case _OrganizerMember():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizerMember value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizerMember() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String fullName,  String phone,  String? email,  String? avatarUrl, @JsonKey(unknownEnumValue: OrganizerMemberRole.controller)  OrganizerMemberRole role,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizerMember() when $default != null:
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.avatarUrl,_that.role,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String fullName,  String phone,  String? email,  String? avatarUrl, @JsonKey(unknownEnumValue: OrganizerMemberRole.controller)  OrganizerMemberRole role,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrganizerMember():
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.avatarUrl,_that.role,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String fullName,  String phone,  String? email,  String? avatarUrl, @JsonKey(unknownEnumValue: OrganizerMemberRole.controller)  OrganizerMemberRole role,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrganizerMember() when $default != null:
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.avatarUrl,_that.role,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizerMember implements OrganizerMember {
  const _OrganizerMember({required this.userId, required this.fullName, required this.phone, this.email, this.avatarUrl, @JsonKey(unknownEnumValue: OrganizerMemberRole.controller) required this.role, required this.createdAt});
  factory _OrganizerMember.fromJson(Map<String, dynamic> json) => _$OrganizerMemberFromJson(json);

@override final  String userId;
@override final  String fullName;
@override final  String phone;
@override final  String? email;
@override final  String? avatarUrl;
// Rôle inconnu : traité comme le moins privilégié
@override@JsonKey(unknownEnumValue: OrganizerMemberRole.controller) final  OrganizerMemberRole role;
@override final  DateTime createdAt;

/// Create a copy of OrganizerMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizerMemberCopyWith<_OrganizerMember> get copyWith => __$OrganizerMemberCopyWithImpl<_OrganizerMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizerMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizerMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.role, role) || other.role == role)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,phone,email,avatarUrl,role,createdAt);

@override
String toString() {
  return 'OrganizerMember(userId: $userId, fullName: $fullName, phone: $phone, email: $email, avatarUrl: $avatarUrl, role: $role, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrganizerMemberCopyWith<$Res> implements $OrganizerMemberCopyWith<$Res> {
  factory _$OrganizerMemberCopyWith(_OrganizerMember value, $Res Function(_OrganizerMember) _then) = __$OrganizerMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String fullName, String phone, String? email, String? avatarUrl,@JsonKey(unknownEnumValue: OrganizerMemberRole.controller) OrganizerMemberRole role, DateTime createdAt
});




}
/// @nodoc
class __$OrganizerMemberCopyWithImpl<$Res>
    implements _$OrganizerMemberCopyWith<$Res> {
  __$OrganizerMemberCopyWithImpl(this._self, this._then);

  final _OrganizerMember _self;
  final $Res Function(_OrganizerMember) _then;

/// Create a copy of OrganizerMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? avatarUrl = freezed,Object? role = null,Object? createdAt = null,}) {
  return _then(_OrganizerMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
