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
mixin _$EventVenue {

 String get name; String? get spaceId;/// Lien vers la fiche du lieu PLAN SHAP (null pour un lieu libre).
 String? get spaceSlug; String get cityName; String? get communeName;
/// Create a copy of EventVenue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventVenueCopyWith<EventVenue> get copyWith => _$EventVenueCopyWithImpl<EventVenue>(this as EventVenue, _$identity);

  /// Serializes this EventVenue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventVenue&&(identical(other.name, name) || other.name == name)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceSlug, spaceSlug) || other.spaceSlug == spaceSlug)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,spaceId,spaceSlug,cityName,communeName);

@override
String toString() {
  return 'EventVenue(name: $name, spaceId: $spaceId, spaceSlug: $spaceSlug, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class $EventVenueCopyWith<$Res>  {
  factory $EventVenueCopyWith(EventVenue value, $Res Function(EventVenue) _then) = _$EventVenueCopyWithImpl;
@useResult
$Res call({
 String name, String? spaceId, String? spaceSlug, String cityName, String? communeName
});




}
/// @nodoc
class _$EventVenueCopyWithImpl<$Res>
    implements $EventVenueCopyWith<$Res> {
  _$EventVenueCopyWithImpl(this._self, this._then);

  final EventVenue _self;
  final $Res Function(EventVenue) _then;

/// Create a copy of EventVenue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? spaceId = freezed,Object? spaceSlug = freezed,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,spaceSlug: freezed == spaceSlug ? _self.spaceSlug : spaceSlug // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventVenue].
extension EventVenuePatterns on EventVenue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventVenue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventVenue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventVenue value)  $default,){
final _that = this;
switch (_that) {
case _EventVenue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventVenue value)?  $default,){
final _that = this;
switch (_that) {
case _EventVenue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? spaceId,  String? spaceSlug,  String cityName,  String? communeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventVenue() when $default != null:
return $default(_that.name,_that.spaceId,_that.spaceSlug,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? spaceId,  String? spaceSlug,  String cityName,  String? communeName)  $default,) {final _that = this;
switch (_that) {
case _EventVenue():
return $default(_that.name,_that.spaceId,_that.spaceSlug,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? spaceId,  String? spaceSlug,  String cityName,  String? communeName)?  $default,) {final _that = this;
switch (_that) {
case _EventVenue() when $default != null:
return $default(_that.name,_that.spaceId,_that.spaceSlug,_that.cityName,_that.communeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventVenue implements EventVenue {
  const _EventVenue({required this.name, this.spaceId, this.spaceSlug, required this.cityName, this.communeName});
  factory _EventVenue.fromJson(Map<String, dynamic> json) => _$EventVenueFromJson(json);

@override final  String name;
@override final  String? spaceId;
/// Lien vers la fiche du lieu PLAN SHAP (null pour un lieu libre).
@override final  String? spaceSlug;
@override final  String cityName;
@override final  String? communeName;

/// Create a copy of EventVenue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventVenueCopyWith<_EventVenue> get copyWith => __$EventVenueCopyWithImpl<_EventVenue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventVenueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventVenue&&(identical(other.name, name) || other.name == name)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceSlug, spaceSlug) || other.spaceSlug == spaceSlug)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,spaceId,spaceSlug,cityName,communeName);

@override
String toString() {
  return 'EventVenue(name: $name, spaceId: $spaceId, spaceSlug: $spaceSlug, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class _$EventVenueCopyWith<$Res> implements $EventVenueCopyWith<$Res> {
  factory _$EventVenueCopyWith(_EventVenue value, $Res Function(_EventVenue) _then) = __$EventVenueCopyWithImpl;
@override @useResult
$Res call({
 String name, String? spaceId, String? spaceSlug, String cityName, String? communeName
});




}
/// @nodoc
class __$EventVenueCopyWithImpl<$Res>
    implements _$EventVenueCopyWith<$Res> {
  __$EventVenueCopyWithImpl(this._self, this._then);

  final _EventVenue _self;
  final $Res Function(_EventVenue) _then;

/// Create a copy of EventVenue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? spaceId = freezed,Object? spaceSlug = freezed,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_EventVenue(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,spaceSlug: freezed == spaceSlug ? _self.spaceSlug : spaceSlug // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$EventOrganizer {

 String get id; String get slug; String get name; String? get logoUrl; bool get isVerified;
/// Create a copy of EventOrganizer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventOrganizerCopyWith<EventOrganizer> get copyWith => _$EventOrganizerCopyWithImpl<EventOrganizer>(this as EventOrganizer, _$identity);

  /// Serializes this EventOrganizer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventOrganizer&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,logoUrl,isVerified);

@override
String toString() {
  return 'EventOrganizer(id: $id, slug: $slug, name: $name, logoUrl: $logoUrl, isVerified: $isVerified)';
}


}

/// @nodoc
abstract mixin class $EventOrganizerCopyWith<$Res>  {
  factory $EventOrganizerCopyWith(EventOrganizer value, $Res Function(EventOrganizer) _then) = _$EventOrganizerCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String? logoUrl, bool isVerified
});




}
/// @nodoc
class _$EventOrganizerCopyWithImpl<$Res>
    implements $EventOrganizerCopyWith<$Res> {
  _$EventOrganizerCopyWithImpl(this._self, this._then);

  final EventOrganizer _self;
  final $Res Function(EventOrganizer) _then;

/// Create a copy of EventOrganizer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? logoUrl = freezed,Object? isVerified = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventOrganizer].
extension EventOrganizerPatterns on EventOrganizer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventOrganizer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventOrganizer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventOrganizer value)  $default,){
final _that = this;
switch (_that) {
case _EventOrganizer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventOrganizer value)?  $default,){
final _that = this;
switch (_that) {
case _EventOrganizer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String? logoUrl,  bool isVerified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventOrganizer() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.logoUrl,_that.isVerified);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String? logoUrl,  bool isVerified)  $default,) {final _that = this;
switch (_that) {
case _EventOrganizer():
return $default(_that.id,_that.slug,_that.name,_that.logoUrl,_that.isVerified);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String? logoUrl,  bool isVerified)?  $default,) {final _that = this;
switch (_that) {
case _EventOrganizer() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.logoUrl,_that.isVerified);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventOrganizer implements EventOrganizer {
  const _EventOrganizer({required this.id, required this.slug, required this.name, this.logoUrl, this.isVerified = false});
  factory _EventOrganizer.fromJson(Map<String, dynamic> json) => _$EventOrganizerFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String? logoUrl;
@override@JsonKey() final  bool isVerified;

/// Create a copy of EventOrganizer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventOrganizerCopyWith<_EventOrganizer> get copyWith => __$EventOrganizerCopyWithImpl<_EventOrganizer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventOrganizerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventOrganizer&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,logoUrl,isVerified);

@override
String toString() {
  return 'EventOrganizer(id: $id, slug: $slug, name: $name, logoUrl: $logoUrl, isVerified: $isVerified)';
}


}

/// @nodoc
abstract mixin class _$EventOrganizerCopyWith<$Res> implements $EventOrganizerCopyWith<$Res> {
  factory _$EventOrganizerCopyWith(_EventOrganizer value, $Res Function(_EventOrganizer) _then) = __$EventOrganizerCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String? logoUrl, bool isVerified
});




}
/// @nodoc
class __$EventOrganizerCopyWithImpl<$Res>
    implements _$EventOrganizerCopyWith<$Res> {
  __$EventOrganizerCopyWithImpl(this._self, this._then);

  final _EventOrganizer _self;
  final $Res Function(_EventOrganizer) _then;

/// Create a copy of EventOrganizer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? logoUrl = freezed,Object? isVerified = null,}) {
  return _then(_EventOrganizer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$EventSummary {

 String get id; String get slug; String get title; String? get coverUrl; DateTime get startsAt; DateTime get endsAt; bool get isFree;/// « À partir de X FCFA ».
 int? get priceFrom; List<EventCategory> get categories; EventVenue get venue; EventOrganizer get organizer; int? get distanceM; bool get isFeatured; bool get isPast; bool get isFavorite;
/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSummaryCopyWith<EventSummary> get copyWith => _$EventSummaryCopyWithImpl<EventSummary>(this as EventSummary, _$identity);

  /// Serializes this EventSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.organizer, organizer) || other.organizer == organizer)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(categories),venue,organizer,distanceM,isFeatured,isPast,isFavorite);

@override
String toString() {
  return 'EventSummary(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, venue: $venue, organizer: $organizer, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $EventSummaryCopyWith<$Res>  {
  factory $EventSummaryCopyWith(EventSummary value, $Res Function(EventSummary) _then) = _$EventSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, bool isFree, int? priceFrom, List<EventCategory> categories, EventVenue venue, EventOrganizer organizer, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});


$EventVenueCopyWith<$Res> get venue;$EventOrganizerCopyWith<$Res> get organizer;

}
/// @nodoc
class _$EventSummaryCopyWithImpl<$Res>
    implements $EventSummaryCopyWith<$Res> {
  _$EventSummaryCopyWithImpl(this._self, this._then);

  final EventSummary _self;
  final $Res Function(EventSummary) _then;

/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? venue = null,Object? organizer = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,venue: null == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as EventVenue,organizer: null == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as EventOrganizer,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventVenueCopyWith<$Res> get venue {
  
  return $EventVenueCopyWith<$Res>(_self.venue, (value) {
    return _then(_self.copyWith(venue: value));
  });
}/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventOrganizerCopyWith<$Res> get organizer {
  
  return $EventOrganizerCopyWith<$Res>(_self.organizer, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}


/// Adds pattern-matching-related methods to [EventSummary].
extension EventSummaryPatterns on EventSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventSummary value)  $default,){
final _that = this;
switch (_that) {
case _EventSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventSummary value)?  $default,){
final _that = this;
switch (_that) {
case _EventSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  EventVenue venue,  EventOrganizer organizer,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventSummary() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.venue,_that.organizer,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  EventVenue venue,  EventOrganizer organizer,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _EventSummary():
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.venue,_that.organizer,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  bool isFree,  int? priceFrom,  List<EventCategory> categories,  EventVenue venue,  EventOrganizer organizer,  int? distanceM,  bool isFeatured,  bool isPast,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _EventSummary() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.isFree,_that.priceFrom,_that.categories,_that.venue,_that.organizer,_that.distanceM,_that.isFeatured,_that.isPast,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventSummary extends EventSummary {
  const _EventSummary({required this.id, required this.slug, required this.title, this.coverUrl, required this.startsAt, required this.endsAt, this.isFree = false, this.priceFrom, final  List<EventCategory> categories = const <EventCategory>[], required this.venue, required this.organizer, this.distanceM, this.isFeatured = false, this.isPast = false, this.isFavorite = false}): _categories = categories,super._();
  factory _EventSummary.fromJson(Map<String, dynamic> json) => _$EventSummaryFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String? coverUrl;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override@JsonKey() final  bool isFree;
/// « À partir de X FCFA ».
@override final  int? priceFrom;
 final  List<EventCategory> _categories;
@override@JsonKey() List<EventCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  EventVenue venue;
@override final  EventOrganizer organizer;
@override final  int? distanceM;
@override@JsonKey() final  bool isFeatured;
@override@JsonKey() final  bool isPast;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventSummaryCopyWith<_EventSummary> get copyWith => __$EventSummaryCopyWithImpl<_EventSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.priceFrom, priceFrom) || other.priceFrom == priceFrom)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.organizer, organizer) || other.organizer == organizer)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.isPast, isPast) || other.isPast == isPast)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,isFree,priceFrom,const DeepCollectionEquality().hash(_categories),venue,organizer,distanceM,isFeatured,isPast,isFavorite);

@override
String toString() {
  return 'EventSummary(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, isFree: $isFree, priceFrom: $priceFrom, categories: $categories, venue: $venue, organizer: $organizer, distanceM: $distanceM, isFeatured: $isFeatured, isPast: $isPast, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$EventSummaryCopyWith<$Res> implements $EventSummaryCopyWith<$Res> {
  factory _$EventSummaryCopyWith(_EventSummary value, $Res Function(_EventSummary) _then) = __$EventSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, bool isFree, int? priceFrom, List<EventCategory> categories, EventVenue venue, EventOrganizer organizer, int? distanceM, bool isFeatured, bool isPast, bool isFavorite
});


@override $EventVenueCopyWith<$Res> get venue;@override $EventOrganizerCopyWith<$Res> get organizer;

}
/// @nodoc
class __$EventSummaryCopyWithImpl<$Res>
    implements _$EventSummaryCopyWith<$Res> {
  __$EventSummaryCopyWithImpl(this._self, this._then);

  final _EventSummary _self;
  final $Res Function(_EventSummary) _then;

/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? isFree = null,Object? priceFrom = freezed,Object? categories = null,Object? venue = null,Object? organizer = null,Object? distanceM = freezed,Object? isFeatured = null,Object? isPast = null,Object? isFavorite = null,}) {
  return _then(_EventSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,priceFrom: freezed == priceFrom ? _self.priceFrom : priceFrom // ignore: cast_nullable_to_non_nullable
as int?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<EventCategory>,venue: null == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as EventVenue,organizer: null == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as EventOrganizer,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventVenueCopyWith<$Res> get venue {
  
  return $EventVenueCopyWith<$Res>(_self.venue, (value) {
    return _then(_self.copyWith(venue: value));
  });
}/// Create a copy of EventSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventOrganizerCopyWith<$Res> get organizer {
  
  return $EventOrganizerCopyWith<$Res>(_self.organizer, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}


/// @nodoc
mixin _$EventDetail {

@JsonKey(readValue: readSelf, includeToJson: false) EventSummary get summary; String? get description; String? get address; String? get neighborhoodName; Coordinates? get coordinates; int? get minAge; String? get contactPhone; String? get contactWhatsapp; String get shareUrl; String? get videoUrl; int? get videoDurationSeconds;
/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventDetailCopyWith<EventDetail> get copyWith => _$EventDetailCopyWithImpl<EventDetail>(this as EventDetail, _$identity);

  /// Serializes this EventDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.address, address) || other.address == address)&&(identical(other.neighborhoodName, neighborhoodName) || other.neighborhoodName == neighborhoodName)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.contactWhatsapp, contactWhatsapp) || other.contactWhatsapp == contactWhatsapp)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,address,neighborhoodName,coordinates,minAge,contactPhone,contactWhatsapp,shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'EventDetail(summary: $summary, description: $description, address: $address, neighborhoodName: $neighborhoodName, coordinates: $coordinates, minAge: $minAge, contactPhone: $contactPhone, contactWhatsapp: $contactWhatsapp, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class $EventDetailCopyWith<$Res>  {
  factory $EventDetailCopyWith(EventDetail value, $Res Function(EventDetail) _then) = _$EventDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) EventSummary summary, String? description, String? address, String? neighborhoodName, Coordinates? coordinates, int? minAge, String? contactPhone, String? contactWhatsapp, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


$EventSummaryCopyWith<$Res> get summary;$CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class _$EventDetailCopyWithImpl<$Res>
    implements $EventDetailCopyWith<$Res> {
  _$EventDetailCopyWithImpl(this._self, this._then);

  final EventDetail _self;
  final $Res Function(EventDetail) _then;

/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? neighborhoodName = freezed,Object? coordinates = freezed,Object? minAge = freezed,Object? contactPhone = freezed,Object? contactWhatsapp = freezed,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as EventSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodName: freezed == neighborhoodName ? _self.neighborhoodName : neighborhoodName // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,contactWhatsapp: freezed == contactWhatsapp ? _self.contactWhatsapp : contactWhatsapp // ignore: cast_nullable_to_non_nullable
as String?,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventSummaryCopyWith<$Res> get summary {
  
  return $EventSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of EventDetail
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


/// Adds pattern-matching-related methods to [EventDetail].
extension EventDetailPatterns on EventDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventDetail value)  $default,){
final _that = this;
switch (_that) {
case _EventDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventDetail value)?  $default,){
final _that = this;
switch (_that) {
case _EventDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventSummary summary,  String? description,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  int? minAge,  String? contactPhone,  String? contactWhatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.neighborhoodName,_that.coordinates,_that.minAge,_that.contactPhone,_that.contactWhatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventSummary summary,  String? description,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  int? minAge,  String? contactPhone,  String? contactWhatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)  $default,) {final _that = this;
switch (_that) {
case _EventDetail():
return $default(_that.summary,_that.description,_that.address,_that.neighborhoodName,_that.coordinates,_that.minAge,_that.contactPhone,_that.contactWhatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventSummary summary,  String? description,  String? address,  String? neighborhoodName,  Coordinates? coordinates,  int? minAge,  String? contactPhone,  String? contactWhatsapp,  String shareUrl,  String? videoUrl,  int? videoDurationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _EventDetail() when $default != null:
return $default(_that.summary,_that.description,_that.address,_that.neighborhoodName,_that.coordinates,_that.minAge,_that.contactPhone,_that.contactWhatsapp,_that.shareUrl,_that.videoUrl,_that.videoDurationSeconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventDetail extends EventDetail {
  const _EventDetail({@JsonKey(readValue: readSelf, includeToJson: false) required this.summary, this.description, this.address, this.neighborhoodName, this.coordinates, this.minAge, this.contactPhone, this.contactWhatsapp, required this.shareUrl, this.videoUrl, this.videoDurationSeconds}): super._();
  factory _EventDetail.fromJson(Map<String, dynamic> json) => _$EventDetailFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  EventSummary summary;
@override final  String? description;
@override final  String? address;
@override final  String? neighborhoodName;
@override final  Coordinates? coordinates;
@override final  int? minAge;
@override final  String? contactPhone;
@override final  String? contactWhatsapp;
@override final  String shareUrl;
@override final  String? videoUrl;
@override final  int? videoDurationSeconds;

/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventDetailCopyWith<_EventDetail> get copyWith => __$EventDetailCopyWithImpl<_EventDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventDetailToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.address, address) || other.address == address)&&(identical(other.neighborhoodName, neighborhoodName) || other.neighborhoodName == neighborhoodName)&&(identical(other.coordinates, coordinates) || other.coordinates == coordinates)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.contactWhatsapp, contactWhatsapp) || other.contactWhatsapp == contactWhatsapp)&&(identical(other.shareUrl, shareUrl) || other.shareUrl == shareUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.videoDurationSeconds, videoDurationSeconds) || other.videoDurationSeconds == videoDurationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,description,address,neighborhoodName,coordinates,minAge,contactPhone,contactWhatsapp,shareUrl,videoUrl,videoDurationSeconds);

@override
String toString() {
  return 'EventDetail(summary: $summary, description: $description, address: $address, neighborhoodName: $neighborhoodName, coordinates: $coordinates, minAge: $minAge, contactPhone: $contactPhone, contactWhatsapp: $contactWhatsapp, shareUrl: $shareUrl, videoUrl: $videoUrl, videoDurationSeconds: $videoDurationSeconds)';
}


}

/// @nodoc
abstract mixin class _$EventDetailCopyWith<$Res> implements $EventDetailCopyWith<$Res> {
  factory _$EventDetailCopyWith(_EventDetail value, $Res Function(_EventDetail) _then) = __$EventDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) EventSummary summary, String? description, String? address, String? neighborhoodName, Coordinates? coordinates, int? minAge, String? contactPhone, String? contactWhatsapp, String shareUrl, String? videoUrl, int? videoDurationSeconds
});


@override $EventSummaryCopyWith<$Res> get summary;@override $CoordinatesCopyWith<$Res>? get coordinates;

}
/// @nodoc
class __$EventDetailCopyWithImpl<$Res>
    implements _$EventDetailCopyWith<$Res> {
  __$EventDetailCopyWithImpl(this._self, this._then);

  final _EventDetail _self;
  final $Res Function(_EventDetail) _then;

/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? description = freezed,Object? address = freezed,Object? neighborhoodName = freezed,Object? coordinates = freezed,Object? minAge = freezed,Object? contactPhone = freezed,Object? contactWhatsapp = freezed,Object? shareUrl = null,Object? videoUrl = freezed,Object? videoDurationSeconds = freezed,}) {
  return _then(_EventDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as EventSummary,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodName: freezed == neighborhoodName ? _self.neighborhoodName : neighborhoodName // ignore: cast_nullable_to_non_nullable
as String?,coordinates: freezed == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as Coordinates?,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,contactWhatsapp: freezed == contactWhatsapp ? _self.contactWhatsapp : contactWhatsapp // ignore: cast_nullable_to_non_nullable
as String?,shareUrl: null == shareUrl ? _self.shareUrl : shareUrl // ignore: cast_nullable_to_non_nullable
as String,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,videoDurationSeconds: freezed == videoDurationSeconds ? _self.videoDurationSeconds : videoDurationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of EventDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventSummaryCopyWith<$Res> get summary {
  
  return $EventSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of EventDetail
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
mixin _$EventBusiness {

@JsonKey(readValue: readSelf, includeToJson: false) EventDetail get detail;/// Identifiants de la localisation (formulaire du lieu libre).
 String get cityId; String? get communeId; String? get neighborhoodId;@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus get status; int? get capacity; String? get rejectionReason; String? get cancellationReason; DateTime? get cancelledAt; int get viewCount; DateTime? get submittedAt; DateTime? get publishedAt; DateTime? get featuredUntil; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventBusinessCopyWith<EventBusiness> get copyWith => _$EventBusinessCopyWithImpl<EventBusiness>(this as EventBusiness, _$identity);

  /// Serializes this EventBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.status, status) || other.status == status)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,cityId,communeId,neighborhoodId,status,capacity,rejectionReason,cancellationReason,cancelledAt,viewCount,submittedAt,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'EventBusiness(detail: $detail, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, status: $status, capacity: $capacity, rejectionReason: $rejectionReason, cancellationReason: $cancellationReason, cancelledAt: $cancelledAt, viewCount: $viewCount, submittedAt: $submittedAt, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $EventBusinessCopyWith<$Res>  {
  factory $EventBusinessCopyWith(EventBusiness value, $Res Function(EventBusiness) _then) = _$EventBusinessCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) EventDetail detail, String cityId, String? communeId, String? neighborhoodId,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int? capacity, String? rejectionReason, String? cancellationReason, DateTime? cancelledAt, int viewCount, DateTime? submittedAt, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


$EventDetailCopyWith<$Res> get detail;

}
/// @nodoc
class _$EventBusinessCopyWithImpl<$Res>
    implements $EventBusinessCopyWith<$Res> {
  _$EventBusinessCopyWithImpl(this._self, this._then);

  final EventBusiness _self;
  final $Res Function(EventBusiness) _then;

/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? detail = null,Object? cityId = null,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? status = null,Object? capacity = freezed,Object? rejectionReason = freezed,Object? cancellationReason = freezed,Object? cancelledAt = freezed,Object? viewCount = null,Object? submittedAt = freezed,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as EventDetail,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDetailCopyWith<$Res> get detail {
  
  return $EventDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}


/// Adds pattern-matching-related methods to [EventBusiness].
extension EventBusinessPatterns on EventBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventBusiness value)  $default,){
final _that = this;
switch (_that) {
case _EventBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _EventBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventDetail detail,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int? capacity,  String? rejectionReason,  String? cancellationReason,  DateTime? cancelledAt,  int viewCount,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventBusiness() when $default != null:
return $default(_that.detail,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.capacity,_that.rejectionReason,_that.cancellationReason,_that.cancelledAt,_that.viewCount,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventDetail detail,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int? capacity,  String? rejectionReason,  String? cancellationReason,  DateTime? cancelledAt,  int viewCount,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _EventBusiness():
return $default(_that.detail,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.capacity,_that.rejectionReason,_that.cancellationReason,_that.cancelledAt,_that.viewCount,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  EventDetail detail,  String cityId,  String? communeId,  String? neighborhoodId, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int? capacity,  String? rejectionReason,  String? cancellationReason,  DateTime? cancelledAt,  int viewCount,  DateTime? submittedAt,  DateTime? publishedAt,  DateTime? featuredUntil,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _EventBusiness() when $default != null:
return $default(_that.detail,_that.cityId,_that.communeId,_that.neighborhoodId,_that.status,_that.capacity,_that.rejectionReason,_that.cancellationReason,_that.cancelledAt,_that.viewCount,_that.submittedAt,_that.publishedAt,_that.featuredUntil,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventBusiness extends EventBusiness {
  const _EventBusiness({@JsonKey(readValue: readSelf, includeToJson: false) required this.detail, required this.cityId, this.communeId, this.neighborhoodId, @JsonKey(unknownEnumValue: EventStatus.unknown) required this.status, this.capacity, this.rejectionReason, this.cancellationReason, this.cancelledAt, this.viewCount = 0, this.submittedAt, this.publishedAt, this.featuredUntil, required this.createdAt, required this.updatedAt}): super._();
  factory _EventBusiness.fromJson(Map<String, dynamic> json) => _$EventBusinessFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  EventDetail detail;
/// Identifiants de la localisation (formulaire du lieu libre).
@override final  String cityId;
@override final  String? communeId;
@override final  String? neighborhoodId;
@override@JsonKey(unknownEnumValue: EventStatus.unknown) final  EventStatus status;
@override final  int? capacity;
@override final  String? rejectionReason;
@override final  String? cancellationReason;
@override final  DateTime? cancelledAt;
@override@JsonKey() final  int viewCount;
@override final  DateTime? submittedAt;
@override final  DateTime? publishedAt;
@override final  DateTime? featuredUntil;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventBusinessCopyWith<_EventBusiness> get copyWith => __$EventBusinessCopyWithImpl<_EventBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventBusiness&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.status, status) || other.status == status)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.featuredUntil, featuredUntil) || other.featuredUntil == featuredUntil)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,detail,cityId,communeId,neighborhoodId,status,capacity,rejectionReason,cancellationReason,cancelledAt,viewCount,submittedAt,publishedAt,featuredUntil,createdAt,updatedAt);

@override
String toString() {
  return 'EventBusiness(detail: $detail, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, status: $status, capacity: $capacity, rejectionReason: $rejectionReason, cancellationReason: $cancellationReason, cancelledAt: $cancelledAt, viewCount: $viewCount, submittedAt: $submittedAt, publishedAt: $publishedAt, featuredUntil: $featuredUntil, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$EventBusinessCopyWith<$Res> implements $EventBusinessCopyWith<$Res> {
  factory _$EventBusinessCopyWith(_EventBusiness value, $Res Function(_EventBusiness) _then) = __$EventBusinessCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) EventDetail detail, String cityId, String? communeId, String? neighborhoodId,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int? capacity, String? rejectionReason, String? cancellationReason, DateTime? cancelledAt, int viewCount, DateTime? submittedAt, DateTime? publishedAt, DateTime? featuredUntil, DateTime createdAt, DateTime updatedAt
});


@override $EventDetailCopyWith<$Res> get detail;

}
/// @nodoc
class __$EventBusinessCopyWithImpl<$Res>
    implements _$EventBusinessCopyWith<$Res> {
  __$EventBusinessCopyWithImpl(this._self, this._then);

  final _EventBusiness _self;
  final $Res Function(_EventBusiness) _then;

/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? detail = null,Object? cityId = null,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? status = null,Object? capacity = freezed,Object? rejectionReason = freezed,Object? cancellationReason = freezed,Object? cancelledAt = freezed,Object? viewCount = null,Object? submittedAt = freezed,Object? publishedAt = freezed,Object? featuredUntil = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_EventBusiness(
detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as EventDetail,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,featuredUntil: freezed == featuredUntil ? _self.featuredUntil : featuredUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of EventBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventDetailCopyWith<$Res> get detail {
  
  return $EventDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

// dart format on
