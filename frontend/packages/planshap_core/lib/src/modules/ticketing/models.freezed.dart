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
mixin _$TicketTypeSummary {

 String get id; String get name; String? get description; int get price;@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability get availability;/// Renseigné seulement quand il reste peu de places.
 int? get remaining; int get maxPerOrder; bool get requiresAttendeeName; DateTime? get salesStartAt; DateTime? get salesEndAt;
/// Create a copy of TicketTypeSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketTypeSummaryCopyWith<TicketTypeSummary> get copyWith => _$TicketTypeSummaryCopyWithImpl<TicketTypeSummary>(this as TicketTypeSummary, _$identity);

  /// Serializes this TicketTypeSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketTypeSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.maxPerOrder, maxPerOrder) || other.maxPerOrder == maxPerOrder)&&(identical(other.requiresAttendeeName, requiresAttendeeName) || other.requiresAttendeeName == requiresAttendeeName)&&(identical(other.salesStartAt, salesStartAt) || other.salesStartAt == salesStartAt)&&(identical(other.salesEndAt, salesEndAt) || other.salesEndAt == salesEndAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,price,availability,remaining,maxPerOrder,requiresAttendeeName,salesStartAt,salesEndAt);

@override
String toString() {
  return 'TicketTypeSummary(id: $id, name: $name, description: $description, price: $price, availability: $availability, remaining: $remaining, maxPerOrder: $maxPerOrder, requiresAttendeeName: $requiresAttendeeName, salesStartAt: $salesStartAt, salesEndAt: $salesEndAt)';
}


}

/// @nodoc
abstract mixin class $TicketTypeSummaryCopyWith<$Res>  {
  factory $TicketTypeSummaryCopyWith(TicketTypeSummary value, $Res Function(TicketTypeSummary) _then) = _$TicketTypeSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, int price,@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability availability, int? remaining, int maxPerOrder, bool requiresAttendeeName, DateTime? salesStartAt, DateTime? salesEndAt
});




}
/// @nodoc
class _$TicketTypeSummaryCopyWithImpl<$Res>
    implements $TicketTypeSummaryCopyWith<$Res> {
  _$TicketTypeSummaryCopyWithImpl(this._self, this._then);

  final TicketTypeSummary _self;
  final $Res Function(TicketTypeSummary) _then;

/// Create a copy of TicketTypeSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? price = null,Object? availability = null,Object? remaining = freezed,Object? maxPerOrder = null,Object? requiresAttendeeName = null,Object? salesStartAt = freezed,Object? salesEndAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as TicketAvailability,remaining: freezed == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int?,maxPerOrder: null == maxPerOrder ? _self.maxPerOrder : maxPerOrder // ignore: cast_nullable_to_non_nullable
as int,requiresAttendeeName: null == requiresAttendeeName ? _self.requiresAttendeeName : requiresAttendeeName // ignore: cast_nullable_to_non_nullable
as bool,salesStartAt: freezed == salesStartAt ? _self.salesStartAt : salesStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,salesEndAt: freezed == salesEndAt ? _self.salesEndAt : salesEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketTypeSummary].
extension TicketTypeSummaryPatterns on TicketTypeSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketTypeSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketTypeSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketTypeSummary value)  $default,){
final _that = this;
switch (_that) {
case _TicketTypeSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketTypeSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TicketTypeSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int price, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  int? remaining,  int maxPerOrder,  bool requiresAttendeeName,  DateTime? salesStartAt,  DateTime? salesEndAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketTypeSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.price,_that.availability,_that.remaining,_that.maxPerOrder,_that.requiresAttendeeName,_that.salesStartAt,_that.salesEndAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int price, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  int? remaining,  int maxPerOrder,  bool requiresAttendeeName,  DateTime? salesStartAt,  DateTime? salesEndAt)  $default,) {final _that = this;
switch (_that) {
case _TicketTypeSummary():
return $default(_that.id,_that.name,_that.description,_that.price,_that.availability,_that.remaining,_that.maxPerOrder,_that.requiresAttendeeName,_that.salesStartAt,_that.salesEndAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  int price, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  int? remaining,  int maxPerOrder,  bool requiresAttendeeName,  DateTime? salesStartAt,  DateTime? salesEndAt)?  $default,) {final _that = this;
switch (_that) {
case _TicketTypeSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.price,_that.availability,_that.remaining,_that.maxPerOrder,_that.requiresAttendeeName,_that.salesStartAt,_that.salesEndAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketTypeSummary extends TicketTypeSummary {
  const _TicketTypeSummary({required this.id, required this.name, this.description, required this.price, @JsonKey(unknownEnumValue: TicketAvailability.unknown) this.availability = TicketAvailability.unknown, this.remaining, this.maxPerOrder = 1, this.requiresAttendeeName = false, this.salesStartAt, this.salesEndAt}): super._();
  factory _TicketTypeSummary.fromJson(Map<String, dynamic> json) => _$TicketTypeSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  int price;
@override@JsonKey(unknownEnumValue: TicketAvailability.unknown) final  TicketAvailability availability;
/// Renseigné seulement quand il reste peu de places.
@override final  int? remaining;
@override@JsonKey() final  int maxPerOrder;
@override@JsonKey() final  bool requiresAttendeeName;
@override final  DateTime? salesStartAt;
@override final  DateTime? salesEndAt;

/// Create a copy of TicketTypeSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketTypeSummaryCopyWith<_TicketTypeSummary> get copyWith => __$TicketTypeSummaryCopyWithImpl<_TicketTypeSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketTypeSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketTypeSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.maxPerOrder, maxPerOrder) || other.maxPerOrder == maxPerOrder)&&(identical(other.requiresAttendeeName, requiresAttendeeName) || other.requiresAttendeeName == requiresAttendeeName)&&(identical(other.salesStartAt, salesStartAt) || other.salesStartAt == salesStartAt)&&(identical(other.salesEndAt, salesEndAt) || other.salesEndAt == salesEndAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,price,availability,remaining,maxPerOrder,requiresAttendeeName,salesStartAt,salesEndAt);

@override
String toString() {
  return 'TicketTypeSummary(id: $id, name: $name, description: $description, price: $price, availability: $availability, remaining: $remaining, maxPerOrder: $maxPerOrder, requiresAttendeeName: $requiresAttendeeName, salesStartAt: $salesStartAt, salesEndAt: $salesEndAt)';
}


}

/// @nodoc
abstract mixin class _$TicketTypeSummaryCopyWith<$Res> implements $TicketTypeSummaryCopyWith<$Res> {
  factory _$TicketTypeSummaryCopyWith(_TicketTypeSummary value, $Res Function(_TicketTypeSummary) _then) = __$TicketTypeSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, int price,@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability availability, int? remaining, int maxPerOrder, bool requiresAttendeeName, DateTime? salesStartAt, DateTime? salesEndAt
});




}
/// @nodoc
class __$TicketTypeSummaryCopyWithImpl<$Res>
    implements _$TicketTypeSummaryCopyWith<$Res> {
  __$TicketTypeSummaryCopyWithImpl(this._self, this._then);

  final _TicketTypeSummary _self;
  final $Res Function(_TicketTypeSummary) _then;

/// Create a copy of TicketTypeSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? price = null,Object? availability = null,Object? remaining = freezed,Object? maxPerOrder = null,Object? requiresAttendeeName = null,Object? salesStartAt = freezed,Object? salesEndAt = freezed,}) {
  return _then(_TicketTypeSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as TicketAvailability,remaining: freezed == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int?,maxPerOrder: null == maxPerOrder ? _self.maxPerOrder : maxPerOrder // ignore: cast_nullable_to_non_nullable
as int,requiresAttendeeName: null == requiresAttendeeName ? _self.requiresAttendeeName : requiresAttendeeName // ignore: cast_nullable_to_non_nullable
as bool,salesStartAt: freezed == salesStartAt ? _self.salesStartAt : salesStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,salesEndAt: freezed == salesEndAt ? _self.salesEndAt : salesEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$TicketOrderEvent {

 String get id; String get slug; String get title; String? get coverUrl; DateTime get startsAt; DateTime get endsAt; String get venueName;
/// Create a copy of TicketOrderEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketOrderEventCopyWith<TicketOrderEvent> get copyWith => _$TicketOrderEventCopyWithImpl<TicketOrderEvent>(this as TicketOrderEvent, _$identity);

  /// Serializes this TicketOrderEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketOrderEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,venueName);

@override
String toString() {
  return 'TicketOrderEvent(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName)';
}


}

/// @nodoc
abstract mixin class $TicketOrderEventCopyWith<$Res>  {
  factory $TicketOrderEventCopyWith(TicketOrderEvent value, $Res Function(TicketOrderEvent) _then) = _$TicketOrderEventCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName
});




}
/// @nodoc
class _$TicketOrderEventCopyWithImpl<$Res>
    implements $TicketOrderEventCopyWith<$Res> {
  _$TicketOrderEventCopyWithImpl(this._self, this._then);

  final TicketOrderEvent _self;
  final $Res Function(TicketOrderEvent) _then;

/// Create a copy of TicketOrderEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketOrderEvent].
extension TicketOrderEventPatterns on TicketOrderEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketOrderEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketOrderEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketOrderEvent value)  $default,){
final _that = this;
switch (_that) {
case _TicketOrderEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketOrderEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TicketOrderEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketOrderEvent() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName)  $default,) {final _that = this;
switch (_that) {
case _TicketOrderEvent():
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName)?  $default,) {final _that = this;
switch (_that) {
case _TicketOrderEvent() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketOrderEvent implements TicketOrderEvent {
  const _TicketOrderEvent({required this.id, required this.slug, required this.title, this.coverUrl, required this.startsAt, required this.endsAt, required this.venueName});
  factory _TicketOrderEvent.fromJson(Map<String, dynamic> json) => _$TicketOrderEventFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String? coverUrl;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  String venueName;

/// Create a copy of TicketOrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketOrderEventCopyWith<_TicketOrderEvent> get copyWith => __$TicketOrderEventCopyWithImpl<_TicketOrderEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketOrderEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketOrderEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,venueName);

@override
String toString() {
  return 'TicketOrderEvent(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName)';
}


}

/// @nodoc
abstract mixin class _$TicketOrderEventCopyWith<$Res> implements $TicketOrderEventCopyWith<$Res> {
  factory _$TicketOrderEventCopyWith(_TicketOrderEvent value, $Res Function(_TicketOrderEvent) _then) = __$TicketOrderEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName
});




}
/// @nodoc
class __$TicketOrderEventCopyWithImpl<$Res>
    implements _$TicketOrderEventCopyWith<$Res> {
  __$TicketOrderEventCopyWithImpl(this._self, this._then);

  final _TicketOrderEvent _self;
  final $Res Function(_TicketOrderEvent) _then;

/// Create a copy of TicketOrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,}) {
  return _then(_TicketOrderEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TicketOrderItem {

 String get ticketTypeId; String get ticketTypeName; int get quantity; int get unitPrice; int get lineTotal; List<String>? get attendeeNames;
/// Create a copy of TicketOrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketOrderItemCopyWith<TicketOrderItem> get copyWith => _$TicketOrderItemCopyWithImpl<TicketOrderItem>(this as TicketOrderItem, _$identity);

  /// Serializes this TicketOrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketOrderItem&&(identical(other.ticketTypeId, ticketTypeId) || other.ticketTypeId == ticketTypeId)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&const DeepCollectionEquality().equals(other.attendeeNames, attendeeNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeId,ticketTypeName,quantity,unitPrice,lineTotal,const DeepCollectionEquality().hash(attendeeNames));

@override
String toString() {
  return 'TicketOrderItem(ticketTypeId: $ticketTypeId, ticketTypeName: $ticketTypeName, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, attendeeNames: $attendeeNames)';
}


}

/// @nodoc
abstract mixin class $TicketOrderItemCopyWith<$Res>  {
  factory $TicketOrderItemCopyWith(TicketOrderItem value, $Res Function(TicketOrderItem) _then) = _$TicketOrderItemCopyWithImpl;
@useResult
$Res call({
 String ticketTypeId, String ticketTypeName, int quantity, int unitPrice, int lineTotal, List<String>? attendeeNames
});




}
/// @nodoc
class _$TicketOrderItemCopyWithImpl<$Res>
    implements $TicketOrderItemCopyWith<$Res> {
  _$TicketOrderItemCopyWithImpl(this._self, this._then);

  final TicketOrderItem _self;
  final $Res Function(TicketOrderItem) _then;

/// Create a copy of TicketOrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ticketTypeId = null,Object? ticketTypeName = null,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,Object? attendeeNames = freezed,}) {
  return _then(_self.copyWith(
ticketTypeId: null == ticketTypeId ? _self.ticketTypeId : ticketTypeId // ignore: cast_nullable_to_non_nullable
as String,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as int,attendeeNames: freezed == attendeeNames ? _self.attendeeNames : attendeeNames // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketOrderItem].
extension TicketOrderItemPatterns on TicketOrderItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketOrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketOrderItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketOrderItem value)  $default,){
final _that = this;
switch (_that) {
case _TicketOrderItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketOrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _TicketOrderItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ticketTypeId,  String ticketTypeName,  int quantity,  int unitPrice,  int lineTotal,  List<String>? attendeeNames)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketOrderItem() when $default != null:
return $default(_that.ticketTypeId,_that.ticketTypeName,_that.quantity,_that.unitPrice,_that.lineTotal,_that.attendeeNames);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ticketTypeId,  String ticketTypeName,  int quantity,  int unitPrice,  int lineTotal,  List<String>? attendeeNames)  $default,) {final _that = this;
switch (_that) {
case _TicketOrderItem():
return $default(_that.ticketTypeId,_that.ticketTypeName,_that.quantity,_that.unitPrice,_that.lineTotal,_that.attendeeNames);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ticketTypeId,  String ticketTypeName,  int quantity,  int unitPrice,  int lineTotal,  List<String>? attendeeNames)?  $default,) {final _that = this;
switch (_that) {
case _TicketOrderItem() when $default != null:
return $default(_that.ticketTypeId,_that.ticketTypeName,_that.quantity,_that.unitPrice,_that.lineTotal,_that.attendeeNames);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketOrderItem implements TicketOrderItem {
  const _TicketOrderItem({required this.ticketTypeId, required this.ticketTypeName, required this.quantity, required this.unitPrice, required this.lineTotal, final  List<String>? attendeeNames}): _attendeeNames = attendeeNames;
  factory _TicketOrderItem.fromJson(Map<String, dynamic> json) => _$TicketOrderItemFromJson(json);

@override final  String ticketTypeId;
@override final  String ticketTypeName;
@override final  int quantity;
@override final  int unitPrice;
@override final  int lineTotal;
 final  List<String>? _attendeeNames;
@override List<String>? get attendeeNames {
  final value = _attendeeNames;
  if (value == null) return null;
  if (_attendeeNames is EqualUnmodifiableListView) return _attendeeNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of TicketOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketOrderItemCopyWith<_TicketOrderItem> get copyWith => __$TicketOrderItemCopyWithImpl<_TicketOrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketOrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketOrderItem&&(identical(other.ticketTypeId, ticketTypeId) || other.ticketTypeId == ticketTypeId)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&const DeepCollectionEquality().equals(other._attendeeNames, _attendeeNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeId,ticketTypeName,quantity,unitPrice,lineTotal,const DeepCollectionEquality().hash(_attendeeNames));

@override
String toString() {
  return 'TicketOrderItem(ticketTypeId: $ticketTypeId, ticketTypeName: $ticketTypeName, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, attendeeNames: $attendeeNames)';
}


}

/// @nodoc
abstract mixin class _$TicketOrderItemCopyWith<$Res> implements $TicketOrderItemCopyWith<$Res> {
  factory _$TicketOrderItemCopyWith(_TicketOrderItem value, $Res Function(_TicketOrderItem) _then) = __$TicketOrderItemCopyWithImpl;
@override @useResult
$Res call({
 String ticketTypeId, String ticketTypeName, int quantity, int unitPrice, int lineTotal, List<String>? attendeeNames
});




}
/// @nodoc
class __$TicketOrderItemCopyWithImpl<$Res>
    implements _$TicketOrderItemCopyWith<$Res> {
  __$TicketOrderItemCopyWithImpl(this._self, this._then);

  final _TicketOrderItem _self;
  final $Res Function(_TicketOrderItem) _then;

/// Create a copy of TicketOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ticketTypeId = null,Object? ticketTypeName = null,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,Object? attendeeNames = freezed,}) {
  return _then(_TicketOrderItem(
ticketTypeId: null == ticketTypeId ? _self.ticketTypeId : ticketTypeId // ignore: cast_nullable_to_non_nullable
as String,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as int,attendeeNames: freezed == attendeeNames ? _self._attendeeNames : attendeeNames // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}


/// @nodoc
mixin _$TicketOrder {

 String get id; String get reference;@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus get status; TicketOrderEvent get event; List<TicketOrderItem> get items;/// Montant à payer.
 int get subtotal; String get currency;/// Aucun paiement nécessaire.
 bool get isFree;/// Compte à rebours du paiement.
 DateTime? get expiresAt; DateTime? get paidAt; DateTime get createdAt;
/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketOrderCopyWith<TicketOrder> get copyWith => _$TicketOrderCopyWithImpl<TicketOrder>(this as TicketOrder, _$identity);

  /// Serializes this TicketOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.status, status) || other.status == status)&&(identical(other.event, event) || other.event == event)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reference,status,event,const DeepCollectionEquality().hash(items),subtotal,currency,isFree,expiresAt,paidAt,createdAt);

@override
String toString() {
  return 'TicketOrder(id: $id, reference: $reference, status: $status, event: $event, items: $items, subtotal: $subtotal, currency: $currency, isFree: $isFree, expiresAt: $expiresAt, paidAt: $paidAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $TicketOrderCopyWith<$Res>  {
  factory $TicketOrderCopyWith(TicketOrder value, $Res Function(TicketOrder) _then) = _$TicketOrderCopyWithImpl;
@useResult
$Res call({
 String id, String reference,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status, TicketOrderEvent event, List<TicketOrderItem> items, int subtotal, String currency, bool isFree, DateTime? expiresAt, DateTime? paidAt, DateTime createdAt
});


$TicketOrderEventCopyWith<$Res> get event;

}
/// @nodoc
class _$TicketOrderCopyWithImpl<$Res>
    implements $TicketOrderCopyWith<$Res> {
  _$TicketOrderCopyWithImpl(this._self, this._then);

  final TicketOrder _self;
  final $Res Function(TicketOrder) _then;

/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reference = null,Object? status = null,Object? event = null,Object? items = null,Object? subtotal = null,Object? currency = null,Object? isFree = null,Object? expiresAt = freezed,Object? paidAt = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as TicketOrderEvent,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TicketOrderItem>,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketOrderEventCopyWith<$Res> get event {
  
  return $TicketOrderEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// Adds pattern-matching-related methods to [TicketOrder].
extension TicketOrderPatterns on TicketOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketOrder value)  $default,){
final _that = this;
switch (_that) {
case _TicketOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketOrder value)?  $default,){
final _that = this;
switch (_that) {
case _TicketOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  TicketOrderEvent event,  List<TicketOrderItem> items,  int subtotal,  String currency,  bool isFree,  DateTime? expiresAt,  DateTime? paidAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketOrder() when $default != null:
return $default(_that.id,_that.reference,_that.status,_that.event,_that.items,_that.subtotal,_that.currency,_that.isFree,_that.expiresAt,_that.paidAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  TicketOrderEvent event,  List<TicketOrderItem> items,  int subtotal,  String currency,  bool isFree,  DateTime? expiresAt,  DateTime? paidAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TicketOrder():
return $default(_that.id,_that.reference,_that.status,_that.event,_that.items,_that.subtotal,_that.currency,_that.isFree,_that.expiresAt,_that.paidAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus status,  TicketOrderEvent event,  List<TicketOrderItem> items,  int subtotal,  String currency,  bool isFree,  DateTime? expiresAt,  DateTime? paidAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TicketOrder() when $default != null:
return $default(_that.id,_that.reference,_that.status,_that.event,_that.items,_that.subtotal,_that.currency,_that.isFree,_that.expiresAt,_that.paidAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketOrder extends TicketOrder {
  const _TicketOrder({required this.id, required this.reference, @JsonKey(unknownEnumValue: OrderStatus.unknown) required this.status, required this.event, final  List<TicketOrderItem> items = const <TicketOrderItem>[], required this.subtotal, this.currency = 'XOF', this.isFree = false, this.expiresAt, this.paidAt, required this.createdAt}): _items = items,super._();
  factory _TicketOrder.fromJson(Map<String, dynamic> json) => _$TicketOrderFromJson(json);

@override final  String id;
@override final  String reference;
@override@JsonKey(unknownEnumValue: OrderStatus.unknown) final  OrderStatus status;
@override final  TicketOrderEvent event;
 final  List<TicketOrderItem> _items;
@override@JsonKey() List<TicketOrderItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Montant à payer.
@override final  int subtotal;
@override@JsonKey() final  String currency;
/// Aucun paiement nécessaire.
@override@JsonKey() final  bool isFree;
/// Compte à rebours du paiement.
@override final  DateTime? expiresAt;
@override final  DateTime? paidAt;
@override final  DateTime createdAt;

/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketOrderCopyWith<_TicketOrder> get copyWith => __$TicketOrderCopyWithImpl<_TicketOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketOrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.status, status) || other.status == status)&&(identical(other.event, event) || other.event == event)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reference,status,event,const DeepCollectionEquality().hash(_items),subtotal,currency,isFree,expiresAt,paidAt,createdAt);

@override
String toString() {
  return 'TicketOrder(id: $id, reference: $reference, status: $status, event: $event, items: $items, subtotal: $subtotal, currency: $currency, isFree: $isFree, expiresAt: $expiresAt, paidAt: $paidAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TicketOrderCopyWith<$Res> implements $TicketOrderCopyWith<$Res> {
  factory _$TicketOrderCopyWith(_TicketOrder value, $Res Function(_TicketOrder) _then) = __$TicketOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String reference,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus status, TicketOrderEvent event, List<TicketOrderItem> items, int subtotal, String currency, bool isFree, DateTime? expiresAt, DateTime? paidAt, DateTime createdAt
});


@override $TicketOrderEventCopyWith<$Res> get event;

}
/// @nodoc
class __$TicketOrderCopyWithImpl<$Res>
    implements _$TicketOrderCopyWith<$Res> {
  __$TicketOrderCopyWithImpl(this._self, this._then);

  final _TicketOrder _self;
  final $Res Function(_TicketOrder) _then;

/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reference = null,Object? status = null,Object? event = null,Object? items = null,Object? subtotal = null,Object? currency = null,Object? isFree = null,Object? expiresAt = freezed,Object? paidAt = freezed,Object? createdAt = null,}) {
  return _then(_TicketOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as TicketOrderEvent,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TicketOrderItem>,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of TicketOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketOrderEventCopyWith<$Res> get event {
  
  return $TicketOrderEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// @nodoc
mixin _$PaymentInit {

 String get paymentId; String get orderId; String get orderReference; String get provider; int get amount; String get currency; String get checkoutUrl; DateTime? get orderExpiresAt;
/// Create a copy of PaymentInit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentInitCopyWith<PaymentInit> get copyWith => _$PaymentInitCopyWithImpl<PaymentInit>(this as PaymentInit, _$identity);

  /// Serializes this PaymentInit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentInit&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.orderExpiresAt, orderExpiresAt) || other.orderExpiresAt == orderExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,paymentId,orderId,orderReference,provider,amount,currency,checkoutUrl,orderExpiresAt);

@override
String toString() {
  return 'PaymentInit(paymentId: $paymentId, orderId: $orderId, orderReference: $orderReference, provider: $provider, amount: $amount, currency: $currency, checkoutUrl: $checkoutUrl, orderExpiresAt: $orderExpiresAt)';
}


}

/// @nodoc
abstract mixin class $PaymentInitCopyWith<$Res>  {
  factory $PaymentInitCopyWith(PaymentInit value, $Res Function(PaymentInit) _then) = _$PaymentInitCopyWithImpl;
@useResult
$Res call({
 String paymentId, String orderId, String orderReference, String provider, int amount, String currency, String checkoutUrl, DateTime? orderExpiresAt
});




}
/// @nodoc
class _$PaymentInitCopyWithImpl<$Res>
    implements $PaymentInitCopyWith<$Res> {
  _$PaymentInitCopyWithImpl(this._self, this._then);

  final PaymentInit _self;
  final $Res Function(PaymentInit) _then;

/// Create a copy of PaymentInit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paymentId = null,Object? orderId = null,Object? orderReference = null,Object? provider = null,Object? amount = null,Object? currency = null,Object? checkoutUrl = null,Object? orderExpiresAt = freezed,}) {
  return _then(_self.copyWith(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,orderExpiresAt: freezed == orderExpiresAt ? _self.orderExpiresAt : orderExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentInit].
extension PaymentInitPatterns on PaymentInit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentInit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentInit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentInit value)  $default,){
final _that = this;
switch (_that) {
case _PaymentInit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentInit value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentInit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String paymentId,  String orderId,  String orderReference,  String provider,  int amount,  String currency,  String checkoutUrl,  DateTime? orderExpiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentInit() when $default != null:
return $default(_that.paymentId,_that.orderId,_that.orderReference,_that.provider,_that.amount,_that.currency,_that.checkoutUrl,_that.orderExpiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String paymentId,  String orderId,  String orderReference,  String provider,  int amount,  String currency,  String checkoutUrl,  DateTime? orderExpiresAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentInit():
return $default(_that.paymentId,_that.orderId,_that.orderReference,_that.provider,_that.amount,_that.currency,_that.checkoutUrl,_that.orderExpiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String paymentId,  String orderId,  String orderReference,  String provider,  int amount,  String currency,  String checkoutUrl,  DateTime? orderExpiresAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentInit() when $default != null:
return $default(_that.paymentId,_that.orderId,_that.orderReference,_that.provider,_that.amount,_that.currency,_that.checkoutUrl,_that.orderExpiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentInit implements PaymentInit {
  const _PaymentInit({required this.paymentId, required this.orderId, required this.orderReference, required this.provider, required this.amount, this.currency = 'XOF', required this.checkoutUrl, this.orderExpiresAt});
  factory _PaymentInit.fromJson(Map<String, dynamic> json) => _$PaymentInitFromJson(json);

@override final  String paymentId;
@override final  String orderId;
@override final  String orderReference;
@override final  String provider;
@override final  int amount;
@override@JsonKey() final  String currency;
@override final  String checkoutUrl;
@override final  DateTime? orderExpiresAt;

/// Create a copy of PaymentInit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentInitCopyWith<_PaymentInit> get copyWith => __$PaymentInitCopyWithImpl<_PaymentInit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentInitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentInit&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.checkoutUrl, checkoutUrl) || other.checkoutUrl == checkoutUrl)&&(identical(other.orderExpiresAt, orderExpiresAt) || other.orderExpiresAt == orderExpiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,paymentId,orderId,orderReference,provider,amount,currency,checkoutUrl,orderExpiresAt);

@override
String toString() {
  return 'PaymentInit(paymentId: $paymentId, orderId: $orderId, orderReference: $orderReference, provider: $provider, amount: $amount, currency: $currency, checkoutUrl: $checkoutUrl, orderExpiresAt: $orderExpiresAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentInitCopyWith<$Res> implements $PaymentInitCopyWith<$Res> {
  factory _$PaymentInitCopyWith(_PaymentInit value, $Res Function(_PaymentInit) _then) = __$PaymentInitCopyWithImpl;
@override @useResult
$Res call({
 String paymentId, String orderId, String orderReference, String provider, int amount, String currency, String checkoutUrl, DateTime? orderExpiresAt
});




}
/// @nodoc
class __$PaymentInitCopyWithImpl<$Res>
    implements _$PaymentInitCopyWith<$Res> {
  __$PaymentInitCopyWithImpl(this._self, this._then);

  final _PaymentInit _self;
  final $Res Function(_PaymentInit) _then;

/// Create a copy of PaymentInit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paymentId = null,Object? orderId = null,Object? orderReference = null,Object? provider = null,Object? amount = null,Object? currency = null,Object? checkoutUrl = null,Object? orderExpiresAt = freezed,}) {
  return _then(_PaymentInit(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,checkoutUrl: null == checkoutUrl ? _self.checkoutUrl : checkoutUrl // ignore: cast_nullable_to_non_nullable
as String,orderExpiresAt: freezed == orderExpiresAt ? _self.orderExpiresAt : orderExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PaymentState {

 String get orderId; String get orderReference;@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus get orderStatus;@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus? get paymentStatus; String? get failureReason;/// Paiement tardif sans places restantes : remboursement à venir.
 bool get refundRequired;
/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentStateCopyWith<PaymentState> get copyWith => _$PaymentStateCopyWithImpl<PaymentState>(this as PaymentState, _$identity);

  /// Serializes this PaymentState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentState&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.orderStatus, orderStatus) || other.orderStatus == orderStatus)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.refundRequired, refundRequired) || other.refundRequired == refundRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orderId,orderReference,orderStatus,paymentStatus,failureReason,refundRequired);

@override
String toString() {
  return 'PaymentState(orderId: $orderId, orderReference: $orderReference, orderStatus: $orderStatus, paymentStatus: $paymentStatus, failureReason: $failureReason, refundRequired: $refundRequired)';
}


}

/// @nodoc
abstract mixin class $PaymentStateCopyWith<$Res>  {
  factory $PaymentStateCopyWith(PaymentState value, $Res Function(PaymentState) _then) = _$PaymentStateCopyWithImpl;
@useResult
$Res call({
 String orderId, String orderReference,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus orderStatus,@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus? paymentStatus, String? failureReason, bool refundRequired
});




}
/// @nodoc
class _$PaymentStateCopyWithImpl<$Res>
    implements $PaymentStateCopyWith<$Res> {
  _$PaymentStateCopyWithImpl(this._self, this._then);

  final PaymentState _self;
  final $Res Function(PaymentState) _then;

/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? orderReference = null,Object? orderStatus = null,Object? paymentStatus = freezed,Object? failureReason = freezed,Object? refundRequired = null,}) {
  return _then(_self.copyWith(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,orderStatus: null == orderStatus ? _self.orderStatus : orderStatus // ignore: cast_nullable_to_non_nullable
as OrderStatus,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,refundRequired: null == refundRequired ? _self.refundRequired : refundRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentState].
extension PaymentStatePatterns on PaymentState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentState value)  $default,){
final _that = this;
switch (_that) {
case _PaymentState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentState value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String orderId,  String orderReference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus orderStatus, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus? paymentStatus,  String? failureReason,  bool refundRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
return $default(_that.orderId,_that.orderReference,_that.orderStatus,_that.paymentStatus,_that.failureReason,_that.refundRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String orderId,  String orderReference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus orderStatus, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus? paymentStatus,  String? failureReason,  bool refundRequired)  $default,) {final _that = this;
switch (_that) {
case _PaymentState():
return $default(_that.orderId,_that.orderReference,_that.orderStatus,_that.paymentStatus,_that.failureReason,_that.refundRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String orderId,  String orderReference, @JsonKey(unknownEnumValue: OrderStatus.unknown)  OrderStatus orderStatus, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus? paymentStatus,  String? failureReason,  bool refundRequired)?  $default,) {final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
return $default(_that.orderId,_that.orderReference,_that.orderStatus,_that.paymentStatus,_that.failureReason,_that.refundRequired);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentState extends PaymentState {
  const _PaymentState({required this.orderId, required this.orderReference, @JsonKey(unknownEnumValue: OrderStatus.unknown) required this.orderStatus, @JsonKey(unknownEnumValue: PaymentStatus.unknown) this.paymentStatus, this.failureReason, this.refundRequired = false}): super._();
  factory _PaymentState.fromJson(Map<String, dynamic> json) => _$PaymentStateFromJson(json);

@override final  String orderId;
@override final  String orderReference;
@override@JsonKey(unknownEnumValue: OrderStatus.unknown) final  OrderStatus orderStatus;
@override@JsonKey(unknownEnumValue: PaymentStatus.unknown) final  PaymentStatus? paymentStatus;
@override final  String? failureReason;
/// Paiement tardif sans places restantes : remboursement à venir.
@override@JsonKey() final  bool refundRequired;

/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentStateCopyWith<_PaymentState> get copyWith => __$PaymentStateCopyWithImpl<_PaymentState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentStateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentState&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.orderStatus, orderStatus) || other.orderStatus == orderStatus)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.refundRequired, refundRequired) || other.refundRequired == refundRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orderId,orderReference,orderStatus,paymentStatus,failureReason,refundRequired);

@override
String toString() {
  return 'PaymentState(orderId: $orderId, orderReference: $orderReference, orderStatus: $orderStatus, paymentStatus: $paymentStatus, failureReason: $failureReason, refundRequired: $refundRequired)';
}


}

/// @nodoc
abstract mixin class _$PaymentStateCopyWith<$Res> implements $PaymentStateCopyWith<$Res> {
  factory _$PaymentStateCopyWith(_PaymentState value, $Res Function(_PaymentState) _then) = __$PaymentStateCopyWithImpl;
@override @useResult
$Res call({
 String orderId, String orderReference,@JsonKey(unknownEnumValue: OrderStatus.unknown) OrderStatus orderStatus,@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus? paymentStatus, String? failureReason, bool refundRequired
});




}
/// @nodoc
class __$PaymentStateCopyWithImpl<$Res>
    implements _$PaymentStateCopyWith<$Res> {
  __$PaymentStateCopyWithImpl(this._self, this._then);

  final _PaymentState _self;
  final $Res Function(_PaymentState) _then;

/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? orderReference = null,Object? orderStatus = null,Object? paymentStatus = freezed,Object? failureReason = freezed,Object? refundRequired = null,}) {
  return _then(_PaymentState(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,orderStatus: null == orderStatus ? _self.orderStatus : orderStatus // ignore: cast_nullable_to_non_nullable
as OrderStatus,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as PaymentStatus?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,refundRequired: null == refundRequired ? _self.refundRequired : refundRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TicketEvent {

 String get id; String get slug; String get title; String? get coverUrl; DateTime get startsAt; DateTime get endsAt; String get venueName; String? get address; String get cityName; String? get communeName;
/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketEventCopyWith<TicketEvent> get copyWith => _$TicketEventCopyWithImpl<TicketEvent>(this as TicketEvent, _$identity);

  /// Serializes this TicketEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName)&&(identical(other.address, address) || other.address == address)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,venueName,address,cityName,communeName);

@override
String toString() {
  return 'TicketEvent(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName, address: $address, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class $TicketEventCopyWith<$Res>  {
  factory $TicketEventCopyWith(TicketEvent value, $Res Function(TicketEvent) _then) = _$TicketEventCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName, String? address, String cityName, String? communeName
});




}
/// @nodoc
class _$TicketEventCopyWithImpl<$Res>
    implements $TicketEventCopyWith<$Res> {
  _$TicketEventCopyWithImpl(this._self, this._then);

  final TicketEvent _self;
  final $Res Function(TicketEvent) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,Object? address = freezed,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketEvent].
extension TicketEventPatterns on TicketEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketEvent value)  $default,){
final _that = this;
switch (_that) {
case _TicketEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String? address,  String cityName,  String? communeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.address,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String? address,  String cityName,  String? communeName)  $default,) {final _that = this;
switch (_that) {
case _TicketEvent():
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.address,_that.cityName,_that.communeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String? address,  String cityName,  String? communeName)?  $default,) {final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
return $default(_that.id,_that.slug,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.address,_that.cityName,_that.communeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketEvent extends TicketEvent {
  const _TicketEvent({required this.id, required this.slug, required this.title, this.coverUrl, required this.startsAt, required this.endsAt, required this.venueName, this.address, required this.cityName, this.communeName}): super._();
  factory _TicketEvent.fromJson(Map<String, dynamic> json) => _$TicketEventFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String title;
@override final  String? coverUrl;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  String venueName;
@override final  String? address;
@override final  String cityName;
@override final  String? communeName;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketEventCopyWith<_TicketEvent> get copyWith => __$TicketEventCopyWithImpl<_TicketEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName)&&(identical(other.address, address) || other.address == address)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.communeName, communeName) || other.communeName == communeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,title,coverUrl,startsAt,endsAt,venueName,address,cityName,communeName);

@override
String toString() {
  return 'TicketEvent(id: $id, slug: $slug, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName, address: $address, cityName: $cityName, communeName: $communeName)';
}


}

/// @nodoc
abstract mixin class _$TicketEventCopyWith<$Res> implements $TicketEventCopyWith<$Res> {
  factory _$TicketEventCopyWith(_TicketEvent value, $Res Function(_TicketEvent) _then) = __$TicketEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName, String? address, String cityName, String? communeName
});




}
/// @nodoc
class __$TicketEventCopyWithImpl<$Res>
    implements _$TicketEventCopyWith<$Res> {
  __$TicketEventCopyWithImpl(this._self, this._then);

  final _TicketEvent _self;
  final $Res Function(_TicketEvent) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,Object? address = freezed,Object? cityName = null,Object? communeName = freezed,}) {
  return _then(_TicketEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,communeName: freezed == communeName ? _self.communeName : communeName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Ticket {

 String get id;/// PSH-2026-X7A93K
 String get code;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get status; String get ticketTypeName; int get price; String? get attendeeName; TicketEvent get event; String get orderReference;/// Présent uniquement si le billet est valide.
 String? get qrToken; DateTime? get usedAt; DateTime get createdAt;
/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketCopyWith<Ticket> get copyWith => _$TicketCopyWithImpl<Ticket>(this as Ticket, _$identity);

  /// Serializes this Ticket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ticket&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.price, price) || other.price == price)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.event, event) || other.event == event)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,status,ticketTypeName,price,attendeeName,event,orderReference,qrToken,usedAt,createdAt);

@override
String toString() {
  return 'Ticket(id: $id, code: $code, status: $status, ticketTypeName: $ticketTypeName, price: $price, attendeeName: $attendeeName, event: $event, orderReference: $orderReference, qrToken: $qrToken, usedAt: $usedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $TicketCopyWith<$Res>  {
  factory $TicketCopyWith(Ticket value, $Res Function(Ticket) _then) = _$TicketCopyWithImpl;
@useResult
$Res call({
 String id, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, int price, String? attendeeName, TicketEvent event, String orderReference, String? qrToken, DateTime? usedAt, DateTime createdAt
});


$TicketEventCopyWith<$Res> get event;

}
/// @nodoc
class _$TicketCopyWithImpl<$Res>
    implements $TicketCopyWith<$Res> {
  _$TicketCopyWithImpl(this._self, this._then);

  final Ticket _self;
  final $Res Function(Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? price = null,Object? attendeeName = freezed,Object? event = null,Object? orderReference = null,Object? qrToken = freezed,Object? usedAt = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as TicketEvent,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,qrToken: freezed == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String?,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketEventCopyWith<$Res> get event {
  
  return $TicketEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// Adds pattern-matching-related methods to [Ticket].
extension TicketPatterns on Ticket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ticket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ticket value)  $default,){
final _that = this;
switch (_that) {
case _Ticket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ticket value)?  $default,){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  TicketEvent event,  String orderReference,  String? qrToken,  DateTime? usedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.event,_that.orderReference,_that.qrToken,_that.usedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  TicketEvent event,  String orderReference,  String? qrToken,  DateTime? usedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Ticket():
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.event,_that.orderReference,_that.qrToken,_that.usedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  TicketEvent event,  String orderReference,  String? qrToken,  DateTime? usedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.event,_that.orderReference,_that.qrToken,_that.usedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Ticket extends Ticket {
  const _Ticket({required this.id, required this.code, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.status, required this.ticketTypeName, required this.price, this.attendeeName, required this.event, required this.orderReference, this.qrToken, this.usedAt, required this.createdAt}): super._();
  factory _Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);

@override final  String id;
/// PSH-2026-X7A93K
@override final  String code;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus status;
@override final  String ticketTypeName;
@override final  int price;
@override final  String? attendeeName;
@override final  TicketEvent event;
@override final  String orderReference;
/// Présent uniquement si le billet est valide.
@override final  String? qrToken;
@override final  DateTime? usedAt;
@override final  DateTime createdAt;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketCopyWith<_Ticket> get copyWith => __$TicketCopyWithImpl<_Ticket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ticket&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.price, price) || other.price == price)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.event, event) || other.event == event)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,status,ticketTypeName,price,attendeeName,event,orderReference,qrToken,usedAt,createdAt);

@override
String toString() {
  return 'Ticket(id: $id, code: $code, status: $status, ticketTypeName: $ticketTypeName, price: $price, attendeeName: $attendeeName, event: $event, orderReference: $orderReference, qrToken: $qrToken, usedAt: $usedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TicketCopyWith<$Res> implements $TicketCopyWith<$Res> {
  factory _$TicketCopyWith(_Ticket value, $Res Function(_Ticket) _then) = __$TicketCopyWithImpl;
@override @useResult
$Res call({
 String id, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, int price, String? attendeeName, TicketEvent event, String orderReference, String? qrToken, DateTime? usedAt, DateTime createdAt
});


@override $TicketEventCopyWith<$Res> get event;

}
/// @nodoc
class __$TicketCopyWithImpl<$Res>
    implements _$TicketCopyWith<$Res> {
  __$TicketCopyWithImpl(this._self, this._then);

  final _Ticket _self;
  final $Res Function(_Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? price = null,Object? attendeeName = freezed,Object? event = null,Object? orderReference = null,Object? qrToken = freezed,Object? usedAt = freezed,Object? createdAt = null,}) {
  return _then(_Ticket(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as TicketEvent,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,qrToken: freezed == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String?,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketEventCopyWith<$Res> get event {
  
  return $TicketEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// @nodoc
mixin _$TicketTypeBusiness {

 String get id; String get eventId; String get name; String? get description; int get price; int get quantity; int get soldCount; int get reservedCount;/// Places encore disponibles (quantité − vendus − réservés).
 int get available;@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability get availability; DateTime? get salesStartAt; DateTime? get salesEndAt; int get maxPerOrder; bool get requiresAttendeeName; int get sortOrder; bool get isActive; DateTime get createdAt;
/// Create a copy of TicketTypeBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketTypeBusinessCopyWith<TicketTypeBusiness> get copyWith => _$TicketTypeBusinessCopyWithImpl<TicketTypeBusiness>(this as TicketTypeBusiness, _$identity);

  /// Serializes this TicketTypeBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketTypeBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.reservedCount, reservedCount) || other.reservedCount == reservedCount)&&(identical(other.available, available) || other.available == available)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.salesStartAt, salesStartAt) || other.salesStartAt == salesStartAt)&&(identical(other.salesEndAt, salesEndAt) || other.salesEndAt == salesEndAt)&&(identical(other.maxPerOrder, maxPerOrder) || other.maxPerOrder == maxPerOrder)&&(identical(other.requiresAttendeeName, requiresAttendeeName) || other.requiresAttendeeName == requiresAttendeeName)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,eventId,name,description,price,quantity,soldCount,reservedCount,available,availability,salesStartAt,salesEndAt,maxPerOrder,requiresAttendeeName,sortOrder,isActive,createdAt);

@override
String toString() {
  return 'TicketTypeBusiness(id: $id, eventId: $eventId, name: $name, description: $description, price: $price, quantity: $quantity, soldCount: $soldCount, reservedCount: $reservedCount, available: $available, availability: $availability, salesStartAt: $salesStartAt, salesEndAt: $salesEndAt, maxPerOrder: $maxPerOrder, requiresAttendeeName: $requiresAttendeeName, sortOrder: $sortOrder, isActive: $isActive, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $TicketTypeBusinessCopyWith<$Res>  {
  factory $TicketTypeBusinessCopyWith(TicketTypeBusiness value, $Res Function(TicketTypeBusiness) _then) = _$TicketTypeBusinessCopyWithImpl;
@useResult
$Res call({
 String id, String eventId, String name, String? description, int price, int quantity, int soldCount, int reservedCount, int available,@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability availability, DateTime? salesStartAt, DateTime? salesEndAt, int maxPerOrder, bool requiresAttendeeName, int sortOrder, bool isActive, DateTime createdAt
});




}
/// @nodoc
class _$TicketTypeBusinessCopyWithImpl<$Res>
    implements $TicketTypeBusinessCopyWith<$Res> {
  _$TicketTypeBusinessCopyWithImpl(this._self, this._then);

  final TicketTypeBusiness _self;
  final $Res Function(TicketTypeBusiness) _then;

/// Create a copy of TicketTypeBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventId = null,Object? name = null,Object? description = freezed,Object? price = null,Object? quantity = null,Object? soldCount = null,Object? reservedCount = null,Object? available = null,Object? availability = null,Object? salesStartAt = freezed,Object? salesEndAt = freezed,Object? maxPerOrder = null,Object? requiresAttendeeName = null,Object? sortOrder = null,Object? isActive = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,reservedCount: null == reservedCount ? _self.reservedCount : reservedCount // ignore: cast_nullable_to_non_nullable
as int,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as TicketAvailability,salesStartAt: freezed == salesStartAt ? _self.salesStartAt : salesStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,salesEndAt: freezed == salesEndAt ? _self.salesEndAt : salesEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,maxPerOrder: null == maxPerOrder ? _self.maxPerOrder : maxPerOrder // ignore: cast_nullable_to_non_nullable
as int,requiresAttendeeName: null == requiresAttendeeName ? _self.requiresAttendeeName : requiresAttendeeName // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketTypeBusiness].
extension TicketTypeBusinessPatterns on TicketTypeBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketTypeBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketTypeBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketTypeBusiness value)  $default,){
final _that = this;
switch (_that) {
case _TicketTypeBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketTypeBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _TicketTypeBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String eventId,  String name,  String? description,  int price,  int quantity,  int soldCount,  int reservedCount,  int available, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  DateTime? salesStartAt,  DateTime? salesEndAt,  int maxPerOrder,  bool requiresAttendeeName,  int sortOrder,  bool isActive,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketTypeBusiness() when $default != null:
return $default(_that.id,_that.eventId,_that.name,_that.description,_that.price,_that.quantity,_that.soldCount,_that.reservedCount,_that.available,_that.availability,_that.salesStartAt,_that.salesEndAt,_that.maxPerOrder,_that.requiresAttendeeName,_that.sortOrder,_that.isActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String eventId,  String name,  String? description,  int price,  int quantity,  int soldCount,  int reservedCount,  int available, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  DateTime? salesStartAt,  DateTime? salesEndAt,  int maxPerOrder,  bool requiresAttendeeName,  int sortOrder,  bool isActive,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TicketTypeBusiness():
return $default(_that.id,_that.eventId,_that.name,_that.description,_that.price,_that.quantity,_that.soldCount,_that.reservedCount,_that.available,_that.availability,_that.salesStartAt,_that.salesEndAt,_that.maxPerOrder,_that.requiresAttendeeName,_that.sortOrder,_that.isActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String eventId,  String name,  String? description,  int price,  int quantity,  int soldCount,  int reservedCount,  int available, @JsonKey(unknownEnumValue: TicketAvailability.unknown)  TicketAvailability availability,  DateTime? salesStartAt,  DateTime? salesEndAt,  int maxPerOrder,  bool requiresAttendeeName,  int sortOrder,  bool isActive,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TicketTypeBusiness() when $default != null:
return $default(_that.id,_that.eventId,_that.name,_that.description,_that.price,_that.quantity,_that.soldCount,_that.reservedCount,_that.available,_that.availability,_that.salesStartAt,_that.salesEndAt,_that.maxPerOrder,_that.requiresAttendeeName,_that.sortOrder,_that.isActive,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketTypeBusiness extends TicketTypeBusiness {
  const _TicketTypeBusiness({required this.id, required this.eventId, required this.name, this.description, required this.price, required this.quantity, this.soldCount = 0, this.reservedCount = 0, this.available = 0, @JsonKey(unknownEnumValue: TicketAvailability.unknown) this.availability = TicketAvailability.unknown, this.salesStartAt, this.salesEndAt, this.maxPerOrder = 10, this.requiresAttendeeName = false, this.sortOrder = 0, this.isActive = true, required this.createdAt}): super._();
  factory _TicketTypeBusiness.fromJson(Map<String, dynamic> json) => _$TicketTypeBusinessFromJson(json);

@override final  String id;
@override final  String eventId;
@override final  String name;
@override final  String? description;
@override final  int price;
@override final  int quantity;
@override@JsonKey() final  int soldCount;
@override@JsonKey() final  int reservedCount;
/// Places encore disponibles (quantité − vendus − réservés).
@override@JsonKey() final  int available;
@override@JsonKey(unknownEnumValue: TicketAvailability.unknown) final  TicketAvailability availability;
@override final  DateTime? salesStartAt;
@override final  DateTime? salesEndAt;
@override@JsonKey() final  int maxPerOrder;
@override@JsonKey() final  bool requiresAttendeeName;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isActive;
@override final  DateTime createdAt;

/// Create a copy of TicketTypeBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketTypeBusinessCopyWith<_TicketTypeBusiness> get copyWith => __$TicketTypeBusinessCopyWithImpl<_TicketTypeBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketTypeBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketTypeBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.reservedCount, reservedCount) || other.reservedCount == reservedCount)&&(identical(other.available, available) || other.available == available)&&(identical(other.availability, availability) || other.availability == availability)&&(identical(other.salesStartAt, salesStartAt) || other.salesStartAt == salesStartAt)&&(identical(other.salesEndAt, salesEndAt) || other.salesEndAt == salesEndAt)&&(identical(other.maxPerOrder, maxPerOrder) || other.maxPerOrder == maxPerOrder)&&(identical(other.requiresAttendeeName, requiresAttendeeName) || other.requiresAttendeeName == requiresAttendeeName)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,eventId,name,description,price,quantity,soldCount,reservedCount,available,availability,salesStartAt,salesEndAt,maxPerOrder,requiresAttendeeName,sortOrder,isActive,createdAt);

@override
String toString() {
  return 'TicketTypeBusiness(id: $id, eventId: $eventId, name: $name, description: $description, price: $price, quantity: $quantity, soldCount: $soldCount, reservedCount: $reservedCount, available: $available, availability: $availability, salesStartAt: $salesStartAt, salesEndAt: $salesEndAt, maxPerOrder: $maxPerOrder, requiresAttendeeName: $requiresAttendeeName, sortOrder: $sortOrder, isActive: $isActive, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TicketTypeBusinessCopyWith<$Res> implements $TicketTypeBusinessCopyWith<$Res> {
  factory _$TicketTypeBusinessCopyWith(_TicketTypeBusiness value, $Res Function(_TicketTypeBusiness) _then) = __$TicketTypeBusinessCopyWithImpl;
@override @useResult
$Res call({
 String id, String eventId, String name, String? description, int price, int quantity, int soldCount, int reservedCount, int available,@JsonKey(unknownEnumValue: TicketAvailability.unknown) TicketAvailability availability, DateTime? salesStartAt, DateTime? salesEndAt, int maxPerOrder, bool requiresAttendeeName, int sortOrder, bool isActive, DateTime createdAt
});




}
/// @nodoc
class __$TicketTypeBusinessCopyWithImpl<$Res>
    implements _$TicketTypeBusinessCopyWith<$Res> {
  __$TicketTypeBusinessCopyWithImpl(this._self, this._then);

  final _TicketTypeBusiness _self;
  final $Res Function(_TicketTypeBusiness) _then;

/// Create a copy of TicketTypeBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventId = null,Object? name = null,Object? description = freezed,Object? price = null,Object? quantity = null,Object? soldCount = null,Object? reservedCount = null,Object? available = null,Object? availability = null,Object? salesStartAt = freezed,Object? salesEndAt = freezed,Object? maxPerOrder = null,Object? requiresAttendeeName = null,Object? sortOrder = null,Object? isActive = null,Object? createdAt = null,}) {
  return _then(_TicketTypeBusiness(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,reservedCount: null == reservedCount ? _self.reservedCount : reservedCount // ignore: cast_nullable_to_non_nullable
as int,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as int,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as TicketAvailability,salesStartAt: freezed == salesStartAt ? _self.salesStartAt : salesStartAt // ignore: cast_nullable_to_non_nullable
as DateTime?,salesEndAt: freezed == salesEndAt ? _self.salesEndAt : salesEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,maxPerOrder: null == maxPerOrder ? _self.maxPerOrder : maxPerOrder // ignore: cast_nullable_to_non_nullable
as int,requiresAttendeeName: null == requiresAttendeeName ? _self.requiresAttendeeName : requiresAttendeeName // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TicketOrderBusiness {

@JsonKey(readValue: readSelf, includeToJson: false) TicketOrder get order; String get buyerName; String get buyerPhone; String? get buyerEmail;/// subtotal = commission + frais du prestataire + net organisateur.
 int get commissionAmount; int get paymentFeeAmount; int get netAmount;
/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketOrderBusinessCopyWith<TicketOrderBusiness> get copyWith => _$TicketOrderBusinessCopyWithImpl<TicketOrderBusiness>(this as TicketOrderBusiness, _$identity);

  /// Serializes this TicketOrderBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketOrderBusiness&&(identical(other.order, order) || other.order == order)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.buyerPhone, buyerPhone) || other.buyerPhone == buyerPhone)&&(identical(other.buyerEmail, buyerEmail) || other.buyerEmail == buyerEmail)&&(identical(other.commissionAmount, commissionAmount) || other.commissionAmount == commissionAmount)&&(identical(other.paymentFeeAmount, paymentFeeAmount) || other.paymentFeeAmount == paymentFeeAmount)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,order,buyerName,buyerPhone,buyerEmail,commissionAmount,paymentFeeAmount,netAmount);

@override
String toString() {
  return 'TicketOrderBusiness(order: $order, buyerName: $buyerName, buyerPhone: $buyerPhone, buyerEmail: $buyerEmail, commissionAmount: $commissionAmount, paymentFeeAmount: $paymentFeeAmount, netAmount: $netAmount)';
}


}

/// @nodoc
abstract mixin class $TicketOrderBusinessCopyWith<$Res>  {
  factory $TicketOrderBusinessCopyWith(TicketOrderBusiness value, $Res Function(TicketOrderBusiness) _then) = _$TicketOrderBusinessCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) TicketOrder order, String buyerName, String buyerPhone, String? buyerEmail, int commissionAmount, int paymentFeeAmount, int netAmount
});


$TicketOrderCopyWith<$Res> get order;

}
/// @nodoc
class _$TicketOrderBusinessCopyWithImpl<$Res>
    implements $TicketOrderBusinessCopyWith<$Res> {
  _$TicketOrderBusinessCopyWithImpl(this._self, this._then);

  final TicketOrderBusiness _self;
  final $Res Function(TicketOrderBusiness) _then;

/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? buyerName = null,Object? buyerPhone = null,Object? buyerEmail = freezed,Object? commissionAmount = null,Object? paymentFeeAmount = null,Object? netAmount = null,}) {
  return _then(_self.copyWith(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as TicketOrder,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,buyerPhone: null == buyerPhone ? _self.buyerPhone : buyerPhone // ignore: cast_nullable_to_non_nullable
as String,buyerEmail: freezed == buyerEmail ? _self.buyerEmail : buyerEmail // ignore: cast_nullable_to_non_nullable
as String?,commissionAmount: null == commissionAmount ? _self.commissionAmount : commissionAmount // ignore: cast_nullable_to_non_nullable
as int,paymentFeeAmount: null == paymentFeeAmount ? _self.paymentFeeAmount : paymentFeeAmount // ignore: cast_nullable_to_non_nullable
as int,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketOrderCopyWith<$Res> get order {
  
  return $TicketOrderCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// Adds pattern-matching-related methods to [TicketOrderBusiness].
extension TicketOrderBusinessPatterns on TicketOrderBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketOrderBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketOrderBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketOrderBusiness value)  $default,){
final _that = this;
switch (_that) {
case _TicketOrderBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketOrderBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _TicketOrderBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  TicketOrder order,  String buyerName,  String buyerPhone,  String? buyerEmail,  int commissionAmount,  int paymentFeeAmount,  int netAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketOrderBusiness() when $default != null:
return $default(_that.order,_that.buyerName,_that.buyerPhone,_that.buyerEmail,_that.commissionAmount,_that.paymentFeeAmount,_that.netAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  TicketOrder order,  String buyerName,  String buyerPhone,  String? buyerEmail,  int commissionAmount,  int paymentFeeAmount,  int netAmount)  $default,) {final _that = this;
switch (_that) {
case _TicketOrderBusiness():
return $default(_that.order,_that.buyerName,_that.buyerPhone,_that.buyerEmail,_that.commissionAmount,_that.paymentFeeAmount,_that.netAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  TicketOrder order,  String buyerName,  String buyerPhone,  String? buyerEmail,  int commissionAmount,  int paymentFeeAmount,  int netAmount)?  $default,) {final _that = this;
switch (_that) {
case _TicketOrderBusiness() when $default != null:
return $default(_that.order,_that.buyerName,_that.buyerPhone,_that.buyerEmail,_that.commissionAmount,_that.paymentFeeAmount,_that.netAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketOrderBusiness extends TicketOrderBusiness {
  const _TicketOrderBusiness({@JsonKey(readValue: readSelf, includeToJson: false) required this.order, required this.buyerName, required this.buyerPhone, this.buyerEmail, this.commissionAmount = 0, this.paymentFeeAmount = 0, this.netAmount = 0}): super._();
  factory _TicketOrderBusiness.fromJson(Map<String, dynamic> json) => _$TicketOrderBusinessFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  TicketOrder order;
@override final  String buyerName;
@override final  String buyerPhone;
@override final  String? buyerEmail;
/// subtotal = commission + frais du prestataire + net organisateur.
@override@JsonKey() final  int commissionAmount;
@override@JsonKey() final  int paymentFeeAmount;
@override@JsonKey() final  int netAmount;

/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketOrderBusinessCopyWith<_TicketOrderBusiness> get copyWith => __$TicketOrderBusinessCopyWithImpl<_TicketOrderBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketOrderBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketOrderBusiness&&(identical(other.order, order) || other.order == order)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.buyerPhone, buyerPhone) || other.buyerPhone == buyerPhone)&&(identical(other.buyerEmail, buyerEmail) || other.buyerEmail == buyerEmail)&&(identical(other.commissionAmount, commissionAmount) || other.commissionAmount == commissionAmount)&&(identical(other.paymentFeeAmount, paymentFeeAmount) || other.paymentFeeAmount == paymentFeeAmount)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,order,buyerName,buyerPhone,buyerEmail,commissionAmount,paymentFeeAmount,netAmount);

@override
String toString() {
  return 'TicketOrderBusiness(order: $order, buyerName: $buyerName, buyerPhone: $buyerPhone, buyerEmail: $buyerEmail, commissionAmount: $commissionAmount, paymentFeeAmount: $paymentFeeAmount, netAmount: $netAmount)';
}


}

/// @nodoc
abstract mixin class _$TicketOrderBusinessCopyWith<$Res> implements $TicketOrderBusinessCopyWith<$Res> {
  factory _$TicketOrderBusinessCopyWith(_TicketOrderBusiness value, $Res Function(_TicketOrderBusiness) _then) = __$TicketOrderBusinessCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) TicketOrder order, String buyerName, String buyerPhone, String? buyerEmail, int commissionAmount, int paymentFeeAmount, int netAmount
});


@override $TicketOrderCopyWith<$Res> get order;

}
/// @nodoc
class __$TicketOrderBusinessCopyWithImpl<$Res>
    implements _$TicketOrderBusinessCopyWith<$Res> {
  __$TicketOrderBusinessCopyWithImpl(this._self, this._then);

  final _TicketOrderBusiness _self;
  final $Res Function(_TicketOrderBusiness) _then;

/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? buyerName = null,Object? buyerPhone = null,Object? buyerEmail = freezed,Object? commissionAmount = null,Object? paymentFeeAmount = null,Object? netAmount = null,}) {
  return _then(_TicketOrderBusiness(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as TicketOrder,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,buyerPhone: null == buyerPhone ? _self.buyerPhone : buyerPhone // ignore: cast_nullable_to_non_nullable
as String,buyerEmail: freezed == buyerEmail ? _self.buyerEmail : buyerEmail // ignore: cast_nullable_to_non_nullable
as String?,commissionAmount: null == commissionAmount ? _self.commissionAmount : commissionAmount // ignore: cast_nullable_to_non_nullable
as int,paymentFeeAmount: null == paymentFeeAmount ? _self.paymentFeeAmount : paymentFeeAmount // ignore: cast_nullable_to_non_nullable
as int,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of TicketOrderBusiness
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TicketOrderCopyWith<$Res> get order {
  
  return $TicketOrderCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// @nodoc
mixin _$TicketBusiness {

 String get id; String get code;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get status; String get ticketTypeName; int get price; String? get attendeeName; String get buyerName; String get orderReference; DateTime? get usedAt; DateTime get createdAt;
/// Create a copy of TicketBusiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketBusinessCopyWith<TicketBusiness> get copyWith => _$TicketBusinessCopyWithImpl<TicketBusiness>(this as TicketBusiness, _$identity);

  /// Serializes this TicketBusiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.price, price) || other.price == price)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,status,ticketTypeName,price,attendeeName,buyerName,orderReference,usedAt,createdAt);

@override
String toString() {
  return 'TicketBusiness(id: $id, code: $code, status: $status, ticketTypeName: $ticketTypeName, price: $price, attendeeName: $attendeeName, buyerName: $buyerName, orderReference: $orderReference, usedAt: $usedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $TicketBusinessCopyWith<$Res>  {
  factory $TicketBusinessCopyWith(TicketBusiness value, $Res Function(TicketBusiness) _then) = _$TicketBusinessCopyWithImpl;
@useResult
$Res call({
 String id, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, int price, String? attendeeName, String buyerName, String orderReference, DateTime? usedAt, DateTime createdAt
});




}
/// @nodoc
class _$TicketBusinessCopyWithImpl<$Res>
    implements $TicketBusinessCopyWith<$Res> {
  _$TicketBusinessCopyWithImpl(this._self, this._then);

  final TicketBusiness _self;
  final $Res Function(TicketBusiness) _then;

/// Create a copy of TicketBusiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? price = null,Object? attendeeName = freezed,Object? buyerName = null,Object? orderReference = null,Object? usedAt = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketBusiness].
extension TicketBusinessPatterns on TicketBusiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketBusiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketBusiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketBusiness value)  $default,){
final _that = this;
switch (_that) {
case _TicketBusiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketBusiness value)?  $default,){
final _that = this;
switch (_that) {
case _TicketBusiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  String buyerName,  String orderReference,  DateTime? usedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketBusiness() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.buyerName,_that.orderReference,_that.usedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  String buyerName,  String orderReference,  DateTime? usedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TicketBusiness():
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.buyerName,_that.orderReference,_that.usedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  int price,  String? attendeeName,  String buyerName,  String orderReference,  DateTime? usedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TicketBusiness() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.ticketTypeName,_that.price,_that.attendeeName,_that.buyerName,_that.orderReference,_that.usedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketBusiness implements TicketBusiness {
  const _TicketBusiness({required this.id, required this.code, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.status, required this.ticketTypeName, required this.price, this.attendeeName, required this.buyerName, required this.orderReference, this.usedAt, required this.createdAt});
  factory _TicketBusiness.fromJson(Map<String, dynamic> json) => _$TicketBusinessFromJson(json);

@override final  String id;
@override final  String code;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus status;
@override final  String ticketTypeName;
@override final  int price;
@override final  String? attendeeName;
@override final  String buyerName;
@override final  String orderReference;
@override final  DateTime? usedAt;
@override final  DateTime createdAt;

/// Create a copy of TicketBusiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketBusinessCopyWith<_TicketBusiness> get copyWith => __$TicketBusinessCopyWithImpl<_TicketBusiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketBusinessToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketBusiness&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.price, price) || other.price == price)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,status,ticketTypeName,price,attendeeName,buyerName,orderReference,usedAt,createdAt);

@override
String toString() {
  return 'TicketBusiness(id: $id, code: $code, status: $status, ticketTypeName: $ticketTypeName, price: $price, attendeeName: $attendeeName, buyerName: $buyerName, orderReference: $orderReference, usedAt: $usedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TicketBusinessCopyWith<$Res> implements $TicketBusinessCopyWith<$Res> {
  factory _$TicketBusinessCopyWith(_TicketBusiness value, $Res Function(_TicketBusiness) _then) = __$TicketBusinessCopyWithImpl;
@override @useResult
$Res call({
 String id, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, int price, String? attendeeName, String buyerName, String orderReference, DateTime? usedAt, DateTime createdAt
});




}
/// @nodoc
class __$TicketBusinessCopyWithImpl<$Res>
    implements _$TicketBusinessCopyWith<$Res> {
  __$TicketBusinessCopyWithImpl(this._self, this._then);

  final _TicketBusiness _self;
  final $Res Function(_TicketBusiness) _then;

/// Create a copy of TicketBusiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? price = null,Object? attendeeName = freezed,Object? buyerName = null,Object? orderReference = null,Object? usedAt = freezed,Object? createdAt = null,}) {
  return _then(_TicketBusiness(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
