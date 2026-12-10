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
mixin _$FeedCategory {

 String get id; String get name; String get slug; String get icon; String get color;
/// Create a copy of FeedCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedCategoryCopyWith<FeedCategory> get copyWith => _$FeedCategoryCopyWithImpl<FeedCategory>(this as FeedCategory, _$identity);

  /// Serializes this FeedCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color);

@override
String toString() {
  return 'FeedCategory(id: $id, name: $name, slug: $slug, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class $FeedCategoryCopyWith<$Res>  {
  factory $FeedCategoryCopyWith(FeedCategory value, $Res Function(FeedCategory) _then) = _$FeedCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String icon, String color
});




}
/// @nodoc
class _$FeedCategoryCopyWithImpl<$Res>
    implements $FeedCategoryCopyWith<$Res> {
  _$FeedCategoryCopyWithImpl(this._self, this._then);

  final FeedCategory _self;
  final $Res Function(FeedCategory) _then;

/// Create a copy of FeedCategory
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


/// Adds pattern-matching-related methods to [FeedCategory].
extension FeedCategoryPatterns on FeedCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedCategory value)  $default,){
final _that = this;
switch (_that) {
case _FeedCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedCategory value)?  $default,){
final _that = this;
switch (_that) {
case _FeedCategory() when $default != null:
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
case _FeedCategory() when $default != null:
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
case _FeedCategory():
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
case _FeedCategory() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.icon,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedCategory implements FeedCategory {
  const _FeedCategory({required this.id, required this.name, required this.slug, this.icon = '', this.color = ''});
  factory _FeedCategory.fromJson(Map<String, dynamic> json) => _$FeedCategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override@JsonKey() final  String icon;
@override@JsonKey() final  String color;

/// Create a copy of FeedCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedCategoryCopyWith<_FeedCategory> get copyWith => __$FeedCategoryCopyWithImpl<_FeedCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,icon,color);

@override
String toString() {
  return 'FeedCategory(id: $id, name: $name, slug: $slug, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class _$FeedCategoryCopyWith<$Res> implements $FeedCategoryCopyWith<$Res> {
  factory _$FeedCategoryCopyWith(_FeedCategory value, $Res Function(_FeedCategory) _then) = __$FeedCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String icon, String color
});




}
/// @nodoc
class __$FeedCategoryCopyWithImpl<$Res>
    implements _$FeedCategoryCopyWith<$Res> {
  __$FeedCategoryCopyWithImpl(this._self, this._then);

  final _FeedCategory _self;
  final $Res Function(_FeedCategory) _then;

/// Create a copy of FeedCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? icon = null,Object? color = null,}) {
  return _then(_FeedCategory(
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
mixin _$FeedCard {

@JsonKey(unknownEnumValue: FeedCardKind.unknown) FeedCardKind get kind; String get id; String get slug; String get title; String? get imageUrl; DateTime get startsAt; DateTime? get endsAt; bool get isFree;/// « À partir de 3 000 FCFA ».
 int? get priceFrom; List<FeedCategory> get categories;/// « Espace Ficgayo ».
 String get placeName;/// Fiche du lieu PLAN SHAP, si le lieu est référencé.
 String? get placeSlug; String? get communeName; String get cityName;/// Événements : « Organisé par … ».
 String? get organizerName;/// Bouton « Acheter un billet ».
 bool get hasTicketing; int? get distanceM; bool get isFeatured; bool get isPast; bool get isFavorite;
/// Create a copy of FeedCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedCardCopyWith<FeedCard> get copyWith => _$FeedCardCopyWithImpl<FeedCard>(this as FeedCard, _$identity);

  /// Serializes this FeedCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedCard&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug)&&(identical(other.communeName, communeName) || other.communeName == communeName)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.hasTicketing, hasTicketing) || other.hasTicketing == hasTicketing)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,kind,id,slug,title,imageUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(categories),placeName,placeSlug,communeName,cityName,organizerName,hasTicketing,distanceM,isFeatured,isPast,isFavorite]);

@override
String toString() {
  return 'FeedCard(kind: $kind, id: $id, slug: $slug, title: $title, imageUrl: $imageUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, placeName: $placeName, placeSlug: $placeSlug, communeName: $communeName, cityName: $cityName, organizerName: $organizerName, hasTicketing: $hasTicketing, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $FeedCardCopyWith<$Res>  {
  factory $FeedCardCopyWith(FeedCard value, $Res Function(FeedCard) _then) = _$FeedCardCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: FeedCardKind.unknown) FeedCardKind kind, String id, String slug, String title, String? imageUrl, DateTime startsAt, DateTime? endsAt, bool isFree, int? priceFrom, List<FeedCategory> categories, String placeName, String? placeSlug, String? communeName, String cityName, String? organizerName, bool hasTicketing, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});




}
/// @nodoc
class _$FeedCardCopyWithImpl<$Res>
    implements $FeedCardCopyWith<$Res> {
  _$FeedCardCopyWithImpl(this._self, this._then);

  final FeedCard _self;
  final $Res Function(FeedCard) _then;

/// Create a copy of FeedCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,Object? slug = null,Object? title = null,Object? imageUrl = freezed,Object? startsAt = null,Object? endsAt = freezed,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? placeName = null,Object? placeSlug = freezed,Object? communeName = freezed,Object? cityName = null,Object? organizerName = freezed,Object? hasTicketing = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedCardKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<FeedCategory>,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,organizerName: freezed == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String?,hasTicketing: null == hasTicketing ? _self.hasTicketing : hasTicketing // ignore: cast_nullable_to_non_nullable
as bool,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedCard].
extension FeedCardPatterns on FeedCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedCard value)  $default,){
final _that = this;
switch (_that) {
case _FeedCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedCard value)?  $default,){
final _that = this;
switch (_that) {
case _FeedCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: FeedCardKind.unknown)  FeedCardKind kind,  String id,  String slug,  String title,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<FeedCategory> categories,  String placeName,  String? placeSlug,  String? communeName,  String cityName,  String? organizerName,  bool hasTicketing,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedCard() when $default != null:
return $default(_that.kind,_that.id,_that.slug,_that.title,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.placeName,_that.placeSlug,_that.communeName,_that.cityName,_that.organizerName,_that.hasTicketing,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: FeedCardKind.unknown)  FeedCardKind kind,  String id,  String slug,  String title,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<FeedCategory> categories,  String placeName,  String? placeSlug,  String? communeName,  String cityName,  String? organizerName,  bool hasTicketing,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _FeedCard():
return $default(_that.kind,_that.id,_that.slug,_that.title,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.placeName,_that.placeSlug,_that.communeName,_that.cityName,_that.organizerName,_that.hasTicketing,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: FeedCardKind.unknown)  FeedCardKind kind,  String id,  String slug,  String title,  String? imageUrl,  DateTime startsAt,  DateTime? endsAt,  bool isFree,  int? priceFrom,  List<FeedCategory> categories,  String placeName,  String? placeSlug,  String? communeName,  String cityName,  String? organizerName,  bool hasTicketing,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _FeedCard() when $default != null:
return $default(_that.kind,_that.id,_that.slug,_that.title,_that.imageUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.placeName,_that.placeSlug,_that.communeName,_that.cityName,_that.organizerName,_that.hasTicketing,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedCard extends FeedCard {
  const _FeedCard({@JsonKey(unknownEnumValue: FeedCardKind.unknown) required this.kind, required this.id, required this.slug, required this.title, this.imageUrl, required this.startsAt, this.endsAt, this.isFree = false, this.priceFrom, final  List<FeedCategory> categories = const <FeedCategory>[], required this.placeName, this.placeSlug, this.communeName, required this.cityName, this.organizerName, this.hasTicketing = false, this.distanceM, this.isFeatured = false, this.isPast = false, this.isFavorite = false}): _categories = categories,super._();
  factory _FeedCard.fromJson(Map<String, dynamic> json) => _$FeedCardFromJson(json);

@override@JsonKey(unknownEnumValue: FeedCardKind.unknown) final  FeedCardKind kind;
@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String? imageUrl;
@override final  DateTime startsAt;
@override final  DateTime? endsAt;
@override@JsonKey() final  bool isFree;
/// « À partir de 3 000 FCFA ».
@override final  int? priceFrom;
 final  List<FeedCategory> _categories;
@override@JsonKey() List<FeedCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// « Espace Ficgayo ».
@override final  String placeName;
/// Fiche du lieu PLAN SHAP, si le lieu est référencé.
@override final  String? placeSlug;
@override final  String? communeName;
@override final  String cityName;
/// Événements : « Organisé par … ».
@override final  String? organizerName;
/// Bouton « Acheter un billet ».
@override@JsonKey() final  bool hasTicketing;
@override final  int? distanceM;
@override@JsonKey() final  bool isFeatured;
@override@JsonKey() final  bool isPast;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of FeedCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedCardCopyWith<_FeedCard> get copyWith => __$FeedCardCopyWithImpl<_FeedCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedCard&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug)&&(identical(other.communeName, communeName) || other.communeName == communeName)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.hasTicketing, hasTicketing) || other.hasTicketing == hasTicketing)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,kind,id,slug,title,imageUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(_categories),placeName,placeSlug,communeName,cityName,organizerName,hasTicketing,distanceM,isFeatured,isPast,isFavorite]);

@override
String toString() {
  return 'FeedCard(kind: $kind, id: $id, slug: $slug, title: $title, imageUrl: $imageUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, placeName: $placeName, placeSlug: $placeSlug, communeName: $communeName, cityName: $cityName, organizerName: $organizerName, hasTicketing: $hasTicketing, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$FeedCardCopyWith<$Res> implements $FeedCardCopyWith<$Res> {
  factory _$FeedCardCopyWith(_FeedCard value, $Res Function(_FeedCard) _then) = __$FeedCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: FeedCardKind.unknown) FeedCardKind kind, String id, String slug, String title, String? imageUrl, DateTime startsAt, DateTime? endsAt, bool isFree, int? priceFrom, List<FeedCategory> categories, String placeName, String? placeSlug, String? communeName, String cityName, String? organizerName, bool hasTicketing, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});




}
/// @nodoc
class __$FeedCardCopyWithImpl<$Res>
    implements _$FeedCardCopyWith<$Res> {
  __$FeedCardCopyWithImpl(this._self, this._then);

  final _FeedCard _self;
  final $Res Function(_FeedCard) _then;

/// Create a copy of FeedCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,Object? slug = null,Object? title = null,Object? imageUrl = freezed,Object? startsAt = null,Object? endsAt = freezed,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? placeName = null,Object? placeSlug = freezed,Object? communeName = freezed,Object? cityName = null,Object? organizerName = freezed,Object? hasTicketing = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_FeedCard(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedCardKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<FeedCategory>,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,organizerName: freezed == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String?,hasTicketing: null == hasTicketing ? _self.hasTicketing : hasTicketing // ignore: cast_nullable_to_non_nullable
as bool,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$HomeData {

/// Pastilles Restaurants, Hôtels, Plages…
 List<CatalogCategory> get categories;/// Chips Concerts, Soirées, Brunch…
 List<EventCategory> get eventCategories;/// « Près de vous » (vide sans zone).
 List<SpaceSummary> get nearbySpaces;/// « À la une » (événements et annonces).
 List<FeedCard> get featured;/// « Découvrez la Côte d'Ivoire ».
 List<City> get destinations;
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataCopyWith<HomeData> get copyWith => _$HomeDataCopyWithImpl<HomeData>(this as HomeData, _$identity);

  /// Serializes this HomeData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeData&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.eventCategories, eventCategories)&&const DeepCollectionEquality().equals(other.nearbySpaces, nearbySpaces)&&const DeepCollectionEquality().equals(other.featured, featured)&&const DeepCollectionEquality().equals(other.destinations, destinations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(eventCategories),const DeepCollectionEquality().hash(nearbySpaces),const DeepCollectionEquality().hash(featured),const DeepCollectionEquality().hash(destinations));

@override
String toString() {
  return 'HomeData(categories: $categories, eventCategories: $eventCategories, nearbySpaces: $nearbySpaces, featured: $featured, destinations: $destinations)';
}


}

/// @nodoc
abstract mixin class $HomeDataCopyWith<$Res>  {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) _then) = _$HomeDataCopyWithImpl;
@useResult
$Res call({
 List<CatalogCategory> categories, List<EventCategory> eventCategories, List<SpaceSummary> nearbySpaces, List<FeedCard> featured, List<City> destinations
});




}
/// @nodoc
class _$HomeDataCopyWithImpl<$Res>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._self, this._then);

  final HomeData _self;
  final $Res Function(HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categories = null,Object? eventCategories = null,Object? nearbySpaces = null,Object? featured = null,Object? destinations = null,}) {
  return _then(_self.copyWith(
categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,eventCategories: null == eventCategories ? _self.eventCategories : eventCategories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,nearbySpaces: null == nearbySpaces ? _self.nearbySpaces : nearbySpaces // ignore: cast_nullable_to_non_nullable
as List<SpaceSummary>,featured: null == featured ? _self.featured : featured // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,destinations: null == destinations ? _self.destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<City>,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeData].
extension HomeDataPatterns on HomeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeData value)  $default,){
final _that = this;
switch (_that) {
case _HomeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeData value)?  $default,){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogCategory> categories,  List<EventCategory> eventCategories,  List<SpaceSummary> nearbySpaces,  List<FeedCard> featured,  List<City> destinations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.categories,_that.eventCategories,_that.nearbySpaces,_that.featured,_that.destinations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogCategory> categories,  List<EventCategory> eventCategories,  List<SpaceSummary> nearbySpaces,  List<FeedCard> featured,  List<City> destinations)  $default,) {final _that = this;
switch (_that) {
case _HomeData():
return $default(_that.categories,_that.eventCategories,_that.nearbySpaces,_that.featured,_that.destinations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogCategory> categories,  List<EventCategory> eventCategories,  List<SpaceSummary> nearbySpaces,  List<FeedCard> featured,  List<City> destinations)?  $default,) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.categories,_that.eventCategories,_that.nearbySpaces,_that.featured,_that.destinations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeData implements HomeData {
  const _HomeData({final  List<CatalogCategory> categories = const <CatalogCategory>[], final  List<EventCategory> eventCategories = const <EventCategory>[], final  List<SpaceSummary> nearbySpaces = const <SpaceSummary>[], final  List<FeedCard> featured = const <FeedCard>[], final  List<City> destinations = const <City>[]}): _categories = categories,_eventCategories = eventCategories,_nearbySpaces = nearbySpaces,_featured = featured,_destinations = destinations;
  factory _HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);

/// Pastilles Restaurants, Hôtels, Plages…
 final  List<CatalogCategory> _categories;
/// Pastilles Restaurants, Hôtels, Plages…
@override@JsonKey() List<CatalogCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Chips Concerts, Soirées, Brunch…
 final  List<EventCategory> _eventCategories;
/// Chips Concerts, Soirées, Brunch…
@override@JsonKey() List<EventCategory> get eventCategories {
  if (_eventCategories is EqualUnmodifiableListView) return _eventCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_eventCategories);
}

/// « Près de vous » (vide sans zone).
 final  List<SpaceSummary> _nearbySpaces;
/// « Près de vous » (vide sans zone).
@override@JsonKey() List<SpaceSummary> get nearbySpaces {
  if (_nearbySpaces is EqualUnmodifiableListView) return _nearbySpaces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nearbySpaces);
}

/// « À la une » (événements et annonces).
 final  List<FeedCard> _featured;
/// « À la une » (événements et annonces).
@override@JsonKey() List<FeedCard> get featured {
  if (_featured is EqualUnmodifiableListView) return _featured;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_featured);
}

/// « Découvrez la Côte d'Ivoire ».
 final  List<City> _destinations;
/// « Découvrez la Côte d'Ivoire ».
@override@JsonKey() List<City> get destinations {
  if (_destinations is EqualUnmodifiableListView) return _destinations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_destinations);
}


/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataCopyWith<_HomeData> get copyWith => __$HomeDataCopyWithImpl<_HomeData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeData&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._eventCategories, _eventCategories)&&const DeepCollectionEquality().equals(other._nearbySpaces, _nearbySpaces)&&const DeepCollectionEquality().equals(other._featured, _featured)&&const DeepCollectionEquality().equals(other._destinations, _destinations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_eventCategories),const DeepCollectionEquality().hash(_nearbySpaces),const DeepCollectionEquality().hash(_featured),const DeepCollectionEquality().hash(_destinations));

@override
String toString() {
  return 'HomeData(categories: $categories, eventCategories: $eventCategories, nearbySpaces: $nearbySpaces, featured: $featured, destinations: $destinations)';
}


}

/// @nodoc
abstract mixin class _$HomeDataCopyWith<$Res> implements $HomeDataCopyWith<$Res> {
  factory _$HomeDataCopyWith(_HomeData value, $Res Function(_HomeData) _then) = __$HomeDataCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogCategory> categories, List<EventCategory> eventCategories, List<SpaceSummary> nearbySpaces, List<FeedCard> featured, List<City> destinations
});




}
/// @nodoc
class __$HomeDataCopyWithImpl<$Res>
    implements _$HomeDataCopyWith<$Res> {
  __$HomeDataCopyWithImpl(this._self, this._then);

  final _HomeData _self;
  final $Res Function(_HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categories = null,Object? eventCategories = null,Object? nearbySpaces = null,Object? featured = null,Object? destinations = null,}) {
  return _then(_HomeData(
categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CatalogCategory>,eventCategories: null == eventCategories ? _self._eventCategories : eventCategories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,nearbySpaces: null == nearbySpaces ? _self._nearbySpaces : nearbySpaces // ignore: cast_nullable_to_non_nullable
as List<SpaceSummary>,featured: null == featured ? _self._featured : featured // ignore: cast_nullable_to_non_nullable
as List<FeedCard>,destinations: null == destinations ? _self._destinations : destinations // ignore: cast_nullable_to_non_nullable
as List<City>,
  ));
}


}

// dart format on
