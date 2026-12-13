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
mixin _$SpaceCategory {

 String get id; String get name; String get slug; String get icon; String get color;
/// Create a copy of SpaceCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceCategoryCopyWith<SpaceCategory> get copyWith => _$SpaceCategoryCopyWithImpl<SpaceCategory>(this as SpaceCategory, _$identity);

  /// Serializes this SpaceCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color);

@override
String toString() {
  return 'SpaceCategory(id: $id, name: $name, slug: $slug, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class $SpaceCategoryCopyWith<$Res>  {
  factory $SpaceCategoryCopyWith(SpaceCategory value, $Res Function(SpaceCategory) _then) = _$SpaceCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String icon, String color
});




}
/// @nodoc
class _$SpaceCategoryCopyWithImpl<$Res>
    implements $SpaceCategoryCopyWith<$Res> {
  _$SpaceCategoryCopyWithImpl(this._self, this._then);

  final SpaceCategory _self;
  final $Res Function(SpaceCategory) _then;

/// Create a copy of SpaceCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? color = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceCategory].
extension SpaceCategoryPatterns on SpaceCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceCategory value)  $default,){
final _that = this;
switch (_that) {
case _SpaceCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceCategory value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  String color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceCategory() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String icon,  String color)  $default,) {final _that = this;
switch (_that) {
case _SpaceCategory():
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String icon,  String color)?  $default,) {final _that = this;
switch (_that) {
case _SpaceCategory() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceCategory implements SpaceCategory {
  const _SpaceCategory({required this.id, required this.name, required this.slug, this.icon = '', this.color = ''});
  factory _SpaceCategory.fromJson(Map<String, dynamic> json) => _$SpaceCategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override@JsonKey() final  String icon;
@override@JsonKey() final  String color;

/// Create a copy of SpaceCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceCategoryCopyWith<_SpaceCategory> get copyWith => __$SpaceCategoryCopyWithImpl<_SpaceCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color);

@override
String toString() {
  return 'SpaceCategory(id: $id, name: $name, slug: $slug, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class _$SpaceCategoryCopyWith<$Res> implements $SpaceCategoryCopyWith<$Res> {
  factory _$SpaceCategoryCopyWith(_SpaceCategory value, $Res Function(_SpaceCategory) _then) = __$SpaceCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String icon, String color
});




}
/// @nodoc
class __$SpaceCategoryCopyWithImpl<$Res>
    implements _$SpaceCategoryCopyWith<$Res> {
  __$SpaceCategoryCopyWithImpl(this._self, this._then);

  final _SpaceCategory _self;
  final $Res Function(_SpaceCategory) _then;

/// Create a copy of SpaceCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? color = null,}) {
  return _then(_SpaceCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SpaceSummary {

 String get id; String get slug; String get name; SpaceCategory get category; String? get typeName; String? get coverUrl; String get cityName; String? get communeName;/// Toujours arrondi à 1 décimale par le backend.
 double get ratingAvg; int get ratingCount;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) PriceLevel? get priceLevel; int? get priceIndicative;/// null = horaires non renseignés.
 bool? get isOpenNow;/// Renseigné si la position de l'utilisateur est fournie.
 int? get distanceM; bool get isFeatured; bool get isFavorite;
/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceSummaryCopyWith<SpaceSummary> get copyWith => _$SpaceSummaryCopyWithImpl<SpaceSummary>(this as SpaceSummary, _$identity);

  /// Serializes this SpaceSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.priceLevel, priceLevel) || other.priceLevel == priceLevel)&&(identical(other.priceIndicative, priceIndicative) || other.priceIndicative == priceIndicative)&&(identical(other.isOpenNow, isOpenNow) || other.isOpenNow == isOpenNow)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,typeName,coverUrl,cityName,communeName,ratingAvg,ratingCount,priceLevel,priceIndicative,isOpenNow,distanceM,isFeatured,isFavorite);

@override
String toString() {
  return 'SpaceSummary(id: $id, slug: $slug, name: $name, category: $category, typeName: $typeName, coverUrl: $coverUrl, cityName: $cityName, communeName: $communeName, ratingAvg: $ratingAvg, ratingCount: $ratingCount, priceLevel: $priceLevel, priceIndicative: $priceIndicative, isOpenNow: $isOpenNow, distanceM: $distanceM, isFeatured: $isFeatured, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $SpaceSummaryCopyWith<$Res>  {
  factory $SpaceSummaryCopyWith(SpaceSummary value, $Res Function(SpaceSummary) _then) = _$SpaceSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, SpaceCategory category, String? typeName, String? coverUrl, String cityName, String? communeName, double ratingAvg, int ratingCount,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) PriceLevel? priceLevel, int? priceIndicative, bool? isOpenNow, int? distanceM, bool isFeatured, bool isFavorite
});


$SpaceCategoryCopyWith<$Res> get category;

}
/// @nodoc
class _$SpaceSummaryCopyWithImpl<$Res>
    implements $SpaceSummaryCopyWith<$Res> {
  _$SpaceSummaryCopyWithImpl(this._self, this._then);

  final SpaceSummary _self;
  final $Res Function(SpaceSummary) _then;

/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = null,Object? typeName = freezed,Object? coverUrl = freezed,Object? cityName = null,Object? communeName = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? priceLevel = freezed,Object? priceIndicative = freezed,Object? isOpenNow = freezed,Object? distanceM = freezed,Object? isFeatured = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpaceCategory,typeName: freezed == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,priceLevel: freezed == priceLevel ? _self.priceLevel : priceLevel // ignore: cast_nullable_to_non_nullable
as PriceLevel?,priceIndicative: freezed == priceIndicative ? _self.priceIndicative : priceIndicative // ignore: cast_nullable_to_non_nullable
as int?,isOpenNow: freezed == isOpenNow ? _self.isOpenNow : isOpenNow // ignore: cast_nullable_to_non_nullable
as bool?,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceCategoryCopyWith<$Res> get category {
  
  return $SpaceCategoryCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [SpaceSummary].
extension SpaceSummaryPatterns on SpaceSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceSummary value)  $default,){
final _that = this;
switch (_that) {
case _SpaceSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceSummary value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  SpaceCategory category,  String? typeName,  String? coverUrl,  String cityName,  String? communeName,  double ratingAvg,  int ratingCount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  PriceLevel? priceLevel,  int? priceIndicative,  bool? isOpenNow,  int? distanceM,  bool isFeatured,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceSummary() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.typeName,_that.coverUrl,_that.cityName,_that.communeName,_that.ratingAvg,_that.ratingCount,_that.priceLevel,_that.priceIndicative,_that.isOpenNow,_that.distanceM,_that.isFeatured,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  SpaceCategory category,  String? typeName,  String? coverUrl,  String cityName,  String? communeName,  double ratingAvg,  int ratingCount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  PriceLevel? priceLevel,  int? priceIndicative,  bool? isOpenNow,  int? distanceM,  bool isFeatured,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _SpaceSummary():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.typeName,_that.coverUrl,_that.cityName,_that.communeName,_that.ratingAvg,_that.ratingCount,_that.priceLevel,_that.priceIndicative,_that.isOpenNow,_that.distanceM,_that.isFeatured,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  SpaceCategory category,  String? typeName,  String? coverUrl,  String cityName,  String? communeName,  double ratingAvg,  int ratingCount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  PriceLevel? priceLevel,  int? priceIndicative,  bool? isOpenNow,  int? distanceM,  bool isFeatured,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _SpaceSummary() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.typeName,_that.coverUrl,_that.cityName,_that.communeName,_that.ratingAvg,_that.ratingCount,_that.priceLevel,_that.priceIndicative,_that.isOpenNow,_that.distanceM,_that.isFeatured,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceSummary implements SpaceSummary {
  const _SpaceSummary({required this.id, required this.slug, required this.name, required this.category, this.typeName, this.coverUrl, required this.cityName, this.communeName, this.ratingAvg = 0, this.ratingCount = 0, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.priceLevel, this.priceIndicative, this.isOpenNow, this.distanceM, this.isFeatured = false, this.isFavorite = false});
  factory _SpaceSummary.fromJson(Map<String, dynamic> json) => _$SpaceSummaryFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  SpaceCategory category;
@override final  String? typeName;
@override final  String? coverUrl;
@override final  String cityName;
@override final  String? communeName;
/// Toujours arrondi à 1 décimale par le backend.
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  PriceLevel? priceLevel;
@override final  int? priceIndicative;
/// null = horaires non renseignés.
@override final  bool? isOpenNow;
/// Renseigné si la position de l'utilisateur est fournie.
@override final  int? distanceM;
@override@JsonKey() final  bool isFeatured;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceSummaryCopyWith<_SpaceSummary> get copyWith => __$SpaceSummaryCopyWithImpl<_SpaceSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.priceLevel, priceLevel) || other.priceLevel == priceLevel)&&(identical(other.priceIndicative, priceIndicative) || other.priceIndicative == priceIndicative)&&(identical(other.isOpenNow, isOpenNow) || other.isOpenNow == isOpenNow)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,typeName,coverUrl,cityName,communeName,ratingAvg,ratingCount,priceLevel,priceIndicative,isOpenNow,distanceM,isFeatured,isFavorite);

@override
String toString() {
  return 'SpaceSummary(id: $id, slug: $slug, name: $name, category: $category, typeName: $typeName, coverUrl: $coverUrl, cityName: $cityName, communeName: $communeName, ratingAvg: $ratingAvg, ratingCount: $ratingCount, priceLevel: $priceLevel, priceIndicative: $priceIndicative, isOpenNow: $isOpenNow, distanceM: $distanceM, isFeatured: $isFeatured, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$SpaceSummaryCopyWith<$Res> implements $SpaceSummaryCopyWith<$Res> {
  factory _$SpaceSummaryCopyWith(_SpaceSummary value, $Res Function(_SpaceSummary) _then) = __$SpaceSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, SpaceCategory category, String? typeName, String? coverUrl, String cityName, String? communeName, double ratingAvg, int ratingCount,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) PriceLevel? priceLevel, int? priceIndicative, bool? isOpenNow, int? distanceM, bool isFeatured, bool isFavorite
});


@override $SpaceCategoryCopyWith<$Res> get category;

}
/// @nodoc
class __$SpaceSummaryCopyWithImpl<$Res>
    implements _$SpaceSummaryCopyWith<$Res> {
  __$SpaceSummaryCopyWithImpl(this._self, this._then);

  final _SpaceSummary _self;
  final $Res Function(_SpaceSummary) _then;

/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = null,Object? typeName = freezed,Object? coverUrl = freezed,Object? cityName = null,Object? communeName = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? priceLevel = freezed,Object? priceIndicative = freezed,Object? isOpenNow = freezed,Object? distanceM = freezed,Object? isFeatured = null,Object? isFavorite = null,}) {
  return _then(_SpaceSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpaceCategory,typeName: freezed == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,priceLevel: freezed == priceLevel ? _self.priceLevel : priceLevel // ignore: cast_nullable_to_non_nullable
as PriceLevel?,priceIndicative: freezed == priceIndicative ? _self.priceIndicative : priceIndicative // ignore: cast_nullable_to_non_nullable
as int?,isOpenNow: freezed == isOpenNow ? _self.isOpenNow : isOpenNow // ignore: cast_nullable_to_non_nullable
as bool?,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SpaceSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceCategoryCopyWith<$Res> get category {
  
  return $SpaceCategoryCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// @nodoc
mixin _$SpaceMedia {

 String get id; String get url; String? get caption; int get sortOrder;
/// Create a copy of SpaceMedia
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceMediaCopyWith<SpaceMedia> get copyWith => _$SpaceMediaCopyWithImpl<SpaceMedia>(this as SpaceMedia, _$identity);

  /// Serializes this SpaceMedia to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceMedia&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,url,caption,sortOrder);

@override
String toString() {
  return 'SpaceMedia(id: $id, url: $url, caption: $caption, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $SpaceMediaCopyWith<$Res>  {
  factory $SpaceMediaCopyWith(SpaceMedia value, $Res Function(SpaceMedia) _then) = _$SpaceMediaCopyWithImpl;
@useResult
$Res call({
 String id, String url, String? caption, int sortOrder
});




}
/// @nodoc
class _$SpaceMediaCopyWithImpl<$Res>
    implements $SpaceMediaCopyWith<$Res> {
  _$SpaceMediaCopyWithImpl(this._self, this._then);

  final SpaceMedia _self;
  final $Res Function(SpaceMedia) _then;

/// Create a copy of SpaceMedia
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? caption = freezed,Object? sortOrder = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceMedia].
extension SpaceMediaPatterns on SpaceMedia {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceMedia value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceMedia() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceMedia value)  $default,){
final _that = this;
switch (_that) {
case _SpaceMedia():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceMedia value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceMedia() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url,  String? caption,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceMedia() when $default != null:
return $default(_that.id,_that.url,_that.caption,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url,  String? caption,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _SpaceMedia():
return $default(_that.id,_that.url,_that.caption,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url,  String? caption,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _SpaceMedia() when $default != null:
return $default(_that.id,_that.url,_that.caption,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceMedia implements SpaceMedia {
  const _SpaceMedia({required this.id, required this.url, this.caption, this.sortOrder = 0});
  factory _SpaceMedia.fromJson(Map<String, dynamic> json) => _$SpaceMediaFromJson(json);

@override final  String id;
@override final  String url;
@override final  String? caption;
@override@JsonKey() final  int sortOrder;

/// Create a copy of SpaceMedia
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceMediaCopyWith<_SpaceMedia> get copyWith => __$SpaceMediaCopyWithImpl<_SpaceMedia>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceMediaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceMedia&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,url,caption,sortOrder);

@override
String toString() {
  return 'SpaceMedia(id: $id, url: $url, caption: $caption, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$SpaceMediaCopyWith<$Res> implements $SpaceMediaCopyWith<$Res> {
  factory _$SpaceMediaCopyWith(_SpaceMedia value, $Res Function(_SpaceMedia) _then) = __$SpaceMediaCopyWithImpl;
@override @useResult
$Res call({
 String id, String url, String? caption, int sortOrder
});




}
/// @nodoc
class __$SpaceMediaCopyWithImpl<$Res>
    implements _$SpaceMediaCopyWith<$Res> {
  __$SpaceMediaCopyWithImpl(this._self, this._then);

  final _SpaceMedia _self;
  final $Res Function(_SpaceMedia) _then;

/// Create a copy of SpaceMedia
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? caption = freezed,Object? sortOrder = null,}) {
  return _then(_SpaceMedia(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$OpeningSlot {

/// 0 = lundi … 6 = dimanche
 int get dayOfWeek; String get opensAt; String get closesAt;
/// Create a copy of OpeningSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningSlotCopyWith<OpeningSlot> get copyWith => _$OpeningSlotCopyWithImpl<OpeningSlot>(this as OpeningSlot, _$identity);

  /// Serializes this OpeningSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningSlot&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.opensAt, opensAt) || other.opensAt == opensAt)&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dayOfWeek,opensAt,closesAt);

@override
String toString() {
  return 'OpeningSlot(dayOfWeek: $dayOfWeek, opensAt: $opensAt, closesAt: $closesAt)';
}


}

/// @nodoc
abstract mixin class $OpeningSlotCopyWith<$Res>  {
  factory $OpeningSlotCopyWith(OpeningSlot value, $Res Function(OpeningSlot) _then) = _$OpeningSlotCopyWithImpl;
@useResult
$Res call({
 int dayOfWeek, String opensAt, String closesAt
});




}
/// @nodoc
class _$OpeningSlotCopyWithImpl<$Res>
    implements $OpeningSlotCopyWith<$Res> {
  _$OpeningSlotCopyWithImpl(this._self, this._then);

  final OpeningSlot _self;
  final $Res Function(OpeningSlot) _then;

/// Create a copy of OpeningSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? opensAt = null,Object? closesAt = null,}) {
  return _then(_self.copyWith(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as String,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningSlot].
extension OpeningSlotPatterns on OpeningSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningSlot value)  $default,){
final _that = this;
switch (_that) {
case _OpeningSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningSlot value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayOfWeek,  String opensAt,  String closesAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningSlot() when $default != null:
return $default(_that.dayOfWeek,_that.opensAt,_that.closesAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayOfWeek,  String opensAt,  String closesAt)  $default,) {final _that = this;
switch (_that) {
case _OpeningSlot():
return $default(_that.dayOfWeek,_that.opensAt,_that.closesAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayOfWeek,  String opensAt,  String closesAt)?  $default,) {final _that = this;
switch (_that) {
case _OpeningSlot() when $default != null:
return $default(_that.dayOfWeek,_that.opensAt,_that.closesAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpeningSlot extends OpeningSlot {
  const _OpeningSlot({required this.dayOfWeek, required this.opensAt, required this.closesAt}): super._();
  factory _OpeningSlot.fromJson(Map<String, dynamic> json) => _$OpeningSlotFromJson(json);

/// 0 = lundi … 6 = dimanche
@override final  int dayOfWeek;
@override final  String opensAt;
@override final  String closesAt;

/// Create a copy of OpeningSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningSlotCopyWith<_OpeningSlot> get copyWith => __$OpeningSlotCopyWithImpl<_OpeningSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpeningSlotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningSlot&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.opensAt, opensAt) || other.opensAt == opensAt)&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dayOfWeek,opensAt,closesAt);

@override
String toString() {
  return 'OpeningSlot(dayOfWeek: $dayOfWeek, opensAt: $opensAt, closesAt: $closesAt)';
}


}

/// @nodoc
abstract mixin class _$OpeningSlotCopyWith<$Res> implements $OpeningSlotCopyWith<$Res> {
  factory _$OpeningSlotCopyWith(_OpeningSlot value, $Res Function(_OpeningSlot) _then) = __$OpeningSlotCopyWithImpl;
@override @useResult
$Res call({
 int dayOfWeek, String opensAt, String closesAt
});




}
/// @nodoc
class __$OpeningSlotCopyWithImpl<$Res>
    implements _$OpeningSlotCopyWith<$Res> {
  __$OpeningSlotCopyWithImpl(this._self, this._then);

  final _OpeningSlot _self;
  final $Res Function(_OpeningSlot) _then;

/// Create a copy of OpeningSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? opensAt = null,Object? closesAt = null,}) {
  return _then(_OpeningSlot(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as String,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SpaceDetail {

@JsonKey(readValue: readSelf, includeToJson: false) SpaceSummary get summary; String? get description; String? get logoUrl; List<SpaceMedia> get gallery; String? get address; String? get neighborhoodName; Coordinates? get coordinates; String? get phone; String? get whatsapp; String? get website; List<OpeningSlot> get openingHours; String? get openingSummary; List<CatalogService> get services; String get shareUrl; String? get videoUrl; int? get videoDurationSeconds;
/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceDetailCopyWith<SpaceDetail> get copyWith => _$SpaceDetailCopyWithImpl<SpaceDetail>(this as SpaceDetail, _$identity);

  /// Serializes this SpaceDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&const DeepCollectionEquality().equals(other.gallery, gallery)&&(identical(other.address, address) || other.address == address)&&(identical(other.neighborhoodName, neighborhoodName) || other.neighborhoodName == neighborhoodName)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.website, website) || other.website == website)&&const DeepCollectionEquality().equals(other.openingHours, openingHours)&&(identical(other.openingSummary, openingSummary) || other.openingSummary == openingSummary)&&const DeepCollectionEquality().equals(other.services, services)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,logoUrl,const DeepCollectionEquality().hash(gallery),address,neighborhoodName,coordinates,phone,whatsapp,website,const DeepCollectionEquality().hash(openingHours),openingSummary,const DeepCollectionEquality().hash(services),shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'SpaceDetail(summary: $summary, description: $description, logoUrl: $logoUrl, gallery: $gallery, address: $address, neighborhoodName: $neighborhoodName, coordinates: $coordinates, phone: $phone, whatsapp: $whatsapp, website: $website, openingHours: $openingHours, openingSummary: $openingSummary, services: $services, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class $SpaceDetailCopyWith<$Res>  {
  factory $SpaceDetailCopyWith(SpaceDetail value, $Res Function(SpaceDetail) _then) = _$SpaceDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) SpaceSummary summary, String? description, String? logoUrl, List<SpaceMedia> gallery, String? address, String? neighborhoodName, Coordinates? coordinates, String? phone, String? whatsapp, String? website, List<OpeningSlot> openingHours, String? openingSummary, List<CatalogService> services, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


$SpaceSummaryCopyWith<$Res> get summary;$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$SpaceDetailCopyWithImpl<$Res>
    implements $SpaceDetailCopyWith<$Res> {
  _$SpaceDetailCopyWithImpl(this._self, this._then);

  final SpaceDetail _self;
  final $Res Function(SpaceDetail) _then;

/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? description = freezed,Object? logoUrl = freezed,Object? gallery = null,Object? address = freezed,Object? neighborhoodName = freezed,Object? coordinates = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? openingHours = null,Object? openingSummary = freezed,Object? services = null,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SpaceSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<SpaceMedia>,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodName: freezed == neighborhoodName ? _self.neighborhoodName : neighborhoodName // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningSlot>,openingSummary: freezed == openingSummary ? _self.openingSummary : openingSummary // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<CatalogService>,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceSummaryCopyWith<$Res> get summary {
  
  return $SpaceSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of SpaceDetail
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


/// Adds pattern-matching-related methods to [SpaceDetail].
extension SpaceDetailPatterns on SpaceDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceDetail value)  $default,){
final _that = this;
switch (_that) {
case _SpaceDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceDetail value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceSummary summary,  String? description,  String? logoUrl,  List<SpaceMedia> gallery,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String? website,  List<OpeningSlot> openingHours,  String? openingSummary,  List<CatalogService> services,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceDetail() when $default != null:
return $default(_that.summary,_that.description,_that.logoUrl,_that.gallery,_that.address,_that.neighborhoodName,_that.coordinates,_that.phone,_that.whatsapp,_that.website,_that.openingHours,_that.openingSummary,_that.services,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceSummary summary,  String? description,  String? logoUrl,  List<SpaceMedia> gallery,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String? website,  List<OpeningSlot> openingHours,  String? openingSummary,  List<CatalogService> services,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)  $default,) {final _that = this;
switch (_that) {
case _SpaceDetail():
return $default(_that.summary,_that.description,_that.logoUrl,_that.gallery,_that.address,_that.neighborhoodName,_that.coordinates,_that.phone,_that.whatsapp,_that.website,_that.openingHours,_that.openingSummary,_that.services,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceSummary summary,  String? description,  String? logoUrl,  List<SpaceMedia> gallery,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String? website,  List<OpeningSlot> openingHours,  String? openingSummary,  List<CatalogService> services,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _SpaceDetail() when $default != null:
return $default(_that.summary,_that.description,_that.logoUrl,_that.gallery,_that.address,_that.neighborhoodName,_that.coordinates,_that.phone,_that.whatsapp,_that.website,_that.openingHours,_that.openingSummary,_that.services,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceDetail extends SpaceDetail {
  const _SpaceDetail({@JsonKey(readValue: readSelf, includeToJson: false) required this.summary, this.description, this.logoUrl, final  List<SpaceMedia> gallery = const <SpaceMedia>[], this.address, this.neighborhoodName, this.coordinates, this.phone, this.whatsapp, this.website, final  List<OpeningSlot> openingHours = const <OpeningSlot>[], this.openingSummary, final  List<CatalogService> services = const <CatalogService>[], required this.shareUrl, this.videoUrl, this.videoDurationSeconds}): _gallery = gallery,_openingHours = openingHours,_services = services,super._();
  factory _SpaceDetail.fromJson(Map<String, dynamic> json) => _$SpaceDetailFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  SpaceSummary summary;
@override final  String? description;
@override final  String? logoUrl;
 final  List<SpaceMedia> _gallery;
@override@JsonKey() List<SpaceMedia> get gallery {
  if (_gallery is EqualUnmodifiableListView) return _gallery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gallery);
}

@override final  String? address;
@override final  String? neighborhoodName;
@override final  Coordinates? coordinates;
@override final  String? phone;
@override final  String? whatsapp;
@override final  String? website;
 final  List<OpeningSlot> _openingHours;
@override@JsonKey() List<OpeningSlot> get openingHours {
  if (_openingHours is EqualUnmodifiableListView) return _openingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openingHours);
}

@override final  String? openingSummary;
 final  List<CatalogService> _services;
@override@JsonKey() List<CatalogService> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

@override final  String shareUrl;
@override final  String? videoUrl;
@override final  int? videoDurationSeconds;

/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceDetailCopyWith<_SpaceDetail> get copyWith => __$SpaceDetailCopyWithImpl<_SpaceDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceDetailToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&const DeepCollectionEquality().equals(other._gallery, _gallery)&&(identical(other.address, address) || other.address == address)&&(identical(other.neighborhoodName, neighborhoodName) || other.neighborhoodName == neighborhoodName)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.website, website) || other.website == website)&&const DeepCollectionEquality().equals(other._openingHours, _openingHours)&&(identical(other.openingSummary, openingSummary) || other.openingSummary == openingSummary)&&const DeepCollectionEquality().equals(other._services, _services)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,logoUrl,const DeepCollectionEquality().hash(_gallery),address,neighborhoodName,coordinates,phone,whatsapp,website,const DeepCollectionEquality().hash(_openingHours),openingSummary,const DeepCollectionEquality().hash(_services),shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'SpaceDetail(summary: $summary, description: $description, logoUrl: $logoUrl, gallery: $gallery, address: $address, neighborhoodName: $neighborhoodName, coordinates: $coordinates, phone: $phone, whatsapp: $whatsapp, website: $website, openingHours: $openingHours, openingSummary: $openingSummary, services: $services, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class _$SpaceDetailCopyWith<$Res> implements $SpaceDetailCopyWith<$Res> {
  factory _$SpaceDetailCopyWith(_SpaceDetail value, $Res Function(_SpaceDetail) _then) = __$SpaceDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) SpaceSummary summary, String? description, String? logoUrl, List<SpaceMedia> gallery, String? address, String? neighborhoodName, Coordinates? coordinates, String? phone, String? whatsapp, String? website, List<OpeningSlot> openingHours, String? openingSummary, List<CatalogService> services, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


@override $SpaceSummaryCopyWith<$Res> get summary;@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$SpaceDetailCopyWithImpl<$Res>
    implements _$SpaceDetailCopyWith<$Res> {
  __$SpaceDetailCopyWithImpl(this._self, this._then);

  final _SpaceDetail _self;
  final $Res Function(_SpaceDetail) _then;

/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? description = freezed,Object? logoUrl = freezed,Object? gallery = null,Object? address = freezed,Object? neighborhoodName = freezed,Object? coordinates = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? website = freezed,Object? openingHours = null,Object? openingSummary = freezed,Object? services = null,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_SpaceDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SpaceSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,gallery: null == gallery ? _self._gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<SpaceMedia>,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodName: freezed == neighborhoodName ? _self.neighborhoodName : neighborhoodName // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,openingHours: null == openingHours ? _self._openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as List<OpeningSlot>,openingSummary: freezed == openingSummary ? _self.openingSummary : openingSummary // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<CatalogService>,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SpaceDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceSummaryCopyWith<$Res> get summary {
  
  return $SpaceSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of SpaceDetail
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
mixin _$SpaceBusiness {

@JsonKey(readValue: readSelf, includeToJson: false) SpaceDetail get detail;/// Identifiants des listes du formulaire (les noms sont dans `detail.summary`).
 String? get spaceTypeId; String get cityId; String? get communeId; String? get neighborhoodId;@JsonKey(unknownEnumValue: SpaceStatus.unknown) SpaceStatus get status; String? get rejectionReason; int get viewCount;@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole? get myRole; DateTime? get submittedAt; DateTime? get publishedAt; DateTime? get featuredUntil; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceBusinessCopyWith<SpaceBusiness> get copyWith => _$SpaceBusinessCopyWithImpl<SpaceBusiness>(this as SpaceBusiness, _$identity);

  /// Serializes this SpaceBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.spaceTypeId, spaceTypeId) || other.spaceTypeId == spaceTypeId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.status, status) || other.status == status)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,spaceTypeId,cityId,communeId,neighborhoodId,status,rejectionReason,viewCount,myRole,submittedAt,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'SpaceBusiness(detail: $detail, spaceTypeId: $spaceTypeId, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, status: $status, rejectionReason: $rejectionReason, viewCount: $viewCount, myRole: $myRole, submittedAt: $submittedAt, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $SpaceBusinessCopyWith<$Res>  {
  factory $SpaceBusinessCopyWith(SpaceBusiness value, $Res Function(SpaceBusiness) _then) = _$SpaceBusinessCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) SpaceDetail detail, String? spaceTypeId, String cityId, String? communeId, String? neighborhoodId,@JsonKey(unknownEnumValue: SpaceStatus.unknown) SpaceStatus status, String? rejectionReason, int viewCount,@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole? myRole, DateTime? submittedAt, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


$SpaceDetailCopyWith<$Res> get detail;

}
/// @nodoc
class _$SpaceBusinessCopyWithImpl<$Res>
    implements $SpaceBusinessCopyWith<$Res> {
  _$SpaceBusinessCopyWithImpl(this._self, this._then);

  final SpaceBusiness _self;
  final $Res Function(SpaceBusiness) _then;

/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? detail = null,Object? spaceTypeId = freezed,Object? cityId = null,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? status = null,Object? rejectionReason = freezed,Object? viewCount = null,Object? myRole = freezed,Object? submittedAt = freezed,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as SpaceDetail,spaceTypeId: freezed == spaceTypeId ? _self.spaceTypeId : spaceTypeId // ignore: cast_nullable_to_non_nullable
as String?,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SpaceStatus,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as SpaceManagerRole?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceDetailCopyWith<$Res> get detail {
  
  return $SpaceDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}


/// Adds pattern-matching-related methods to [SpaceBusiness].
extension SpaceBusinessPatterns on SpaceBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceBusiness value)  $default,){
final _that = this;
switch (_that) {
case _SpaceBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceDetail detail,  String? spaceTypeId,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: SpaceStatus.unknown)  SpaceStatus status,  String? rejectionReason,  int viewCount, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole? myRole,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceBusiness() when $default != null:
return $default(_that.detail,_that.spaceTypeId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.rejectionReason,_that.viewCount,_that.myRole,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceDetail detail,  String? spaceTypeId,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: SpaceStatus.unknown)  SpaceStatus status,  String? rejectionReason,  int viewCount, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole? myRole,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _SpaceBusiness():
return $default(_that.detail,_that.spaceTypeId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.rejectionReason,_that.viewCount,_that.myRole,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  SpaceDetail detail,  String? spaceTypeId,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: SpaceStatus.unknown)  SpaceStatus status,  String? rejectionReason,  int viewCount, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole? myRole,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _SpaceBusiness() when $default != null:
return $default(_that.detail,_that.spaceTypeId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.rejectionReason,_that.viewCount,_that.myRole,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceBusiness extends SpaceBusiness {
  const _SpaceBusiness({@JsonKey(readValue: readSelf, includeToJson: false) required this.detail, this.spaceTypeId, required this.cityId, this.communeId, this.neighborhoodId, @JsonKey(unknownEnumValue: SpaceStatus.unknown) required this.status, this.rejectionReason, this.viewCount = 0, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown) this.myRole, this.submittedAt, this.publishedAt, this.featuredUntil, required this.createdAt, required this.updatedAt}): super._();
  factory _SpaceBusiness.fromJson(Map<String, dynamic> json) => _$SpaceBusinessFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  SpaceDetail detail;
/// Identifiants des listes du formulaire (les noms sont dans `detail.summary`).
@override final  String? spaceTypeId;
@override final  String cityId;
@override final  String? communeId;
@override final  String? neighborhoodId;
@override@JsonKey(unknownEnumValue: SpaceStatus.unknown) final  SpaceStatus status;
@override final  String? rejectionReason;
@override@JsonKey() final  int viewCount;
@override@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) final  SpaceManagerRole? myRole;
@override final  DateTime? submittedAt;
@override final  DateTime? publishedAt;
@override final  DateTime? featuredUntil;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceBusinessCopyWith<_SpaceBusiness> get copyWith => __$SpaceBusinessCopyWithImpl<_SpaceBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.spaceTypeId, spaceTypeId) || other.spaceTypeId == spaceTypeId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.status, status) || other.status == status)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,spaceTypeId,cityId,communeId,neighborhoodId,status,rejectionReason,viewCount,myRole,submittedAt,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'SpaceBusiness(detail: $detail, spaceTypeId: $spaceTypeId, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, status: $status, rejectionReason: $rejectionReason, viewCount: $viewCount, myRole: $myRole, submittedAt: $submittedAt, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$SpaceBusinessCopyWith<$Res> implements $SpaceBusinessCopyWith<$Res> {
  factory _$SpaceBusinessCopyWith(_SpaceBusiness value, $Res Function(_SpaceBusiness) _then) = __$SpaceBusinessCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) SpaceDetail detail, String? spaceTypeId, String cityId, String? communeId, String? neighborhoodId,@JsonKey(unknownEnumValue: SpaceStatus.unknown) SpaceStatus status, String? rejectionReason, int viewCount,@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole? myRole, DateTime? submittedAt, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


@override $SpaceDetailCopyWith<$Res> get detail;

}
/// @nodoc
class __$SpaceBusinessCopyWithImpl<$Res>
    implements _$SpaceBusinessCopyWith<$Res> {
  __$SpaceBusinessCopyWithImpl(this._self, this._then);

  final _SpaceBusiness _self;
  final $Res Function(_SpaceBusiness) _then;

/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? detail = null,Object? spaceTypeId = freezed,Object? cityId = null,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? status = null,Object? rejectionReason = freezed,Object? viewCount = null,Object? myRole = freezed,Object? submittedAt = freezed,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_SpaceBusiness(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as SpaceDetail,spaceTypeId: freezed == spaceTypeId ? _self.spaceTypeId : spaceTypeId // ignore: cast_nullable_to_non_nullable
as String?,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SpaceStatus,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as SpaceManagerRole?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of SpaceBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpaceDetailCopyWith<$Res> get detail {
  
  return $SpaceDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

// dart format on
