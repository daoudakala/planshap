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
mixin _$AnnouncementSpace {

 String get id; String get slug; String get name; String get cityName; String? get communeName;
/// Create a copy of AnnouncementSpace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementSpaceCopyWith<AnnouncementSpace> get copyWith => _$AnnouncementSpaceCopyWithImpl<AnnouncementSpace>(this as AnnouncementSpace, _$identity);

  /// Serializes this AnnouncementSpace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,cityName,communeName);

@override
String toString() {
  return 'AnnouncementSpace(id: $id, slug: $slug, name: $name, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class $AnnouncementSpaceCopyWith<$Res>  {
  factory $AnnouncementSpaceCopyWith(AnnouncementSpace value, $Res Function(AnnouncementSpace) _then) = _$AnnouncementSpaceCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String cityName, String? communeName
});




}
/// @nodoc
class _$AnnouncementSpaceCopyWithImpl<$Res>
    implements $AnnouncementSpaceCopyWith<$Res> {
  _$AnnouncementSpaceCopyWithImpl(this._self, this._then);

  final AnnouncementSpace _self;
  final $Res Function(AnnouncementSpace) _then;

/// Create a copy of AnnouncementSpace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AnnouncementSpace].
extension AnnouncementSpacePatterns on AnnouncementSpace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementSpace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementSpace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementSpace value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementSpace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementSpace value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementSpace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String cityName,  String? communeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementSpace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String cityName,  String? communeName)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementSpace():
return $default(_that.id,_that.slug,_that.name,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String cityName,  String? communeName)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementSpace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.cityName,_that.communeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementSpace implements AnnouncementSpace {
  const _AnnouncementSpace({required this.id, required this.slug, required this.name, required this.cityName, this.communeName});
  factory _AnnouncementSpace.fromJson(Map<String, dynamic> json) => _$AnnouncementSpaceFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String cityName;
@override final  String? communeName;

/// Create a copy of AnnouncementSpace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementSpaceCopyWith<_AnnouncementSpace> get copyWith => __$AnnouncementSpaceCopyWithImpl<_AnnouncementSpace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementSpaceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,cityName,communeName);

@override
String toString() {
  return 'AnnouncementSpace(id: $id, slug: $slug, name: $name, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementSpaceCopyWith<$Res> implements $AnnouncementSpaceCopyWith<$Res> {
  factory _$AnnouncementSpaceCopyWith(_AnnouncementSpace value, $Res Function(_AnnouncementSpace) _then) = __$AnnouncementSpaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String cityName, String? communeName
});




}
/// @nodoc
class __$AnnouncementSpaceCopyWithImpl<$Res>
    implements _$AnnouncementSpaceCopyWith<$Res> {
  __$AnnouncementSpaceCopyWithImpl(this._self, this._then);

  final _AnnouncementSpace _self;
  final $Res Function(_AnnouncementSpace) _then;

/// Create a copy of AnnouncementSpace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_AnnouncementSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AnnouncementSummary {

 String get id; String get slug; String get title;@JsonKey(unknownEnumValue: AnnouncementType.unknown) AnnouncementType get type; String? get imageUrl; DateTime get startsAt; DateTime? get endsAt; bool get isFree; int? get priceFrom; List<EventCategory> get categories; AnnouncementSpace get space; int? get distanceM; bool get isFeatured;/// Terminée (consultable via un lien partagé).
 bool get isPast; bool get isFavorite;
/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementSummaryCopyWith<AnnouncementSummary> get copyWith => _$AnnouncementSummaryCopyWithImpl<AnnouncementSummary>(this as AnnouncementSummary, _$identity);

  /// Serializes this AnnouncementSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.space, space) || other.space == space)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,type,imageUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(categories),space,distanceM,isFeatured,isPast,isFavorite);

@override
String toString() {
  return 'AnnouncementSummary(id: $id, slug: $slug, title: $title, type: $type, imageUrl: $imageUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, space: $space, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $AnnouncementSummaryCopyWith<$Res>  {
  factory $AnnouncementSummaryCopyWith(AnnouncementSummary value, $Res Function(AnnouncementSummary) _then) = _$AnnouncementSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title,@JsonKey(unknownEnumValue: AnnouncementType.unknown) AnnouncementType type, String? imageUrl, DateTime startsAt, DateTime? endsAt, bool isFree, int? priceFrom, List<EventCategory> categories, AnnouncementSpace space, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});


$AnnouncementSpaceCopyWith<$Res> get space;

}
/// @nodoc
class _$AnnouncementSummaryCopyWithImpl<$Res>
    implements $AnnouncementSummaryCopyWith<$Res> {
  _$AnnouncementSummaryCopyWithImpl(this._self, this._then);

  final AnnouncementSummary _self;
  final $Res Function(AnnouncementSummary) _then;

/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? type = null,Object? imageUrl = freezed,Object? startsAt = null,Object? endsAt = freezed,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? space = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AnnouncementType,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as AnnouncementSpace,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementSpaceCopyWith<$Res> get space {
  
  return $AnnouncementSpaceCopyWith<$Res>(_self.space, (value) {
    return _then(_self.copyWith(space: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnnouncementSummary].
extension AnnouncementSummaryPatterns on AnnouncementSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementSummary value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementSummary value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title, @JsonKey(unknownEnumValue: AnnouncementType.unknown)  AnnouncementType type,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  AnnouncementSpace space,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementSummary() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.type,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.space,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title, @JsonKey(unknownEnumValue: AnnouncementType.unknown)  AnnouncementType type,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  AnnouncementSpace space,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementSummary():
return $default(_that.id,_that.slug,_that.title,_that.type,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.space,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title, @JsonKey(unknownEnumValue: AnnouncementType.unknown)  AnnouncementType type,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  AnnouncementSpace space,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementSummary() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.type,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.space,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementSummary extends AnnouncementSummary {
  const _AnnouncementSummary({required this.id, required this.slug, required this.title, @JsonKey(unknownEnumValue: AnnouncementType.unknown) required this.type, this.imageUrl, required this.startsAt, this.endsAt, this.isFree = false, this.priceFrom, final  List<EventCategory> categories = const <EventCategory>[], required this.space, this.distanceM, this.isFeatured = false, this.isPast = false, this.isFavorite = false}): _categories = categories,super._();
  factory _AnnouncementSummary.fromJson(Map<String, dynamic> json) => _$AnnouncementSummaryFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override@JsonKey(unknownEnumValue: AnnouncementType.unknown) final  AnnouncementType type;
@override final  String? imageUrl;
@override final  DateTime startsAt;
@override final  DateTime? endsAt;
@override@JsonKey() final  bool isFree;
@override final  int? priceFrom;
 final  List<EventCategory> _categories;
@override@JsonKey() List<EventCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  AnnouncementSpace space;
@override final  int? distanceM;
@override@JsonKey() final  bool isFeatured;
/// Terminée (consultable via un lien partagé).
@override@JsonKey() final  bool isPast;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementSummaryCopyWith<_AnnouncementSummary> get copyWith => __$AnnouncementSummaryCopyWithImpl<_AnnouncementSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.space, space) || other.space == space)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,type,imageUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(_categories),space,distanceM,isFeatured,isPast,isFavorite);

@override
String toString() {
  return 'AnnouncementSummary(id: $id, slug: $slug, title: $title, type: $type, imageUrl: $imageUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, space: $space, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementSummaryCopyWith<$Res> implements $AnnouncementSummaryCopyWith<$Res> {
  factory _$AnnouncementSummaryCopyWith(_AnnouncementSummary value, $Res Function(_AnnouncementSummary) _then) = __$AnnouncementSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title,@JsonKey(unknownEnumValue: AnnouncementType.unknown) AnnouncementType type, String? imageUrl, DateTime startsAt, DateTime? endsAt, bool isFree, int? priceFrom, List<EventCategory> categories, AnnouncementSpace space, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});


@override $AnnouncementSpaceCopyWith<$Res> get space;

}
/// @nodoc
class __$AnnouncementSummaryCopyWithImpl<$Res>
    implements _$AnnouncementSummaryCopyWith<$Res> {
  __$AnnouncementSummaryCopyWithImpl(this._self, this._then);

  final _AnnouncementSummary _self;
  final $Res Function(_AnnouncementSummary) _then;

/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? type = null,Object? imageUrl = freezed,Object? startsAt = null,Object? endsAt = freezed,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? space = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_AnnouncementSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AnnouncementType,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as AnnouncementSpace,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AnnouncementSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementSpaceCopyWith<$Res> get space {
  
  return $AnnouncementSpaceCopyWith<$Res>(_self.space, (value) {
    return _then(_self.copyWith(space: value));
  });
}
}


/// @nodoc
mixin _$AnnouncementDetail {

@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementSummary get summary; String? get description; String? get address; Coordinates? get coordinates; String? get phone; String? get whatsapp; String get shareUrl; String? get videoUrl; int? get videoDurationSeconds;
/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementDetailCopyWith<AnnouncementDetail> get copyWith => _$AnnouncementDetailCopyWithImpl<AnnouncementDetail>(this as AnnouncementDetail, _$identity);

  /// Serializes this AnnouncementDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.address, address) || other.address == address)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,address,coordinates,phone,whatsapp,shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'AnnouncementDetail(summary: $summary, description: $description, address: $address, coordinates: $coordinates, phone: $phone, whatsapp: $whatsapp, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class $AnnouncementDetailCopyWith<$Res>  {
  factory $AnnouncementDetailCopyWith(AnnouncementDetail value, $Res Function(AnnouncementDetail) _then) = _$AnnouncementDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementSummary summary, String? description, String? address, Coordinates? coordinates, String? phone, String? whatsapp, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


$AnnouncementSummaryCopyWith<$Res> get summary;$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$AnnouncementDetailCopyWithImpl<$Res>
    implements $AnnouncementDetailCopyWith<$Res> {
  _$AnnouncementDetailCopyWithImpl(this._self, this._then);

  final AnnouncementDetail _self;
  final $Res Function(AnnouncementDetail) _then;

/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? coordinates = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as AnnouncementSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementSummaryCopyWith<$Res> get summary {
  
  return $AnnouncementSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of AnnouncementDetail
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


/// Adds pattern-matching-related methods to [AnnouncementDetail].
extension AnnouncementDetailPatterns on AnnouncementDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementDetail value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementDetail value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementSummary summary,  String? description,  String? address,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.coordinates,_that.phone,_that.whatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementSummary summary,  String? description,  String? address,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementDetail():
return $default(_that.summary,_that.description,_that.address,_that.coordinates,_that.phone,_that.whatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementSummary summary,  String? description,  String? address,  Coordinates? coordinates,  String? phone,  String? whatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.coordinates,_that.phone,_that.whatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementDetail extends AnnouncementDetail {
  const _AnnouncementDetail({@JsonKey(readValue: readSelf, includeToJson: false) required this.summary, this.description, this.address, this.coordinates, this.phone, this.whatsapp, required this.shareUrl, this.videoUrl, this.videoDurationSeconds}): super._();
  factory _AnnouncementDetail.fromJson(Map<String, dynamic> json) => _$AnnouncementDetailFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  AnnouncementSummary summary;
@override final  String? description;
@override final  String? address;
@override final  Coordinates? coordinates;
@override final  String? phone;
@override final  String? whatsapp;
@override final  String shareUrl;
@override final  String? videoUrl;
@override final  int? videoDurationSeconds;

/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementDetailCopyWith<_AnnouncementDetail> get copyWith => __$AnnouncementDetailCopyWithImpl<_AnnouncementDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementDetailToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.address, address) || other.address == address)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,address,coordinates,phone,whatsapp,shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'AnnouncementDetail(summary: $summary, description: $description, address: $address, coordinates: $coordinates, phone: $phone, whatsapp: $whatsapp, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementDetailCopyWith<$Res> implements $AnnouncementDetailCopyWith<$Res> {
  factory _$AnnouncementDetailCopyWith(_AnnouncementDetail value, $Res Function(_AnnouncementDetail) _then) = __$AnnouncementDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementSummary summary, String? description, String? address, Coordinates? coordinates, String? phone, String? whatsapp, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


@override $AnnouncementSummaryCopyWith<$Res> get summary;@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$AnnouncementDetailCopyWithImpl<$Res>
    implements _$AnnouncementDetailCopyWith<$Res> {
  __$AnnouncementDetailCopyWithImpl(this._self, this._then);

  final _AnnouncementDetail _self;
  final $Res Function(_AnnouncementDetail) _then;

/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? coordinates = freezed,Object? phone = freezed,Object? whatsapp = freezed,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_AnnouncementDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as AnnouncementSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of AnnouncementDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementSummaryCopyWith<$Res> get summary {
  
  return $AnnouncementSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of AnnouncementDetail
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
mixin _$AnnouncementBusiness {

@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementDetail get detail;@JsonKey(unknownEnumValue: AnnouncementStatus.unknown) AnnouncementStatus get status;/// Motif d'un retrait par la modération.
 String? get removedReason; int get viewCount; DateTime? get publishedAt; DateTime? get featuredUntil; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnouncementBusinessCopyWith<AnnouncementBusiness> get copyWith => _$AnnouncementBusinessCopyWithImpl<AnnouncementBusiness>(this as AnnouncementBusiness, _$identity);

  /// Serializes this AnnouncementBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnouncementBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.status, status) || other.status == status)&&(identical(other.removedReason, removedReason) || other.removedReason == removedReason)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,status,removedReason,viewCount,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'AnnouncementBusiness(detail: $detail, status: $status, removedReason: $removedReason, viewCount: $viewCount, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $AnnouncementBusinessCopyWith<$Res>  {
  factory $AnnouncementBusinessCopyWith(AnnouncementBusiness value, $Res Function(AnnouncementBusiness) _then) = _$AnnouncementBusinessCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementDetail detail,@JsonKey(unknownEnumValue: AnnouncementStatus.unknown) AnnouncementStatus status, String? removedReason, int viewCount, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


$AnnouncementDetailCopyWith<$Res> get detail;

}
/// @nodoc
class _$AnnouncementBusinessCopyWithImpl<$Res>
    implements $AnnouncementBusinessCopyWith<$Res> {
  _$AnnouncementBusinessCopyWithImpl(this._self, this._then);

  final AnnouncementBusiness _self;
  final $Res Function(AnnouncementBusiness) _then;

/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? detail = null,Object? status = null,Object? removedReason = freezed,Object? viewCount = null,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as AnnouncementDetail,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnnouncementStatus,removedReason: freezed == removedReason ? _self.removedReason : removedReason // ignore: cast_nullable_to_non_nullable
as String?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementDetailCopyWith<$Res> get detail {
  
  return $AnnouncementDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnnouncementBusiness].
extension AnnouncementBusinessPatterns on AnnouncementBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnouncementBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnouncementBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnouncementBusiness value)  $default,){
final _that = this;
switch (_that) {
case _AnnouncementBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnouncementBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _AnnouncementBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementDetail detail, @JsonKey(unknownEnumValue: AnnouncementStatus.unknown)  AnnouncementStatus status,  String? removedReason,  int viewCount,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnouncementBusiness() when $default != null:
return $default(_that.detail,_that.status,_that.removedReason,_that.viewCount,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementDetail detail, @JsonKey(unknownEnumValue: AnnouncementStatus.unknown)  AnnouncementStatus status,  String? removedReason,  int viewCount,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _AnnouncementBusiness():
return $default(_that.detail,_that.status,_that.removedReason,_that.viewCount,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  AnnouncementDetail detail, @JsonKey(unknownEnumValue: AnnouncementStatus.unknown)  AnnouncementStatus status,  String? removedReason,  int viewCount,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _AnnouncementBusiness() when $default != null:
return $default(_that.detail,_that.status,_that.removedReason,_that.viewCount,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnnouncementBusiness extends AnnouncementBusiness {
  const _AnnouncementBusiness({@JsonKey(readValue: readSelf, includeToJson: false) required this.detail, @JsonKey(unknownEnumValue: AnnouncementStatus.unknown) required this.status, this.removedReason, this.viewCount = 0, this.publishedAt, this.featuredUntil, required this.createdAt, required this.updatedAt}): super._();
  factory _AnnouncementBusiness.fromJson(Map<String, dynamic> json) => _$AnnouncementBusinessFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  AnnouncementDetail detail;
@override@JsonKey(unknownEnumValue: AnnouncementStatus.unknown) final  AnnouncementStatus status;
/// Motif d'un retrait par la modération.
@override final  String? removedReason;
@override@JsonKey() final  int viewCount;
@override final  DateTime? publishedAt;
@override final  DateTime? featuredUntil;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnouncementBusinessCopyWith<_AnnouncementBusiness> get copyWith => __$AnnouncementBusinessCopyWithImpl<_AnnouncementBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnnouncementBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnouncementBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.status, status) || other.status == status)&&(identical(other.removedReason, removedReason) || other.removedReason == removedReason)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,status,removedReason,viewCount,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'AnnouncementBusiness(detail: $detail, status: $status, removedReason: $removedReason, viewCount: $viewCount, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AnnouncementBusinessCopyWith<$Res> implements $AnnouncementBusinessCopyWith<$Res> {
  factory _$AnnouncementBusinessCopyWith(_AnnouncementBusiness value, $Res Function(_AnnouncementBusiness) _then) = __$AnnouncementBusinessCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) AnnouncementDetail detail,@JsonKey(unknownEnumValue: AnnouncementStatus.unknown) AnnouncementStatus status, String? removedReason, int viewCount, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


@override $AnnouncementDetailCopyWith<$Res> get detail;

}
/// @nodoc
class __$AnnouncementBusinessCopyWithImpl<$Res>
    implements _$AnnouncementBusinessCopyWith<$Res> {
  __$AnnouncementBusinessCopyWithImpl(this._self, this._then);

  final _AnnouncementBusiness _self;
  final $Res Function(_AnnouncementBusiness) _then;

/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? detail = null,Object? status = null,Object? removedReason = freezed,Object? viewCount = null,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_AnnouncementBusiness(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as AnnouncementDetail,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnnouncementStatus,removedReason: freezed == removedReason ? _self.removedReason : removedReason // ignore: cast_nullable_to_non_nullable
as String?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of AnnouncementBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnnouncementDetailCopyWith<$Res> get detail {
  
  return $AnnouncementDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

// dart format on
