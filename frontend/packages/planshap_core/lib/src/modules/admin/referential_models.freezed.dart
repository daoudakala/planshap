// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'referential_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RegionAdmin {

 String get id; String get name; String get slug; int get sortOrder; bool get isActive;
/// Create a copy of RegionAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegionAdminCopyWith<RegionAdmin> get copyWith => _$RegionAdminCopyWithImpl<RegionAdmin>(this as RegionAdmin, _$identity);

  /// Serializes this RegionAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegionAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,sortOrder,isActive);

@override
String toString() {
  return 'RegionAdmin(id: $id, name: $name, slug: $slug, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $RegionAdminCopyWith<$Res>  {
  factory $RegionAdminCopyWith(RegionAdmin value, $Res Function(RegionAdmin) _then) = _$RegionAdminCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, int sortOrder, bool isActive
});




}
/// @nodoc
class _$RegionAdminCopyWithImpl<$Res>
    implements $RegionAdminCopyWith<$Res> {
  _$RegionAdminCopyWithImpl(this._self, this._then);

  final RegionAdmin _self;
  final $Res Function(RegionAdmin) _then;

/// Create a copy of RegionAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RegionAdmin].
extension RegionAdminPatterns on RegionAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegionAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegionAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegionAdmin value)  $default,){
final _that = this;
switch (_that) {
case _RegionAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegionAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _RegionAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegionAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _RegionAdmin():
return $default(_that.id,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _RegionAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegionAdmin implements RegionAdmin {
  const _RegionAdmin({required this.id, required this.name, required this.slug, this.sortOrder = 0, this.isActive = true});
  factory _RegionAdmin.fromJson(Map<String, dynamic> json) => _$RegionAdminFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of RegionAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegionAdminCopyWith<_RegionAdmin> get copyWith => __$RegionAdminCopyWithImpl<_RegionAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegionAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegionAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,sortOrder,isActive);

@override
String toString() {
  return 'RegionAdmin(id: $id, name: $name, slug: $slug, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$RegionAdminCopyWith<$Res> implements $RegionAdminCopyWith<$Res> {
  factory _$RegionAdminCopyWith(_RegionAdmin value, $Res Function(_RegionAdmin) _then) = __$RegionAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, int sortOrder, bool isActive
});




}
/// @nodoc
class __$RegionAdminCopyWithImpl<$Res>
    implements _$RegionAdminCopyWith<$Res> {
  __$RegionAdminCopyWithImpl(this._self, this._then);

  final _RegionAdmin _self;
  final $Res Function(_RegionAdmin) _then;

/// Create a copy of RegionAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_RegionAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CityAdmin {

 String get id; String get regionId; String get name; String get slug; Coordinates? get coordinates; String? get description; String? get coverImageUrl; bool get isFeatured; int get sortOrder; bool get isActive;
/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CityAdminCopyWith<CityAdmin> get copyWith => _$CityAdminCopyWithImpl<CityAdmin>(this as CityAdmin, _$identity);

  /// Serializes this CityAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CityAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.description, description) || other.description == description)&&(identical(other.coverImageUrl, coverImageUrl) || other.coverImageUrl == coverImageUrl)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,regionId,name,slug,coordinates,description,coverImageUrl,isFeatured,sortOrder,isActive);

@override
String toString() {
  return 'CityAdmin(id: $id, regionId: $regionId, name: $name, slug: $slug, coordinates: $coordinates, description: $description, coverImageUrl: $coverImageUrl, isFeatured: $isFeatured, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $CityAdminCopyWith<$Res>  {
  factory $CityAdminCopyWith(CityAdmin value, $Res Function(CityAdmin) _then) = _$CityAdminCopyWithImpl;
@useResult
$Res call({
 String id, String regionId, String name, String slug, Coordinates? coordinates, String? description, String? coverImageUrl, bool isFeatured, int sortOrder, bool isActive
});


$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$CityAdminCopyWithImpl<$Res>
    implements $CityAdminCopyWith<$Res> {
  _$CityAdminCopyWithImpl(this._self, this._then);

  final CityAdmin _self;
  final $Res Function(CityAdmin) _then;

/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? regionId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? description = freezed,Object? coverImageUrl = freezed,Object? isFeatured = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,regionId: null == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [CityAdmin].
extension CityAdminPatterns on CityAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CityAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CityAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CityAdmin value)  $default,){
final _that = this;
switch (_that) {
case _CityAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CityAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _CityAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String regionId,  String name,  String slug,  Coordinates? coordinates,  String? description,  String? coverImageUrl,  bool isFeatured,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CityAdmin() when $default != null:
return $default(_that.id,_that.regionId,_that.name,_that.slug,_that.coordinates,_that.description,_that.coverImageUrl,_that.isFeatured,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String regionId,  String name,  String slug,  Coordinates? coordinates,  String? description,  String? coverImageUrl,  bool isFeatured,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CityAdmin():
return $default(_that.id,_that.regionId,_that.name,_that.slug,_that.coordinates,_that.description,_that.coverImageUrl,_that.isFeatured,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String regionId,  String name,  String slug,  Coordinates? coordinates,  String? description,  String? coverImageUrl,  bool isFeatured,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CityAdmin() when $default != null:
return $default(_that.id,_that.regionId,_that.name,_that.slug,_that.coordinates,_that.description,_that.coverImageUrl,_that.isFeatured,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CityAdmin implements CityAdmin {
  const _CityAdmin({required this.id, required this.regionId, required this.name, required this.slug, this.coordinates, this.description, this.coverImageUrl, this.isFeatured = false, this.sortOrder = 0, this.isActive = true});
  factory _CityAdmin.fromJson(Map<String, dynamic> json) => _$CityAdminFromJson(json);

@override final  String id;
@override final  String regionId;
@override final  String name;
@override final  String slug;
@override final  Coordinates? coordinates;
@override final  String? description;
@override final  String? coverImageUrl;
@override@JsonKey() final  bool isFeatured;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CityAdminCopyWith<_CityAdmin> get copyWith => __$CityAdminCopyWithImpl<_CityAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CityAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CityAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.description, description) || other.description == description)&&(identical(other.coverImageUrl, coverImageUrl) || other.coverImageUrl == coverImageUrl)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,regionId,name,slug,coordinates,description,coverImageUrl,isFeatured,sortOrder,isActive);

@override
String toString() {
  return 'CityAdmin(id: $id, regionId: $regionId, name: $name, slug: $slug, coordinates: $coordinates, description: $description, coverImageUrl: $coverImageUrl, isFeatured: $isFeatured, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CityAdminCopyWith<$Res> implements $CityAdminCopyWith<$Res> {
  factory _$CityAdminCopyWith(_CityAdmin value, $Res Function(_CityAdmin) _then) = __$CityAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String regionId, String name, String slug, Coordinates? coordinates, String? description, String? coverImageUrl, bool isFeatured, int sortOrder, bool isActive
});


@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$CityAdminCopyWithImpl<$Res>
    implements _$CityAdminCopyWith<$Res> {
  __$CityAdminCopyWithImpl(this._self, this._then);

  final _CityAdmin _self;
  final $Res Function(_CityAdmin) _then;

/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? regionId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? description = freezed,Object? coverImageUrl = freezed,Object? isFeatured = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_CityAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,regionId: null == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,coverImageUrl: freezed == coverImageUrl ? _self.coverImageUrl : coverImageUrl // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CityAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$CommuneAdmin {

 String get id; String get cityId; String get name; String get slug; Coordinates? get coordinates; int get sortOrder; bool get isActive;
/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommuneAdminCopyWith<CommuneAdmin> get copyWith => _$CommuneAdminCopyWithImpl<CommuneAdmin>(this as CommuneAdmin, _$identity);

  /// Serializes this CommuneAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommuneAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,cityId,name,slug,coordinates,sortOrder,isActive);

@override
String toString() {
  return 'CommuneAdmin(id: $id, cityId: $cityId, name: $name, slug: $slug, coordinates: $coordinates, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $CommuneAdminCopyWith<$Res>  {
  factory $CommuneAdminCopyWith(CommuneAdmin value, $Res Function(CommuneAdmin) _then) = _$CommuneAdminCopyWithImpl;
@useResult
$Res call({
 String id, String cityId, String name, String slug, Coordinates? coordinates, int sortOrder, bool isActive
});


$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$CommuneAdminCopyWithImpl<$Res>
    implements $CommuneAdminCopyWith<$Res> {
  _$CommuneAdminCopyWithImpl(this._self, this._then);

  final CommuneAdmin _self;
  final $Res Function(CommuneAdmin) _then;

/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cityId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommuneAdmin].
extension CommuneAdminPatterns on CommuneAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommuneAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommuneAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommuneAdmin value)  $default,){
final _that = this;
switch (_that) {
case _CommuneAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommuneAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _CommuneAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String cityId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommuneAdmin() when $default != null:
return $default(_that.id,_that.cityId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String cityId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CommuneAdmin():
return $default(_that.id,_that.cityId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String cityId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CommuneAdmin() when $default != null:
return $default(_that.id,_that.cityId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommuneAdmin implements CommuneAdmin {
  const _CommuneAdmin({required this.id, required this.cityId, required this.name, required this.slug, this.coordinates, this.sortOrder = 0, this.isActive = true});
  factory _CommuneAdmin.fromJson(Map<String, dynamic> json) => _$CommuneAdminFromJson(json);

@override final  String id;
@override final  String cityId;
@override final  String name;
@override final  String slug;
@override final  Coordinates? coordinates;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommuneAdminCopyWith<_CommuneAdmin> get copyWith => __$CommuneAdminCopyWithImpl<_CommuneAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommuneAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommuneAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,cityId,name,slug,coordinates,sortOrder,isActive);

@override
String toString() {
  return 'CommuneAdmin(id: $id, cityId: $cityId, name: $name, slug: $slug, coordinates: $coordinates, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CommuneAdminCopyWith<$Res> implements $CommuneAdminCopyWith<$Res> {
  factory _$CommuneAdminCopyWith(_CommuneAdmin value, $Res Function(_CommuneAdmin) _then) = __$CommuneAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String cityId, String name, String slug, Coordinates? coordinates, int sortOrder, bool isActive
});


@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$CommuneAdminCopyWithImpl<$Res>
    implements _$CommuneAdminCopyWith<$Res> {
  __$CommuneAdminCopyWithImpl(this._self, this._then);

  final _CommuneAdmin _self;
  final $Res Function(_CommuneAdmin) _then;

/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cityId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_CommuneAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CommuneAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$NeighborhoodAdmin {

 String get id; String get communeId; String get name; String get slug; Coordinates? get coordinates; int get sortOrder; bool get isActive;
/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NeighborhoodAdminCopyWith<NeighborhoodAdmin> get copyWith => _$NeighborhoodAdminCopyWithImpl<NeighborhoodAdmin>(this as NeighborhoodAdmin, _$identity);

  /// Serializes this NeighborhoodAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NeighborhoodAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,communeId,name,slug,coordinates,sortOrder,isActive);

@override
String toString() {
  return 'NeighborhoodAdmin(id: $id, communeId: $communeId, name: $name, slug: $slug, coordinates: $coordinates, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $NeighborhoodAdminCopyWith<$Res>  {
  factory $NeighborhoodAdminCopyWith(NeighborhoodAdmin value, $Res Function(NeighborhoodAdmin) _then) = _$NeighborhoodAdminCopyWithImpl;
@useResult
$Res call({
 String id, String communeId, String name, String slug, Coordinates? coordinates, int sortOrder, bool isActive
});


$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$NeighborhoodAdminCopyWithImpl<$Res>
    implements $NeighborhoodAdminCopyWith<$Res> {
  _$NeighborhoodAdminCopyWithImpl(this._self, this._then);

  final NeighborhoodAdmin _self;
  final $Res Function(NeighborhoodAdmin) _then;

/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? communeId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,communeId: null == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// Adds pattern-matching-related methods to [NeighborhoodAdmin].
extension NeighborhoodAdminPatterns on NeighborhoodAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NeighborhoodAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NeighborhoodAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NeighborhoodAdmin value)  $default,){
final _that = this;
switch (_that) {
case _NeighborhoodAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NeighborhoodAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _NeighborhoodAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String communeId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NeighborhoodAdmin() when $default != null:
return $default(_that.id,_that.communeId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String communeId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _NeighborhoodAdmin():
return $default(_that.id,_that.communeId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String communeId,  String name,  String slug,  Coordinates? coordinates,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _NeighborhoodAdmin() when $default != null:
return $default(_that.id,_that.communeId,_that.name,_that.slug,_that.coordinates,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NeighborhoodAdmin implements NeighborhoodAdmin {
  const _NeighborhoodAdmin({required this.id, required this.communeId, required this.name, required this.slug, this.coordinates, this.sortOrder = 0, this.isActive = true});
  factory _NeighborhoodAdmin.fromJson(Map<String, dynamic> json) => _$NeighborhoodAdminFromJson(json);

@override final  String id;
@override final  String communeId;
@override final  String name;
@override final  String slug;
@override final  Coordinates? coordinates;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NeighborhoodAdminCopyWith<_NeighborhoodAdmin> get copyWith => __$NeighborhoodAdminCopyWithImpl<_NeighborhoodAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NeighborhoodAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NeighborhoodAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,communeId,name,slug,coordinates,sortOrder,isActive);

@override
String toString() {
  return 'NeighborhoodAdmin(id: $id, communeId: $communeId, name: $name, slug: $slug, coordinates: $coordinates, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$NeighborhoodAdminCopyWith<$Res> implements $NeighborhoodAdminCopyWith<$Res> {
  factory _$NeighborhoodAdminCopyWith(_NeighborhoodAdmin value, $Res Function(_NeighborhoodAdmin) _then) = __$NeighborhoodAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String communeId, String name, String slug, Coordinates? coordinates, int sortOrder, bool isActive
});


@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$NeighborhoodAdminCopyWithImpl<$Res>
    implements _$NeighborhoodAdminCopyWith<$Res> {
  __$NeighborhoodAdminCopyWithImpl(this._self, this._then);

  final _NeighborhoodAdmin _self;
  final $Res Function(_NeighborhoodAdmin) _then;

/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? communeId = null,Object? name = null,Object? slug = null,Object? coordinates = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_NeighborhoodAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,communeId: null == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of NeighborhoodAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CoordinatesCopyWith<$Res>? get coordinates {
    if (_self.coordinates == null) {
    return null;
  }

  return $CoordinatesCopyWith<$Res>(_self.coordinates!, (value) {
    return _then(_self.copyWith(coordinates: value));
  });
}
}


/// @nodoc
mixin _$CategoryAdmin {

 String get id; String get name; String get slug; String? get description; String get icon; String get color; bool get showOnHome; int get sortOrder; bool get isActive;
/// Create a copy of CategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryAdminCopyWith<CategoryAdmin> get copyWith => _$CategoryAdminCopyWithImpl<CategoryAdmin>(this as CategoryAdmin, _$identity);

  /// Serializes this CategoryAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.showOnHome, showOnHome) || other.showOnHome == showOnHome)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,description,icon,color,showOnHome,sortOrder,isActive);

@override
String toString() {
  return 'CategoryAdmin(id: $id, name: $name, slug: $slug, description: $description, icon: $icon, color: $color, showOnHome: $showOnHome, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $CategoryAdminCopyWith<$Res>  {
  factory $CategoryAdminCopyWith(CategoryAdmin value, $Res Function(CategoryAdmin) _then) = _$CategoryAdminCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String? description, String icon, String color, bool showOnHome, int sortOrder, bool isActive
});




}
/// @nodoc
class _$CategoryAdminCopyWithImpl<$Res>
    implements $CategoryAdminCopyWith<$Res> {
  _$CategoryAdminCopyWithImpl(this._self, this._then);

  final CategoryAdmin _self;
  final $Res Function(CategoryAdmin) _then;

/// Create a copy of CategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,Object? icon = null,Object? color = null,Object? showOnHome = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,showOnHome: null == showOnHome ? _self.showOnHome : showOnHome // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CategoryAdmin].
extension CategoryAdminPatterns on CategoryAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryAdmin value)  $default,){
final _that = this;
switch (_that) {
case _CategoryAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? description,  String icon,  String color,  bool showOnHome,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.icon,_that.color,_that.showOnHome,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? description,  String icon,  String color,  bool showOnHome,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CategoryAdmin():
return $default(_that.id,_that.name,_that.slug,_that.description,_that.icon,_that.color,_that.showOnHome,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String? description,  String icon,  String color,  bool showOnHome,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CategoryAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.icon,_that.color,_that.showOnHome,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CategoryAdmin implements CategoryAdmin {
  const _CategoryAdmin({required this.id, required this.name, required this.slug, this.description, required this.icon, required this.color, this.showOnHome = true, this.sortOrder = 0, this.isActive = true});
  factory _CategoryAdmin.fromJson(Map<String, dynamic> json) => _$CategoryAdminFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String? description;
@override final  String icon;
@override final  String color;
@override@JsonKey() final  bool showOnHome;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of CategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryAdminCopyWith<_CategoryAdmin> get copyWith => __$CategoryAdminCopyWithImpl<_CategoryAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.showOnHome, showOnHome) || other.showOnHome == showOnHome)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,description,icon,color,showOnHome,sortOrder,isActive);

@override
String toString() {
  return 'CategoryAdmin(id: $id, name: $name, slug: $slug, description: $description, icon: $icon, color: $color, showOnHome: $showOnHome, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CategoryAdminCopyWith<$Res> implements $CategoryAdminCopyWith<$Res> {
  factory _$CategoryAdminCopyWith(_CategoryAdmin value, $Res Function(_CategoryAdmin) _then) = __$CategoryAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String? description, String icon, String color, bool showOnHome, int sortOrder, bool isActive
});




}
/// @nodoc
class __$CategoryAdminCopyWithImpl<$Res>
    implements _$CategoryAdminCopyWith<$Res> {
  __$CategoryAdminCopyWithImpl(this._self, this._then);

  final _CategoryAdmin _self;
  final $Res Function(_CategoryAdmin) _then;

/// Create a copy of CategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = freezed,Object? icon = null,Object? color = null,Object? showOnHome = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_CategoryAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,showOnHome: null == showOnHome ? _self.showOnHome : showOnHome // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SpaceTypeAdmin {

 String get id; String get categoryId; String get name; String get slug; int get sortOrder; bool get isActive;
/// Create a copy of SpaceTypeAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceTypeAdminCopyWith<SpaceTypeAdmin> get copyWith => _$SpaceTypeAdminCopyWithImpl<SpaceTypeAdmin>(this as SpaceTypeAdmin, _$identity);

  /// Serializes this SpaceTypeAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceTypeAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,name,slug,sortOrder,isActive);

@override
String toString() {
  return 'SpaceTypeAdmin(id: $id, categoryId: $categoryId, name: $name, slug: $slug, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $SpaceTypeAdminCopyWith<$Res>  {
  factory $SpaceTypeAdminCopyWith(SpaceTypeAdmin value, $Res Function(SpaceTypeAdmin) _then) = _$SpaceTypeAdminCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, String name, String slug, int sortOrder, bool isActive
});




}
/// @nodoc
class _$SpaceTypeAdminCopyWithImpl<$Res>
    implements $SpaceTypeAdminCopyWith<$Res> {
  _$SpaceTypeAdminCopyWithImpl(this._self, this._then);

  final SpaceTypeAdmin _self;
  final $Res Function(SpaceTypeAdmin) _then;

/// Create a copy of SpaceTypeAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? slug = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceTypeAdmin].
extension SpaceTypeAdminPatterns on SpaceTypeAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceTypeAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceTypeAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceTypeAdmin value)  $default,){
final _that = this;
switch (_that) {
case _SpaceTypeAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceTypeAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceTypeAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  String name,  String slug,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceTypeAdmin() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  String name,  String slug,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _SpaceTypeAdmin():
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  String name,  String slug,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _SpaceTypeAdmin() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.slug,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceTypeAdmin implements SpaceTypeAdmin {
  const _SpaceTypeAdmin({required this.id, required this.categoryId, required this.name, required this.slug, this.sortOrder = 0, this.isActive = true});
  factory _SpaceTypeAdmin.fromJson(Map<String, dynamic> json) => _$SpaceTypeAdminFromJson(json);

@override final  String id;
@override final  String categoryId;
@override final  String name;
@override final  String slug;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of SpaceTypeAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceTypeAdminCopyWith<_SpaceTypeAdmin> get copyWith => __$SpaceTypeAdminCopyWithImpl<_SpaceTypeAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceTypeAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceTypeAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,name,slug,sortOrder,isActive);

@override
String toString() {
  return 'SpaceTypeAdmin(id: $id, categoryId: $categoryId, name: $name, slug: $slug, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$SpaceTypeAdminCopyWith<$Res> implements $SpaceTypeAdminCopyWith<$Res> {
  factory _$SpaceTypeAdminCopyWith(_SpaceTypeAdmin value, $Res Function(_SpaceTypeAdmin) _then) = __$SpaceTypeAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, String name, String slug, int sortOrder, bool isActive
});




}
/// @nodoc
class __$SpaceTypeAdminCopyWithImpl<$Res>
    implements _$SpaceTypeAdminCopyWith<$Res> {
  __$SpaceTypeAdminCopyWithImpl(this._self, this._then);

  final _SpaceTypeAdmin _self;
  final $Res Function(_SpaceTypeAdmin) _then;

/// Create a copy of SpaceTypeAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? slug = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_SpaceTypeAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ServiceAdmin {

 String get id; String get name; String get slug; String get icon; int get sortOrder; bool get isActive;
/// Create a copy of ServiceAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAdminCopyWith<ServiceAdmin> get copyWith => _$ServiceAdminCopyWithImpl<ServiceAdmin>(this as ServiceAdmin, _$identity);

  /// Serializes this ServiceAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,sortOrder,isActive);

@override
String toString() {
  return 'ServiceAdmin(id: $id, name: $name, slug: $slug, icon: $icon, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $ServiceAdminCopyWith<$Res>  {
  factory $ServiceAdminCopyWith(ServiceAdmin value, $Res Function(ServiceAdmin) _then) = _$ServiceAdminCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String icon, int sortOrder, bool isActive
});




}
/// @nodoc
class _$ServiceAdminCopyWithImpl<$Res>
    implements $ServiceAdminCopyWith<$Res> {
  _$ServiceAdminCopyWithImpl(this._self, this._then);

  final ServiceAdmin _self;
  final $Res Function(ServiceAdmin) _then;

/// Create a copy of ServiceAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceAdmin].
extension ServiceAdminPatterns on ServiceAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceAdmin value)  $default,){
final _that = this;
switch (_that) {
case _ServiceAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ServiceAdmin():
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String icon,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ServiceAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceAdmin implements ServiceAdmin {
  const _ServiceAdmin({required this.id, required this.name, required this.slug, required this.icon, this.sortOrder = 0, this.isActive = true});
  factory _ServiceAdmin.fromJson(Map<String, dynamic> json) => _$ServiceAdminFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String icon;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of ServiceAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAdminCopyWith<_ServiceAdmin> get copyWith => __$ServiceAdminCopyWithImpl<_ServiceAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,sortOrder,isActive);

@override
String toString() {
  return 'ServiceAdmin(id: $id, name: $name, slug: $slug, icon: $icon, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ServiceAdminCopyWith<$Res> implements $ServiceAdminCopyWith<$Res> {
  factory _$ServiceAdminCopyWith(_ServiceAdmin value, $Res Function(_ServiceAdmin) _then) = __$ServiceAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String icon, int sortOrder, bool isActive
});




}
/// @nodoc
class __$ServiceAdminCopyWithImpl<$Res>
    implements _$ServiceAdminCopyWith<$Res> {
  __$ServiceAdminCopyWithImpl(this._self, this._then);

  final _ServiceAdmin _self;
  final $Res Function(_ServiceAdmin) _then;

/// Create a copy of ServiceAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_ServiceAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$EventCategoryAdmin {

 String get id; String get name; String get slug; String get icon; String get color; int get sortOrder; bool get isActive;
/// Create a copy of EventCategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCategoryAdminCopyWith<EventCategoryAdmin> get copyWith => _$EventCategoryAdminCopyWithImpl<EventCategoryAdmin>(this as EventCategoryAdmin, _$identity);

  /// Serializes this EventCategoryAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventCategoryAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color,sortOrder,isActive);

@override
String toString() {
  return 'EventCategoryAdmin(id: $id, name: $name, slug: $slug, icon: $icon, color: $color, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $EventCategoryAdminCopyWith<$Res>  {
  factory $EventCategoryAdminCopyWith(EventCategoryAdmin value, $Res Function(EventCategoryAdmin) _then) = _$EventCategoryAdminCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String icon, String color, int sortOrder, bool isActive
});




}
/// @nodoc
class _$EventCategoryAdminCopyWithImpl<$Res>
    implements $EventCategoryAdminCopyWith<$Res> {
  _$EventCategoryAdminCopyWithImpl(this._self, this._then);

  final EventCategoryAdmin _self;
  final $Res Function(EventCategoryAdmin) _then;

/// Create a copy of EventCategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? color = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventCategoryAdmin].
extension EventCategoryAdminPatterns on EventCategoryAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventCategoryAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventCategoryAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventCategoryAdmin value)  $default,){
final _that = this;
switch (_that) {
case _EventCategoryAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventCategoryAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _EventCategoryAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  String color,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventCategoryAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  String color,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _EventCategoryAdmin():
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String icon,  String color,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _EventCategoryAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventCategoryAdmin implements EventCategoryAdmin {
  const _EventCategoryAdmin({required this.id, required this.name, required this.slug, required this.icon, required this.color, this.sortOrder = 0, this.isActive = true});
  factory _EventCategoryAdmin.fromJson(Map<String, dynamic> json) => _$EventCategoryAdminFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String icon;
@override final  String color;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of EventCategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCategoryAdminCopyWith<_EventCategoryAdmin> get copyWith => __$EventCategoryAdminCopyWithImpl<_EventCategoryAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventCategoryAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventCategoryAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color,sortOrder,isActive);

@override
String toString() {
  return 'EventCategoryAdmin(id: $id, name: $name, slug: $slug, icon: $icon, color: $color, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$EventCategoryAdminCopyWith<$Res> implements $EventCategoryAdminCopyWith<$Res> {
  factory _$EventCategoryAdminCopyWith(_EventCategoryAdmin value, $Res Function(_EventCategoryAdmin) _then) = __$EventCategoryAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String icon, String color, int sortOrder, bool isActive
});




}
/// @nodoc
class __$EventCategoryAdminCopyWithImpl<$Res>
    implements _$EventCategoryAdminCopyWith<$Res> {
  __$EventCategoryAdminCopyWithImpl(this._self, this._then);

  final _EventCategoryAdmin _self;
  final $Res Function(_EventCategoryAdmin) _then;

/// Create a copy of EventCategoryAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? color = null,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_EventCategoryAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$InterestAdmin {

 String get id; String get name; String get slug; String? get icon; String? get categoryId; String? get eventCategoryId; int get sortOrder; bool get isActive;
/// Create a copy of InterestAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterestAdminCopyWith<InterestAdmin> get copyWith => _$InterestAdminCopyWithImpl<InterestAdmin>(this as InterestAdmin, _$identity);

  /// Serializes this InterestAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterestAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.eventCategoryId, eventCategoryId) || other.eventCategoryId == eventCategoryId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,categoryId,eventCategoryId,sortOrder,isActive);

@override
String toString() {
  return 'InterestAdmin(id: $id, name: $name, slug: $slug, icon: $icon, categoryId: $categoryId, eventCategoryId: $eventCategoryId, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $InterestAdminCopyWith<$Res>  {
  factory $InterestAdminCopyWith(InterestAdmin value, $Res Function(InterestAdmin) _then) = _$InterestAdminCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String? icon, String? categoryId, String? eventCategoryId, int sortOrder, bool isActive
});




}
/// @nodoc
class _$InterestAdminCopyWithImpl<$Res>
    implements $InterestAdminCopyWith<$Res> {
  _$InterestAdminCopyWithImpl(this._self, this._then);

  final InterestAdmin _self;
  final $Res Function(InterestAdmin) _then;

/// Create a copy of InterestAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = freezed,Object? categoryId = freezed,Object? eventCategoryId = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventCategoryId: freezed == eventCategoryId ? _self.eventCategoryId : eventCategoryId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [InterestAdmin].
extension InterestAdminPatterns on InterestAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InterestAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InterestAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InterestAdmin value)  $default,){
final _that = this;
switch (_that) {
case _InterestAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InterestAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _InterestAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? icon,  String? categoryId,  String? eventCategoryId,  int sortOrder,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterestAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.categoryId,_that.eventCategoryId,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String? icon,  String? categoryId,  String? eventCategoryId,  int sortOrder,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _InterestAdmin():
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.categoryId,_that.eventCategoryId,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String? icon,  String? categoryId,  String? eventCategoryId,  int sortOrder,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _InterestAdmin() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.categoryId,_that.eventCategoryId,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InterestAdmin implements InterestAdmin {
  const _InterestAdmin({required this.id, required this.name, required this.slug, this.icon, this.categoryId, this.eventCategoryId, this.sortOrder = 0, this.isActive = true});
  factory _InterestAdmin.fromJson(Map<String, dynamic> json) => _$InterestAdminFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String? icon;
@override final  String? categoryId;
@override final  String? eventCategoryId;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;

/// Create a copy of InterestAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterestAdminCopyWith<_InterestAdmin> get copyWith => __$InterestAdminCopyWithImpl<_InterestAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InterestAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterestAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.eventCategoryId, eventCategoryId) || other.eventCategoryId == eventCategoryId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,categoryId,eventCategoryId,sortOrder,isActive);

@override
String toString() {
  return 'InterestAdmin(id: $id, name: $name, slug: $slug, icon: $icon, categoryId: $categoryId, eventCategoryId: $eventCategoryId, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$InterestAdminCopyWith<$Res> implements $InterestAdminCopyWith<$Res> {
  factory _$InterestAdminCopyWith(_InterestAdmin value, $Res Function(_InterestAdmin) _then) = __$InterestAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String? icon, String? categoryId, String? eventCategoryId, int sortOrder, bool isActive
});




}
/// @nodoc
class __$InterestAdminCopyWithImpl<$Res>
    implements _$InterestAdminCopyWith<$Res> {
  __$InterestAdminCopyWithImpl(this._self, this._then);

  final _InterestAdmin _self;
  final $Res Function(_InterestAdmin) _then;

/// Create a copy of InterestAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = freezed,Object? categoryId = freezed,Object? eventCategoryId = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_InterestAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,eventCategoryId: freezed == eventCategoryId ? _self.eventCategoryId : eventCategoryId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
