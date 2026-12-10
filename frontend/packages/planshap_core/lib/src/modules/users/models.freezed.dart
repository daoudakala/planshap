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
mixin _$User {

 String get id; String get phone; String? get email; String get fullName; String? get avatarUrl;@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus get status;@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> get roles; DateTime? get phoneVerifiedAt; DateTime? get emailVerifiedAt; DateTime get createdAt;
/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserCopyWith<User> get copyWith => _$UserCopyWithImpl<User>(this as User, _$identity);

  /// Serializes this User to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is User&&(identical(other.id, id) || other.id == id)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.roles, roles)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,phone,email,fullName,avatarUrl,status,const DeepCollectionEquality().hash(roles),phoneVerifiedAt,emailVerifiedAt,createdAt);

@override
String toString() {
  return 'User(id: $id, phone: $phone, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, status: $status, roles: $roles, phoneVerifiedAt: $phoneVerifiedAt, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $UserCopyWith<$Res>  {
  factory $UserCopyWith(User value, $Res Function(User) _then) = _$UserCopyWithImpl;
@useResult
$Res call({
 String id, String phone, String? email, String fullName, String? avatarUrl,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus status,@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> roles, DateTime? phoneVerifiedAt, DateTime? emailVerifiedAt, DateTime createdAt
});




}
/// @nodoc
class _$UserCopyWithImpl<$Res>
    implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? phone = null,Object? email = freezed,Object? fullName = null,Object? avatarUrl = freezed,Object? status = null,Object? roles = null,Object? phoneVerifiedAt = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,roles: null == roles ? _self.roles : roles // ignore: cast_nullable_to_non_nullable
as List<UserRole>,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _User value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _User value)  $default,){
final _that = this;
switch (_that) {
case _User():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _User value)?  $default,){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _User():
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _User implements User {
  const _User({required this.id, required this.phone, this.email, required this.fullName, this.avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown) required this.status, @JsonKey(unknownEnumValue: UserRole.unknown) final  List<UserRole> roles = const <UserRole>[], this.phoneVerifiedAt, this.emailVerifiedAt, required this.createdAt}): _roles = roles;
  factory _User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

@override final  String id;
@override final  String phone;
@override final  String? email;
@override final  String fullName;
@override final  String? avatarUrl;
@override@JsonKey(unknownEnumValue: UserStatus.unknown) final  UserStatus status;
 final  List<UserRole> _roles;
@override@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> get roles {
  if (_roles is EqualUnmodifiableListView) return _roles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roles);
}

@override final  DateTime? phoneVerifiedAt;
@override final  DateTime? emailVerifiedAt;
@override final  DateTime createdAt;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserCopyWith<_User> get copyWith => __$UserCopyWithImpl<_User>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _User&&(identical(other.id, id) || other.id == id)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._roles, _roles)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,phone,email,fullName,avatarUrl,status,const DeepCollectionEquality().hash(_roles),phoneVerifiedAt,emailVerifiedAt,createdAt);

@override
String toString() {
  return 'User(id: $id, phone: $phone, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, status: $status, roles: $roles, phoneVerifiedAt: $phoneVerifiedAt, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) = __$UserCopyWithImpl;
@override @useResult
$Res call({
 String id, String phone, String? email, String fullName, String? avatarUrl,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus status,@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> roles, DateTime? phoneVerifiedAt, DateTime? emailVerifiedAt, DateTime createdAt
});




}
/// @nodoc
class __$UserCopyWithImpl<$Res>
    implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? phone = null,Object? email = freezed,Object? fullName = null,Object? avatarUrl = freezed,Object? status = null,Object? roles = null,Object? phoneVerifiedAt = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = null,}) {
  return _then(_User(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,roles: null == roles ? _self._roles : roles // ignore: cast_nullable_to_non_nullable
as List<UserRole>,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$Profile {

 String? get bio; bool get bioPublic; String? get countryCode; String? get cityId; String? get communeId; String? get neighborhoodId; bool get cityPublic; String get language; DateTime? get birthDate; String? get preferredActivities;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.bioPublic, bioPublic) || other.bioPublic == bioPublic)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.cityPublic, cityPublic) || other.cityPublic == cityPublic)&&(identical(other.language, language) || other.language == language)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.preferredActivities, preferredActivities) || other.preferredActivities == preferredActivities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bio,bioPublic,countryCode,cityId,communeId,neighborhoodId,cityPublic,language,birthDate,preferredActivities);

@override
String toString() {
  return 'Profile(bio: $bio, bioPublic: $bioPublic, countryCode: $countryCode, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, cityPublic: $cityPublic, language: $language, birthDate: $birthDate, preferredActivities: $preferredActivities)';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String? bio, bool bioPublic, String? countryCode, String? cityId, String? communeId, String? neighborhoodId, bool cityPublic, String language, DateTime? birthDate, String? preferredActivities
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bio = freezed,Object? bioPublic = null,Object? countryCode = freezed,Object? cityId = freezed,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? cityPublic = null,Object? language = null,Object? birthDate = freezed,Object? preferredActivities = freezed,}) {
  return _then(_self.copyWith(
bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,bioPublic: null == bioPublic ? _self.bioPublic : bioPublic // ignore: cast_nullable_to_non_nullable
as bool,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,cityPublic: null == cityPublic ? _self.cityPublic : cityPublic // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,preferredActivities: freezed == preferredActivities ? _self.preferredActivities : preferredActivities // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? bio,  bool bioPublic,  String? countryCode,  String? cityId,  String? communeId,  String? neighborhoodId,  bool cityPublic,  String language,  DateTime? birthDate,  String? preferredActivities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.bio,_that.bioPublic,_that.countryCode,_that.cityId,_that.communeId,_that.neighborhoodId,_that.cityPublic,_that.language,_that.birthDate,_that.preferredActivities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? bio,  bool bioPublic,  String? countryCode,  String? cityId,  String? communeId,  String? neighborhoodId,  bool cityPublic,  String language,  DateTime? birthDate,  String? preferredActivities)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.bio,_that.bioPublic,_that.countryCode,_that.cityId,_that.communeId,_that.neighborhoodId,_that.cityPublic,_that.language,_that.birthDate,_that.preferredActivities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? bio,  bool bioPublic,  String? countryCode,  String? cityId,  String? communeId,  String? neighborhoodId,  bool cityPublic,  String language,  DateTime? birthDate,  String? preferredActivities)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.bio,_that.bioPublic,_that.countryCode,_that.cityId,_that.communeId,_that.neighborhoodId,_that.cityPublic,_that.language,_that.birthDate,_that.preferredActivities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile implements Profile {
  const _Profile({this.bio, this.bioPublic = false, this.countryCode, this.cityId, this.communeId, this.neighborhoodId, this.cityPublic = false, this.language = 'fr', this.birthDate, this.preferredActivities});
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String? bio;
@override@JsonKey() final  bool bioPublic;
@override final  String? countryCode;
@override final  String? cityId;
@override final  String? communeId;
@override final  String? neighborhoodId;
@override@JsonKey() final  bool cityPublic;
@override@JsonKey() final  String language;
@override final  DateTime? birthDate;
@override final  String? preferredActivities;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.bioPublic, bioPublic) || other.bioPublic == bioPublic)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.cityPublic, cityPublic) || other.cityPublic == cityPublic)&&(identical(other.language, language) || other.language == language)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.preferredActivities, preferredActivities) || other.preferredActivities == preferredActivities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bio,bioPublic,countryCode,cityId,communeId,neighborhoodId,cityPublic,language,birthDate,preferredActivities);

@override
String toString() {
  return 'Profile(bio: $bio, bioPublic: $bioPublic, countryCode: $countryCode, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, cityPublic: $cityPublic, language: $language, birthDate: $birthDate, preferredActivities: $preferredActivities)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String? bio, bool bioPublic, String? countryCode, String? cityId, String? communeId, String? neighborhoodId, bool cityPublic, String language, DateTime? birthDate, String? preferredActivities
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bio = freezed,Object? bioPublic = null,Object? countryCode = freezed,Object? cityId = freezed,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? cityPublic = null,Object? language = null,Object? birthDate = freezed,Object? preferredActivities = freezed,}) {
  return _then(_Profile(
bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,bioPublic: null == bioPublic ? _self.bioPublic : bioPublic // ignore: cast_nullable_to_non_nullable
as bool,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,cityPublic: null == cityPublic ? _self.cityPublic : cityPublic // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,preferredActivities: freezed == preferredActivities ? _self.preferredActivities : preferredActivities // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Me {

 String get id; String get phone; String? get email; String get fullName; String? get avatarUrl;@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus get status;@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> get roles; DateTime? get phoneVerifiedAt; DateTime? get emailVerifiedAt; DateTime get createdAt; Profile? get profile; List<String> get interestIds; int get profileCompletion;/// false : compte créé avec Google, sans mot de passe (pas de « Changer le mot de passe »).
 bool get hasPassword; bool get googleLinked;
/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeCopyWith<Me> get copyWith => _$MeCopyWithImpl<Me>(this as Me, _$identity);

  /// Serializes this Me to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Me&&(identical(other.id, id) || other.id == id)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.roles, roles)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other.interestIds, interestIds)&&(identical(other.profileCompletion, profileCompletion) || other.profileCompletion == profileCompletion)&&(identical(other.hasPassword, hasPassword) || other.hasPassword == hasPassword)&&(identical(other.googleLinked, googleLinked) || other.googleLinked == googleLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,phone,email,fullName,avatarUrl,status,const DeepCollectionEquality().hash(roles),phoneVerifiedAt,emailVerifiedAt,createdAt,profile,const DeepCollectionEquality().hash(interestIds),profileCompletion,hasPassword,googleLinked);

@override
String toString() {
  return 'Me(id: $id, phone: $phone, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, status: $status, roles: $roles, phoneVerifiedAt: $phoneVerifiedAt, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt, profile: $profile, interestIds: $interestIds, profileCompletion: $profileCompletion, hasPassword: $hasPassword, googleLinked: $googleLinked)';
}


}

/// @nodoc
abstract mixin class $MeCopyWith<$Res>  {
  factory $MeCopyWith(Me value, $Res Function(Me) _then) = _$MeCopyWithImpl;
@useResult
$Res call({
 String id, String phone, String? email, String fullName, String? avatarUrl,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus status,@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> roles, DateTime? phoneVerifiedAt, DateTime? emailVerifiedAt, DateTime createdAt, Profile? profile, List<String> interestIds, int profileCompletion, bool hasPassword, bool googleLinked
});


$ProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$MeCopyWithImpl<$Res>
    implements $MeCopyWith<$Res> {
  _$MeCopyWithImpl(this._self, this._then);

  final Me _self;
  final $Res Function(Me) _then;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? phone = null,Object? email = freezed,Object? fullName = null,Object? avatarUrl = freezed,Object? status = null,Object? roles = null,Object? phoneVerifiedAt = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = null,Object? profile = freezed,Object? interestIds = null,Object? profileCompletion = null,Object? hasPassword = null,Object? googleLinked = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,roles: null == roles ? _self.roles : roles // ignore: cast_nullable_to_non_nullable
as List<UserRole>,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as Profile?,interestIds: null == interestIds ? _self.interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as List<String>,profileCompletion: null == profileCompletion ? _self.profileCompletion : profileCompletion // ignore: cast_nullable_to_non_nullable
as int,hasPassword: null == hasPassword ? _self.hasPassword : hasPassword // ignore: cast_nullable_to_non_nullable
as bool,googleLinked: null == googleLinked ? _self.googleLinked : googleLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [Me].
extension MePatterns on Me {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Me value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Me() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Me value)  $default,){
final _that = this;
switch (_that) {
case _Me():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Me value)?  $default,){
final _that = this;
switch (_that) {
case _Me() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt,  Profile? profile,  List<String> interestIds,  int profileCompletion,  bool hasPassword,  bool googleLinked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Me() when $default != null:
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt,_that.profile,_that.interestIds,_that.profileCompletion,_that.hasPassword,_that.googleLinked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt,  Profile? profile,  List<String> interestIds,  int profileCompletion,  bool hasPassword,  bool googleLinked)  $default,) {final _that = this;
switch (_that) {
case _Me():
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt,_that.profile,_that.interestIds,_that.profileCompletion,_that.hasPassword,_that.googleLinked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String phone,  String? email,  String fullName,  String? avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus status, @JsonKey(unknownEnumValue: UserRole.unknown)  List<UserRole> roles,  DateTime? phoneVerifiedAt,  DateTime? emailVerifiedAt,  DateTime createdAt,  Profile? profile,  List<String> interestIds,  int profileCompletion,  bool hasPassword,  bool googleLinked)?  $default,) {final _that = this;
switch (_that) {
case _Me() when $default != null:
return $default(_that.id,_that.phone,_that.email,_that.fullName,_that.avatarUrl,_that.status,_that.roles,_that.phoneVerifiedAt,_that.emailVerifiedAt,_that.createdAt,_that.profile,_that.interestIds,_that.profileCompletion,_that.hasPassword,_that.googleLinked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Me extends Me {
  const _Me({required this.id, required this.phone, this.email, required this.fullName, this.avatarUrl, @JsonKey(unknownEnumValue: UserStatus.unknown) required this.status, @JsonKey(unknownEnumValue: UserRole.unknown) final  List<UserRole> roles = const <UserRole>[], this.phoneVerifiedAt, this.emailVerifiedAt, required this.createdAt, this.profile, final  List<String> interestIds = const <String>[], this.profileCompletion = 0, this.hasPassword = true, this.googleLinked = false}): _roles = roles,_interestIds = interestIds,super._();
  factory _Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);

@override final  String id;
@override final  String phone;
@override final  String? email;
@override final  String fullName;
@override final  String? avatarUrl;
@override@JsonKey(unknownEnumValue: UserStatus.unknown) final  UserStatus status;
 final  List<UserRole> _roles;
@override@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> get roles {
  if (_roles is EqualUnmodifiableListView) return _roles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roles);
}

@override final  DateTime? phoneVerifiedAt;
@override final  DateTime? emailVerifiedAt;
@override final  DateTime createdAt;
@override final  Profile? profile;
 final  List<String> _interestIds;
@override@JsonKey() List<String> get interestIds {
  if (_interestIds is EqualUnmodifiableListView) return _interestIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestIds);
}

@override@JsonKey() final  int profileCompletion;
/// false : compte créé avec Google, sans mot de passe (pas de « Changer le mot de passe »).
@override@JsonKey() final  bool hasPassword;
@override@JsonKey() final  bool googleLinked;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeCopyWith<_Me> get copyWith => __$MeCopyWithImpl<_Me>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Me&&(identical(other.id, id) || other.id == id)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._roles, _roles)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other._interestIds, _interestIds)&&(identical(other.profileCompletion, profileCompletion) || other.profileCompletion == profileCompletion)&&(identical(other.hasPassword, hasPassword) || other.hasPassword == hasPassword)&&(identical(other.googleLinked, googleLinked) || other.googleLinked == googleLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,phone,email,fullName,avatarUrl,status,const DeepCollectionEquality().hash(_roles),phoneVerifiedAt,emailVerifiedAt,createdAt,profile,const DeepCollectionEquality().hash(_interestIds),profileCompletion,hasPassword,googleLinked);

@override
String toString() {
  return 'Me(id: $id, phone: $phone, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, status: $status, roles: $roles, phoneVerifiedAt: $phoneVerifiedAt, emailVerifiedAt: $emailVerifiedAt, createdAt: $createdAt, profile: $profile, interestIds: $interestIds, profileCompletion: $profileCompletion, hasPassword: $hasPassword, googleLinked: $googleLinked)';
}


}

/// @nodoc
abstract mixin class _$MeCopyWith<$Res> implements $MeCopyWith<$Res> {
  factory _$MeCopyWith(_Me value, $Res Function(_Me) _then) = __$MeCopyWithImpl;
@override @useResult
$Res call({
 String id, String phone, String? email, String fullName, String? avatarUrl,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus status,@JsonKey(unknownEnumValue: UserRole.unknown) List<UserRole> roles, DateTime? phoneVerifiedAt, DateTime? emailVerifiedAt, DateTime createdAt, Profile? profile, List<String> interestIds, int profileCompletion, bool hasPassword, bool googleLinked
});


@override $ProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class __$MeCopyWithImpl<$Res>
    implements _$MeCopyWith<$Res> {
  __$MeCopyWithImpl(this._self, this._then);

  final _Me _self;
  final $Res Function(_Me) _then;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? phone = null,Object? email = freezed,Object? fullName = null,Object? avatarUrl = freezed,Object? status = null,Object? roles = null,Object? phoneVerifiedAt = freezed,Object? emailVerifiedAt = freezed,Object? createdAt = null,Object? profile = freezed,Object? interestIds = null,Object? profileCompletion = null,Object? hasPassword = null,Object? googleLinked = null,}) {
  return _then(_Me(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,roles: null == roles ? _self._roles : roles // ignore: cast_nullable_to_non_nullable
as List<UserRole>,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as Profile?,interestIds: null == interestIds ? _self._interestIds : interestIds // ignore: cast_nullable_to_non_nullable
as List<String>,profileCompletion: null == profileCompletion ? _self.profileCompletion : profileCompletion // ignore: cast_nullable_to_non_nullable
as int,hasPassword: null == hasPassword ? _self.hasPassword : hasPassword // ignore: cast_nullable_to_non_nullable
as bool,googleLinked: null == googleLinked ? _self.googleLinked : googleLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $ProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
