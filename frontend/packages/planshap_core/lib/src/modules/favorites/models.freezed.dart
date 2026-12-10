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
mixin _$FavoritesSummary {

 int get spaces; int get cities; int get events; int get announcements; int get total;
/// Create a copy of FavoritesSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesSummaryCopyWith<FavoritesSummary> get copyWith => _$FavoritesSummaryCopyWithImpl<FavoritesSummary>(this as FavoritesSummary, _$identity);

  /// Serializes this FavoritesSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesSummary&&(identical(other.spaces, spaces) || other.spaces == spaces)&&(identical(other.cities, cities) || other.cities == cities)&&(identical(other.events, events) || other.events == events)&&(identical(other.announcements, announcements) || other.announcements == announcements)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,spaces,cities,events,announcements,total);

@override
String toString() {
  return 'FavoritesSummary(spaces: $spaces, cities: $cities, events: $events, announcements: $announcements, total: $total)';
}


}

/// @nodoc
abstract mixin class $FavoritesSummaryCopyWith<$Res>  {
  factory $FavoritesSummaryCopyWith(FavoritesSummary value, $Res Function(FavoritesSummary) _then) = _$FavoritesSummaryCopyWithImpl;
@useResult
$Res call({
 int spaces, int cities, int events, int announcements, int total
});




}
/// @nodoc
class _$FavoritesSummaryCopyWithImpl<$Res>
    implements $FavoritesSummaryCopyWith<$Res> {
  _$FavoritesSummaryCopyWithImpl(this._self, this._then);

  final FavoritesSummary _self;
  final $Res Function(FavoritesSummary) _then;

/// Create a copy of FavoritesSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spaces = null,Object? cities = null,Object? events = null,Object? announcements = null,Object? total = null,}) {
  return _then(_self.copyWith(
spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as int,cities: null == cities ? _self.cities : cities // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as int,announcements: null == announcements ? _self.announcements : announcements // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoritesSummary].
extension FavoritesSummaryPatterns on FavoritesSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritesSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritesSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritesSummary value)  $default,){
final _that = this;
switch (_that) {
case _FavoritesSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritesSummary value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritesSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int spaces,  int cities,  int events,  int announcements,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritesSummary() when $default != null:
return $default(_that.spaces,_that.cities,_that.events,_that.announcements,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int spaces,  int cities,  int events,  int announcements,  int total)  $default,) {final _that = this;
switch (_that) {
case _FavoritesSummary():
return $default(_that.spaces,_that.cities,_that.events,_that.announcements,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int spaces,  int cities,  int events,  int announcements,  int total)?  $default,) {final _that = this;
switch (_that) {
case _FavoritesSummary() when $default != null:
return $default(_that.spaces,_that.cities,_that.events,_that.announcements,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoritesSummary extends FavoritesSummary {
  const _FavoritesSummary({this.spaces = 0, this.cities = 0, this.events = 0, this.announcements = 0, this.total = 0}): super._();
  factory _FavoritesSummary.fromJson(Map<String, dynamic> json) => _$FavoritesSummaryFromJson(json);

@override@JsonKey() final  int spaces;
@override@JsonKey() final  int cities;
@override@JsonKey() final  int events;
@override@JsonKey() final  int announcements;
@override@JsonKey() final  int total;

/// Create a copy of FavoritesSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesSummaryCopyWith<_FavoritesSummary> get copyWith => __$FavoritesSummaryCopyWithImpl<_FavoritesSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoritesSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesSummary&&(identical(other.spaces, spaces) || other.spaces == spaces)&&(identical(other.cities, cities) || other.cities == cities)&&(identical(other.events, events) || other.events == events)&&(identical(other.announcements, announcements) || other.announcements == announcements)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,spaces,cities,events,announcements,total);

@override
String toString() {
  return 'FavoritesSummary(spaces: $spaces, cities: $cities, events: $events, announcements: $announcements, total: $total)';
}


}

/// @nodoc
abstract mixin class _$FavoritesSummaryCopyWith<$Res> implements $FavoritesSummaryCopyWith<$Res> {
  factory _$FavoritesSummaryCopyWith(_FavoritesSummary value, $Res Function(_FavoritesSummary) _then) = __$FavoritesSummaryCopyWithImpl;
@override @useResult
$Res call({
 int spaces, int cities, int events, int announcements, int total
});




}
/// @nodoc
class __$FavoritesSummaryCopyWithImpl<$Res>
    implements _$FavoritesSummaryCopyWith<$Res> {
  __$FavoritesSummaryCopyWithImpl(this._self, this._then);

  final _FavoritesSummary _self;
  final $Res Function(_FavoritesSummary) _then;

/// Create a copy of FavoritesSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spaces = null,Object? cities = null,Object? events = null,Object? announcements = null,Object? total = null,}) {
  return _then(_FavoritesSummary(
spaces: null == spaces ? _self.spaces : spaces // ignore: cast_nullable_to_non_nullable
as int,cities: null == cities ? _self.cities : cities // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as int,announcements: null == announcements ? _self.announcements : announcements // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
