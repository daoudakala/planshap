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
mixin _$ScannableEvent {

 String get id; String get title; String? get coverUrl; DateTime get startsAt; DateTime get endsAt; String get venueName; String get organizerName;/// null pour un admin.
@JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) OrganizerMemberRole? get myRole; int get ticketsSold; int get entered;/// Contrôle ouvert maintenant (6 h avant le début → 2 h après la fin).
 bool get scanOpen; DateTime get scanOpensAt; DateTime get scanClosesAt;
/// Create a copy of ScannableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannableEventCopyWith<ScannableEvent> get copyWith => _$ScannableEventCopyWithImpl<ScannableEvent>(this as ScannableEvent, _$identity);

  /// Serializes this ScannableEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannableEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.entered, entered) || other.entered == entered)&&(identical(other.scanOpen, scanOpen) || other.scanOpen == scanOpen)&&(identical(other.scanOpensAt, scanOpensAt) || other.scanOpensAt == scanOpensAt)&&(identical(other.scanClosesAt, scanClosesAt) || other.scanClosesAt == scanClosesAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,coverUrl,startsAt,endsAt,venueName,organizerName,myRole,ticketsSold,entered,scanOpen,scanOpensAt,scanClosesAt);

@override
String toString() {
  return 'ScannableEvent(id: $id, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName, organizerName: $organizerName, myRole: $myRole, ticketsSold: $ticketsSold, entered: $entered, scanOpen: $scanOpen, scanOpensAt: $scanOpensAt, scanClosesAt: $scanClosesAt)';
}


}

/// @nodoc
abstract mixin class $ScannableEventCopyWith<$Res>  {
  factory $ScannableEventCopyWith(ScannableEvent value, $Res Function(ScannableEvent) _then) = _$ScannableEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName, String organizerName,@JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) OrganizerMemberRole? myRole, int ticketsSold, int entered, bool scanOpen, DateTime scanOpensAt, DateTime scanClosesAt
});




}
/// @nodoc
class _$ScannableEventCopyWithImpl<$Res>
    implements $ScannableEventCopyWith<$Res> {
  _$ScannableEventCopyWithImpl(this._self, this._then);

  final ScannableEvent _self;
  final $Res Function(ScannableEvent) _then;

/// Create a copy of ScannableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,Object? organizerName = null,Object? myRole = freezed,Object? ticketsSold = null,Object? entered = null,Object? scanOpen = null,Object? scanOpensAt = null,Object? scanClosesAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole?,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,scanOpen: null == scanOpen ? _self.scanOpen : scanOpen // ignore: cast_nullable_to_non_nullable
as bool,scanOpensAt: null == scanOpensAt ? _self.scanOpensAt : scanOpensAt // ignore: cast_nullable_to_non_nullable
as DateTime,scanClosesAt: null == scanClosesAt ? _self.scanClosesAt : scanClosesAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannableEvent].
extension ScannableEventPatterns on ScannableEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannableEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannableEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannableEvent value)  $default,){
final _that = this;
switch (_that) {
case _ScannableEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannableEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ScannableEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String organizerName, @JsonKey(unknownEnumValue: OrganizerMemberRole.unknown)  OrganizerMemberRole? myRole,  int ticketsSold,  int entered,  bool scanOpen,  DateTime scanOpensAt,  DateTime scanClosesAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannableEvent() when $default != null:
return $default(_that.id,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.organizerName,_that.myRole,_that.ticketsSold,_that.entered,_that.scanOpen,_that.scanOpensAt,_that.scanClosesAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String organizerName, @JsonKey(unknownEnumValue: OrganizerMemberRole.unknown)  OrganizerMemberRole? myRole,  int ticketsSold,  int entered,  bool scanOpen,  DateTime scanOpensAt,  DateTime scanClosesAt)  $default,) {final _that = this;
switch (_that) {
case _ScannableEvent():
return $default(_that.id,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.organizerName,_that.myRole,_that.ticketsSold,_that.entered,_that.scanOpen,_that.scanOpensAt,_that.scanClosesAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? coverUrl,  DateTime startsAt,  DateTime endsAt,  String venueName,  String organizerName, @JsonKey(unknownEnumValue: OrganizerMemberRole.unknown)  OrganizerMemberRole? myRole,  int ticketsSold,  int entered,  bool scanOpen,  DateTime scanOpensAt,  DateTime scanClosesAt)?  $default,) {final _that = this;
switch (_that) {
case _ScannableEvent() when $default != null:
return $default(_that.id,_that.title,_that.coverUrl,_that.startsAt,_that.endsAt,_that.venueName,_that.organizerName,_that.myRole,_that.ticketsSold,_that.entered,_that.scanOpen,_that.scanOpensAt,_that.scanClosesAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScannableEvent implements ScannableEvent {
  const _ScannableEvent({required this.id, required this.title, this.coverUrl, required this.startsAt, required this.endsAt, required this.venueName, required this.organizerName, @JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) this.myRole, this.ticketsSold = 0, this.entered = 0, this.scanOpen = false, required this.scanOpensAt, required this.scanClosesAt});
  factory _ScannableEvent.fromJson(Map<String, dynamic> json) => _$ScannableEventFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? coverUrl;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  String venueName;
@override final  String organizerName;
/// null pour un admin.
@override@JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) final  OrganizerMemberRole? myRole;
@override@JsonKey() final  int ticketsSold;
@override@JsonKey() final  int entered;
/// Contrôle ouvert maintenant (6 h avant le début → 2 h après la fin).
@override@JsonKey() final  bool scanOpen;
@override final  DateTime scanOpensAt;
@override final  DateTime scanClosesAt;

/// Create a copy of ScannableEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannableEventCopyWith<_ScannableEvent> get copyWith => __$ScannableEventCopyWithImpl<_ScannableEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScannableEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannableEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.venueName, venueName) || other.venueName == venueName)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.entered, entered) || other.entered == entered)&&(identical(other.scanOpen, scanOpen) || other.scanOpen == scanOpen)&&(identical(other.scanOpensAt, scanOpensAt) || other.scanOpensAt == scanOpensAt)&&(identical(other.scanClosesAt, scanClosesAt) || other.scanClosesAt == scanClosesAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,coverUrl,startsAt,endsAt,venueName,organizerName,myRole,ticketsSold,entered,scanOpen,scanOpensAt,scanClosesAt);

@override
String toString() {
  return 'ScannableEvent(id: $id, title: $title, coverUrl: $coverUrl, startsAt: $startsAt, endsAt: $endsAt, venueName: $venueName, organizerName: $organizerName, myRole: $myRole, ticketsSold: $ticketsSold, entered: $entered, scanOpen: $scanOpen, scanOpensAt: $scanOpensAt, scanClosesAt: $scanClosesAt)';
}


}

/// @nodoc
abstract mixin class _$ScannableEventCopyWith<$Res> implements $ScannableEventCopyWith<$Res> {
  factory _$ScannableEventCopyWith(_ScannableEvent value, $Res Function(_ScannableEvent) _then) = __$ScannableEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? coverUrl, DateTime startsAt, DateTime endsAt, String venueName, String organizerName,@JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) OrganizerMemberRole? myRole, int ticketsSold, int entered, bool scanOpen, DateTime scanOpensAt, DateTime scanClosesAt
});




}
/// @nodoc
class __$ScannableEventCopyWithImpl<$Res>
    implements _$ScannableEventCopyWith<$Res> {
  __$ScannableEventCopyWithImpl(this._self, this._then);

  final _ScannableEvent _self;
  final $Res Function(_ScannableEvent) _then;

/// Create a copy of ScannableEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? coverUrl = freezed,Object? startsAt = null,Object? endsAt = null,Object? venueName = null,Object? organizerName = null,Object? myRole = freezed,Object? ticketsSold = null,Object? entered = null,Object? scanOpen = null,Object? scanOpensAt = null,Object? scanClosesAt = null,}) {
  return _then(_ScannableEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,venueName: null == venueName ? _self.venueName : venueName // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as OrganizerMemberRole?,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,scanOpen: null == scanOpen ? _self.scanOpen : scanOpen // ignore: cast_nullable_to_non_nullable
as bool,scanOpensAt: null == scanOpensAt ? _self.scanOpensAt : scanOpensAt // ignore: cast_nullable_to_non_nullable
as DateTime,scanClosesAt: null == scanClosesAt ? _self.scanClosesAt : scanClosesAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ScannedTicket {

 String get code; String get ticketTypeName; String? get attendeeName; String get buyerName;
/// Create a copy of ScannedTicket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedTicketCopyWith<ScannedTicket> get copyWith => _$ScannedTicketCopyWithImpl<ScannedTicket>(this as ScannedTicket, _$identity);

  /// Serializes this ScannedTicket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedTicket&&(identical(other.code, code) || other.code == code)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,ticketTypeName,attendeeName,buyerName);

@override
String toString() {
  return 'ScannedTicket(code: $code, ticketTypeName: $ticketTypeName, attendeeName: $attendeeName, buyerName: $buyerName)';
}


}

/// @nodoc
abstract mixin class $ScannedTicketCopyWith<$Res>  {
  factory $ScannedTicketCopyWith(ScannedTicket value, $Res Function(ScannedTicket) _then) = _$ScannedTicketCopyWithImpl;
@useResult
$Res call({
 String code, String ticketTypeName, String? attendeeName, String buyerName
});




}
/// @nodoc
class _$ScannedTicketCopyWithImpl<$Res>
    implements $ScannedTicketCopyWith<$Res> {
  _$ScannedTicketCopyWithImpl(this._self, this._then);

  final ScannedTicket _self;
  final $Res Function(ScannedTicket) _then;

/// Create a copy of ScannedTicket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? ticketTypeName = null,Object? attendeeName = freezed,Object? buyerName = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedTicket].
extension ScannedTicketPatterns on ScannedTicket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedTicket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedTicket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedTicket value)  $default,){
final _that = this;
switch (_that) {
case _ScannedTicket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedTicket value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedTicket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String ticketTypeName,  String? attendeeName,  String buyerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedTicket() when $default != null:
return $default(_that.code,_that.ticketTypeName,_that.attendeeName,_that.buyerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String ticketTypeName,  String? attendeeName,  String buyerName)  $default,) {final _that = this;
switch (_that) {
case _ScannedTicket():
return $default(_that.code,_that.ticketTypeName,_that.attendeeName,_that.buyerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String ticketTypeName,  String? attendeeName,  String buyerName)?  $default,) {final _that = this;
switch (_that) {
case _ScannedTicket() when $default != null:
return $default(_that.code,_that.ticketTypeName,_that.attendeeName,_that.buyerName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScannedTicket implements ScannedTicket {
  const _ScannedTicket({required this.code, required this.ticketTypeName, this.attendeeName, required this.buyerName});
  factory _ScannedTicket.fromJson(Map<String, dynamic> json) => _$ScannedTicketFromJson(json);

@override final  String code;
@override final  String ticketTypeName;
@override final  String? attendeeName;
@override final  String buyerName;

/// Create a copy of ScannedTicket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedTicketCopyWith<_ScannedTicket> get copyWith => __$ScannedTicketCopyWithImpl<_ScannedTicket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScannedTicketToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedTicket&&(identical(other.code, code) || other.code == code)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,ticketTypeName,attendeeName,buyerName);

@override
String toString() {
  return 'ScannedTicket(code: $code, ticketTypeName: $ticketTypeName, attendeeName: $attendeeName, buyerName: $buyerName)';
}


}

/// @nodoc
abstract mixin class _$ScannedTicketCopyWith<$Res> implements $ScannedTicketCopyWith<$Res> {
  factory _$ScannedTicketCopyWith(_ScannedTicket value, $Res Function(_ScannedTicket) _then) = __$ScannedTicketCopyWithImpl;
@override @useResult
$Res call({
 String code, String ticketTypeName, String? attendeeName, String buyerName
});




}
/// @nodoc
class __$ScannedTicketCopyWithImpl<$Res>
    implements _$ScannedTicketCopyWith<$Res> {
  __$ScannedTicketCopyWithImpl(this._self, this._then);

  final _ScannedTicket _self;
  final $Res Function(_ScannedTicket) _then;

/// Create a copy of ScannedTicket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? ticketTypeName = null,Object? attendeeName = freezed,Object? buyerName = null,}) {
  return _then(_ScannedTicket(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ScanOutcome {

@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult get result; bool get granted; String get message; ScannedTicket? get ticket; DateTime? get firstUsedAt; String? get firstUsedBy; String? get firstUsedGate; DateTime get scannedAt;
/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanOutcomeCopyWith<ScanOutcome> get copyWith => _$ScanOutcomeCopyWithImpl<ScanOutcome>(this as ScanOutcome, _$identity);

  /// Serializes this ScanOutcome to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanOutcome&&(identical(other.result, result) || other.result == result)&&(identical(other.granted, granted) || other.granted == granted)&&(identical(other.message, message) || other.message == message)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.firstUsedAt, firstUsedAt) || other.firstUsedAt == firstUsedAt)&&(identical(other.firstUsedBy, firstUsedBy) || other.firstUsedBy == firstUsedBy)&&(identical(other.firstUsedGate, firstUsedGate) || other.firstUsedGate == firstUsedGate)&&(identical(other.scannedAt, scannedAt) || other.scannedAt == scannedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,granted,message,ticket,firstUsedAt,firstUsedBy,firstUsedGate,scannedAt);

@override
String toString() {
  return 'ScanOutcome(result: $result, granted: $granted, message: $message, ticket: $ticket, firstUsedAt: $firstUsedAt, firstUsedBy: $firstUsedBy, firstUsedGate: $firstUsedGate, scannedAt: $scannedAt)';
}


}

/// @nodoc
abstract mixin class $ScanOutcomeCopyWith<$Res>  {
  factory $ScanOutcomeCopyWith(ScanOutcome value, $Res Function(ScanOutcome) _then) = _$ScanOutcomeCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, bool granted, String message, ScannedTicket? ticket, DateTime? firstUsedAt, String? firstUsedBy, String? firstUsedGate, DateTime scannedAt
});


$ScannedTicketCopyWith<$Res>? get ticket;

}
/// @nodoc
class _$ScanOutcomeCopyWithImpl<$Res>
    implements $ScanOutcomeCopyWith<$Res> {
  _$ScanOutcomeCopyWithImpl(this._self, this._then);

  final ScanOutcome _self;
  final $Res Function(ScanOutcome) _then;

/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? result = null,Object? granted = null,Object? message = null,Object? ticket = freezed,Object? firstUsedAt = freezed,Object? firstUsedBy = freezed,Object? firstUsedGate = freezed,Object? scannedAt = null,}) {
  return _then(_self.copyWith(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as ScannedTicket?,firstUsedAt: freezed == firstUsedAt ? _self.firstUsedAt : firstUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,firstUsedBy: freezed == firstUsedBy ? _self.firstUsedBy : firstUsedBy // ignore: cast_nullable_to_non_nullable
as String?,firstUsedGate: freezed == firstUsedGate ? _self.firstUsedGate : firstUsedGate // ignore: cast_nullable_to_non_nullable
as String?,scannedAt: null == scannedAt ? _self.scannedAt : scannedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScannedTicketCopyWith<$Res>? get ticket {
    if (_self.ticket == null) {
    return null;
  }

  return $ScannedTicketCopyWith<$Res>(_self.ticket!, (value) {
    return _then(_self.copyWith(ticket: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScanOutcome].
extension ScanOutcomePatterns on ScanOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanOutcome value)  $default,){
final _that = this;
switch (_that) {
case _ScanOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _ScanOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool granted,  String message,  ScannedTicket? ticket,  DateTime? firstUsedAt,  String? firstUsedBy,  String? firstUsedGate,  DateTime scannedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanOutcome() when $default != null:
return $default(_that.result,_that.granted,_that.message,_that.ticket,_that.firstUsedAt,_that.firstUsedBy,_that.firstUsedGate,_that.scannedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool granted,  String message,  ScannedTicket? ticket,  DateTime? firstUsedAt,  String? firstUsedBy,  String? firstUsedGate,  DateTime scannedAt)  $default,) {final _that = this;
switch (_that) {
case _ScanOutcome():
return $default(_that.result,_that.granted,_that.message,_that.ticket,_that.firstUsedAt,_that.firstUsedBy,_that.firstUsedGate,_that.scannedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool granted,  String message,  ScannedTicket? ticket,  DateTime? firstUsedAt,  String? firstUsedBy,  String? firstUsedGate,  DateTime scannedAt)?  $default,) {final _that = this;
switch (_that) {
case _ScanOutcome() when $default != null:
return $default(_that.result,_that.granted,_that.message,_that.ticket,_that.firstUsedAt,_that.firstUsedBy,_that.firstUsedGate,_that.scannedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanOutcome implements ScanOutcome {
  const _ScanOutcome({@JsonKey(unknownEnumValue: ScanResult.unknown) required this.result, required this.granted, required this.message, this.ticket, this.firstUsedAt, this.firstUsedBy, this.firstUsedGate, required this.scannedAt});
  factory _ScanOutcome.fromJson(Map<String, dynamic> json) => _$ScanOutcomeFromJson(json);

@override@JsonKey(unknownEnumValue: ScanResult.unknown) final  ScanResult result;
@override final  bool granted;
@override final  String message;
@override final  ScannedTicket? ticket;
@override final  DateTime? firstUsedAt;
@override final  String? firstUsedBy;
@override final  String? firstUsedGate;
@override final  DateTime scannedAt;

/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanOutcomeCopyWith<_ScanOutcome> get copyWith => __$ScanOutcomeCopyWithImpl<_ScanOutcome>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanOutcomeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanOutcome&&(identical(other.result, result) || other.result == result)&&(identical(other.granted, granted) || other.granted == granted)&&(identical(other.message, message) || other.message == message)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.firstUsedAt, firstUsedAt) || other.firstUsedAt == firstUsedAt)&&(identical(other.firstUsedBy, firstUsedBy) || other.firstUsedBy == firstUsedBy)&&(identical(other.firstUsedGate, firstUsedGate) || other.firstUsedGate == firstUsedGate)&&(identical(other.scannedAt, scannedAt) || other.scannedAt == scannedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,granted,message,ticket,firstUsedAt,firstUsedBy,firstUsedGate,scannedAt);

@override
String toString() {
  return 'ScanOutcome(result: $result, granted: $granted, message: $message, ticket: $ticket, firstUsedAt: $firstUsedAt, firstUsedBy: $firstUsedBy, firstUsedGate: $firstUsedGate, scannedAt: $scannedAt)';
}


}

/// @nodoc
abstract mixin class _$ScanOutcomeCopyWith<$Res> implements $ScanOutcomeCopyWith<$Res> {
  factory _$ScanOutcomeCopyWith(_ScanOutcome value, $Res Function(_ScanOutcome) _then) = __$ScanOutcomeCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, bool granted, String message, ScannedTicket? ticket, DateTime? firstUsedAt, String? firstUsedBy, String? firstUsedGate, DateTime scannedAt
});


@override $ScannedTicketCopyWith<$Res>? get ticket;

}
/// @nodoc
class __$ScanOutcomeCopyWithImpl<$Res>
    implements _$ScanOutcomeCopyWith<$Res> {
  __$ScanOutcomeCopyWithImpl(this._self, this._then);

  final _ScanOutcome _self;
  final $Res Function(_ScanOutcome) _then;

/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? result = null,Object? granted = null,Object? message = null,Object? ticket = freezed,Object? firstUsedAt = freezed,Object? firstUsedBy = freezed,Object? firstUsedGate = freezed,Object? scannedAt = null,}) {
  return _then(_ScanOutcome(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,ticket: freezed == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as ScannedTicket?,firstUsedAt: freezed == firstUsedAt ? _self.firstUsedAt : firstUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,firstUsedBy: freezed == firstUsedBy ? _self.firstUsedBy : firstUsedBy // ignore: cast_nullable_to_non_nullable
as String?,firstUsedGate: freezed == firstUsedGate ? _self.firstUsedGate : firstUsedGate // ignore: cast_nullable_to_non_nullable
as String?,scannedAt: null == scannedAt ? _self.scannedAt : scannedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of ScanOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScannedTicketCopyWith<$Res>? get ticket {
    if (_self.ticket == null) {
    return null;
  }

  return $ScannedTicketCopyWith<$Res>(_self.ticket!, (value) {
    return _then(_self.copyWith(ticket: value));
  });
}
}


/// @nodoc
mixin _$ManifestTicket {

 String get id;/// Version du QR attendue.
 int get v; String get code;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get status; String get ticketTypeName; String? get attendeeName; DateTime? get usedAt;
/// Create a copy of ManifestTicket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestTicketCopyWith<ManifestTicket> get copyWith => _$ManifestTicketCopyWithImpl<ManifestTicket>(this as ManifestTicket, _$identity);

  /// Serializes this ManifestTicket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestTicket&&(identical(other.id, id) || other.id == id)&&(identical(other.v, v) || other.v == v)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,v,code,status,ticketTypeName,attendeeName,usedAt);

@override
String toString() {
  return 'ManifestTicket(id: $id, v: $v, code: $code, status: $status, ticketTypeName: $ticketTypeName, attendeeName: $attendeeName, usedAt: $usedAt)';
}


}

/// @nodoc
abstract mixin class $ManifestTicketCopyWith<$Res>  {
  factory $ManifestTicketCopyWith(ManifestTicket value, $Res Function(ManifestTicket) _then) = _$ManifestTicketCopyWithImpl;
@useResult
$Res call({
 String id, int v, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, String? attendeeName, DateTime? usedAt
});




}
/// @nodoc
class _$ManifestTicketCopyWithImpl<$Res>
    implements $ManifestTicketCopyWith<$Res> {
  _$ManifestTicketCopyWithImpl(this._self, this._then);

  final ManifestTicket _self;
  final $Res Function(ManifestTicket) _then;

/// Create a copy of ManifestTicket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? v = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? attendeeName = freezed,Object? usedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ManifestTicket].
extension ManifestTicketPatterns on ManifestTicket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManifestTicket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManifestTicket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManifestTicket value)  $default,){
final _that = this;
switch (_that) {
case _ManifestTicket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManifestTicket value)?  $default,){
final _that = this;
switch (_that) {
case _ManifestTicket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int v,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  String? attendeeName,  DateTime? usedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManifestTicket() when $default != null:
return $default(_that.id,_that.v,_that.code,_that.status,_that.ticketTypeName,_that.attendeeName,_that.usedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int v,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  String? attendeeName,  DateTime? usedAt)  $default,) {final _that = this;
switch (_that) {
case _ManifestTicket():
return $default(_that.id,_that.v,_that.code,_that.status,_that.ticketTypeName,_that.attendeeName,_that.usedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int v,  String code, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  String ticketTypeName,  String? attendeeName,  DateTime? usedAt)?  $default,) {final _that = this;
switch (_that) {
case _ManifestTicket() when $default != null:
return $default(_that.id,_that.v,_that.code,_that.status,_that.ticketTypeName,_that.attendeeName,_that.usedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManifestTicket implements ManifestTicket {
  const _ManifestTicket({required this.id, required this.v, required this.code, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.status, required this.ticketTypeName, this.attendeeName, this.usedAt});
  factory _ManifestTicket.fromJson(Map<String, dynamic> json) => _$ManifestTicketFromJson(json);

@override final  String id;
/// Version du QR attendue.
@override final  int v;
@override final  String code;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus status;
@override final  String ticketTypeName;
@override final  String? attendeeName;
@override final  DateTime? usedAt;

/// Create a copy of ManifestTicket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManifestTicketCopyWith<_ManifestTicket> get copyWith => __$ManifestTicketCopyWithImpl<_ManifestTicket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManifestTicketToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManifestTicket&&(identical(other.id, id) || other.id == id)&&(identical(other.v, v) || other.v == v)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.attendeeName, attendeeName) || other.attendeeName == attendeeName)&&(identical(other.usedAt, usedAt) || other.usedAt == usedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,v,code,status,ticketTypeName,attendeeName,usedAt);

@override
String toString() {
  return 'ManifestTicket(id: $id, v: $v, code: $code, status: $status, ticketTypeName: $ticketTypeName, attendeeName: $attendeeName, usedAt: $usedAt)';
}


}

/// @nodoc
abstract mixin class _$ManifestTicketCopyWith<$Res> implements $ManifestTicketCopyWith<$Res> {
  factory _$ManifestTicketCopyWith(_ManifestTicket value, $Res Function(_ManifestTicket) _then) = __$ManifestTicketCopyWithImpl;
@override @useResult
$Res call({
 String id, int v, String code,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, String ticketTypeName, String? attendeeName, DateTime? usedAt
});




}
/// @nodoc
class __$ManifestTicketCopyWithImpl<$Res>
    implements _$ManifestTicketCopyWith<$Res> {
  __$ManifestTicketCopyWithImpl(this._self, this._then);

  final _ManifestTicket _self;
  final $Res Function(_ManifestTicket) _then;

/// Create a copy of ManifestTicket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? v = null,Object? code = null,Object? status = null,Object? ticketTypeName = null,Object? attendeeName = freezed,Object? usedAt = freezed,}) {
  return _then(_ManifestTicket(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,attendeeName: freezed == attendeeName ? _self.attendeeName : attendeeName // ignore: cast_nullable_to_non_nullable
as String?,usedAt: freezed == usedAt ? _self.usedAt : usedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ScanManifest {

 String get eventId; String get eventTitle; DateTime get generatedAt;/// Clé publique Ed25519 (base64 standard) pour vérifier les QR hors-ligne.
 String get publicKey; DateTime get scanOpensAt; DateTime get scanClosesAt; List<ManifestTicket> get tickets;
/// Create a copy of ScanManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanManifestCopyWith<ScanManifest> get copyWith => _$ScanManifestCopyWithImpl<ScanManifest>(this as ScanManifest, _$identity);

  /// Serializes this ScanManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanManifest&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.publicKey, publicKey) || other.publicKey == publicKey)&&(identical(other.scanOpensAt, scanOpensAt) || other.scanOpensAt == scanOpensAt)&&(identical(other.scanClosesAt, scanClosesAt) || other.scanClosesAt == scanClosesAt)&&const DeepCollectionEquality().equals(other.tickets, tickets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,eventTitle,generatedAt,publicKey,scanOpensAt,scanClosesAt,const DeepCollectionEquality().hash(tickets));

@override
String toString() {
  return 'ScanManifest(eventId: $eventId, eventTitle: $eventTitle, generatedAt: $generatedAt, publicKey: $publicKey, scanOpensAt: $scanOpensAt, scanClosesAt: $scanClosesAt, tickets: $tickets)';
}


}

/// @nodoc
abstract mixin class $ScanManifestCopyWith<$Res>  {
  factory $ScanManifestCopyWith(ScanManifest value, $Res Function(ScanManifest) _then) = _$ScanManifestCopyWithImpl;
@useResult
$Res call({
 String eventId, String eventTitle, DateTime generatedAt, String publicKey, DateTime scanOpensAt, DateTime scanClosesAt, List<ManifestTicket> tickets
});




}
/// @nodoc
class _$ScanManifestCopyWithImpl<$Res>
    implements $ScanManifestCopyWith<$Res> {
  _$ScanManifestCopyWithImpl(this._self, this._then);

  final ScanManifest _self;
  final $Res Function(ScanManifest) _then;

/// Create a copy of ScanManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? eventTitle = null,Object? generatedAt = null,Object? publicKey = null,Object? scanOpensAt = null,Object? scanClosesAt = null,Object? tickets = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,eventTitle: null == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,publicKey: null == publicKey ? _self.publicKey : publicKey // ignore: cast_nullable_to_non_nullable
as String,scanOpensAt: null == scanOpensAt ? _self.scanOpensAt : scanOpensAt // ignore: cast_nullable_to_non_nullable
as DateTime,scanClosesAt: null == scanClosesAt ? _self.scanClosesAt : scanClosesAt // ignore: cast_nullable_to_non_nullable
as DateTime,tickets: null == tickets ? _self.tickets : tickets // ignore: cast_nullable_to_non_nullable
as List<ManifestTicket>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanManifest].
extension ScanManifestPatterns on ScanManifest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanManifest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanManifest value)  $default,){
final _that = this;
switch (_that) {
case _ScanManifest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanManifest value)?  $default,){
final _that = this;
switch (_that) {
case _ScanManifest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String eventTitle,  DateTime generatedAt,  String publicKey,  DateTime scanOpensAt,  DateTime scanClosesAt,  List<ManifestTicket> tickets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanManifest() when $default != null:
return $default(_that.eventId,_that.eventTitle,_that.generatedAt,_that.publicKey,_that.scanOpensAt,_that.scanClosesAt,_that.tickets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String eventTitle,  DateTime generatedAt,  String publicKey,  DateTime scanOpensAt,  DateTime scanClosesAt,  List<ManifestTicket> tickets)  $default,) {final _that = this;
switch (_that) {
case _ScanManifest():
return $default(_that.eventId,_that.eventTitle,_that.generatedAt,_that.publicKey,_that.scanOpensAt,_that.scanClosesAt,_that.tickets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String eventTitle,  DateTime generatedAt,  String publicKey,  DateTime scanOpensAt,  DateTime scanClosesAt,  List<ManifestTicket> tickets)?  $default,) {final _that = this;
switch (_that) {
case _ScanManifest() when $default != null:
return $default(_that.eventId,_that.eventTitle,_that.generatedAt,_that.publicKey,_that.scanOpensAt,_that.scanClosesAt,_that.tickets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanManifest implements ScanManifest {
  const _ScanManifest({required this.eventId, required this.eventTitle, required this.generatedAt, required this.publicKey, required this.scanOpensAt, required this.scanClosesAt, final  List<ManifestTicket> tickets = const <ManifestTicket>[]}): _tickets = tickets;
  factory _ScanManifest.fromJson(Map<String, dynamic> json) => _$ScanManifestFromJson(json);

@override final  String eventId;
@override final  String eventTitle;
@override final  DateTime generatedAt;
/// Clé publique Ed25519 (base64 standard) pour vérifier les QR hors-ligne.
@override final  String publicKey;
@override final  DateTime scanOpensAt;
@override final  DateTime scanClosesAt;
 final  List<ManifestTicket> _tickets;
@override@JsonKey() List<ManifestTicket> get tickets {
  if (_tickets is EqualUnmodifiableListView) return _tickets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tickets);
}


/// Create a copy of ScanManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanManifestCopyWith<_ScanManifest> get copyWith => __$ScanManifestCopyWithImpl<_ScanManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanManifestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanManifest&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.publicKey, publicKey) || other.publicKey == publicKey)&&(identical(other.scanOpensAt, scanOpensAt) || other.scanOpensAt == scanOpensAt)&&(identical(other.scanClosesAt, scanClosesAt) || other.scanClosesAt == scanClosesAt)&&const DeepCollectionEquality().equals(other._tickets, _tickets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,eventTitle,generatedAt,publicKey,scanOpensAt,scanClosesAt,const DeepCollectionEquality().hash(_tickets));

@override
String toString() {
  return 'ScanManifest(eventId: $eventId, eventTitle: $eventTitle, generatedAt: $generatedAt, publicKey: $publicKey, scanOpensAt: $scanOpensAt, scanClosesAt: $scanClosesAt, tickets: $tickets)';
}


}

/// @nodoc
abstract mixin class _$ScanManifestCopyWith<$Res> implements $ScanManifestCopyWith<$Res> {
  factory _$ScanManifestCopyWith(_ScanManifest value, $Res Function(_ScanManifest) _then) = __$ScanManifestCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String eventTitle, DateTime generatedAt, String publicKey, DateTime scanOpensAt, DateTime scanClosesAt, List<ManifestTicket> tickets
});




}
/// @nodoc
class __$ScanManifestCopyWithImpl<$Res>
    implements _$ScanManifestCopyWith<$Res> {
  __$ScanManifestCopyWithImpl(this._self, this._then);

  final _ScanManifest _self;
  final $Res Function(_ScanManifest) _then;

/// Create a copy of ScanManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? eventTitle = null,Object? generatedAt = null,Object? publicKey = null,Object? scanOpensAt = null,Object? scanClosesAt = null,Object? tickets = null,}) {
  return _then(_ScanManifest(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,eventTitle: null == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,publicKey: null == publicKey ? _self.publicKey : publicKey // ignore: cast_nullable_to_non_nullable
as String,scanOpensAt: null == scanOpensAt ? _self.scanOpensAt : scanOpensAt // ignore: cast_nullable_to_non_nullable
as DateTime,scanClosesAt: null == scanClosesAt ? _self.scanClosesAt : scanClosesAt // ignore: cast_nullable_to_non_nullable
as DateTime,tickets: null == tickets ? _self._tickets : tickets // ignore: cast_nullable_to_non_nullable
as List<ManifestTicket>,
  ));
}


}


/// @nodoc
mixin _$SyncItem {

 String get clientScanId;@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult get result;/// Accordé hors-ligne alors que le billet était déjà utilisé ailleurs.
 bool get conflict; String get message;
/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncItemCopyWith<SyncItem> get copyWith => _$SyncItemCopyWithImpl<SyncItem>(this as SyncItem, _$identity);

  /// Serializes this SyncItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncItem&&(identical(other.clientScanId, clientScanId) || other.clientScanId == clientScanId)&&(identical(other.result, result) || other.result == result)&&(identical(other.conflict, conflict) || other.conflict == conflict)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientScanId,result,conflict,message);

@override
String toString() {
  return 'SyncItem(clientScanId: $clientScanId, result: $result, conflict: $conflict, message: $message)';
}


}

/// @nodoc
abstract mixin class $SyncItemCopyWith<$Res>  {
  factory $SyncItemCopyWith(SyncItem value, $Res Function(SyncItem) _then) = _$SyncItemCopyWithImpl;
@useResult
$Res call({
 String clientScanId,@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, bool conflict, String message
});




}
/// @nodoc
class _$SyncItemCopyWithImpl<$Res>
    implements $SyncItemCopyWith<$Res> {
  _$SyncItemCopyWithImpl(this._self, this._then);

  final SyncItem _self;
  final $Res Function(SyncItem) _then;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientScanId = null,Object? result = null,Object? conflict = null,Object? message = null,}) {
  return _then(_self.copyWith(
clientScanId: null == clientScanId ? _self.clientScanId : clientScanId // ignore: cast_nullable_to_non_nullable
as String,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,conflict: null == conflict ? _self.conflict : conflict // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncItem].
extension SyncItemPatterns on SyncItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncItem value)  $default,){
final _that = this;
switch (_that) {
case _SyncItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncItem value)?  $default,){
final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientScanId, @JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool conflict,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
return $default(_that.clientScanId,_that.result,_that.conflict,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientScanId, @JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool conflict,  String message)  $default,) {final _that = this;
switch (_that) {
case _SyncItem():
return $default(_that.clientScanId,_that.result,_that.conflict,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientScanId, @JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  bool conflict,  String message)?  $default,) {final _that = this;
switch (_that) {
case _SyncItem() when $default != null:
return $default(_that.clientScanId,_that.result,_that.conflict,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncItem implements SyncItem {
  const _SyncItem({required this.clientScanId, @JsonKey(unknownEnumValue: ScanResult.unknown) required this.result, this.conflict = false, required this.message});
  factory _SyncItem.fromJson(Map<String, dynamic> json) => _$SyncItemFromJson(json);

@override final  String clientScanId;
@override@JsonKey(unknownEnumValue: ScanResult.unknown) final  ScanResult result;
/// Accordé hors-ligne alors que le billet était déjà utilisé ailleurs.
@override@JsonKey() final  bool conflict;
@override final  String message;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncItemCopyWith<_SyncItem> get copyWith => __$SyncItemCopyWithImpl<_SyncItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncItem&&(identical(other.clientScanId, clientScanId) || other.clientScanId == clientScanId)&&(identical(other.result, result) || other.result == result)&&(identical(other.conflict, conflict) || other.conflict == conflict)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientScanId,result,conflict,message);

@override
String toString() {
  return 'SyncItem(clientScanId: $clientScanId, result: $result, conflict: $conflict, message: $message)';
}


}

/// @nodoc
abstract mixin class _$SyncItemCopyWith<$Res> implements $SyncItemCopyWith<$Res> {
  factory _$SyncItemCopyWith(_SyncItem value, $Res Function(_SyncItem) _then) = __$SyncItemCopyWithImpl;
@override @useResult
$Res call({
 String clientScanId,@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, bool conflict, String message
});




}
/// @nodoc
class __$SyncItemCopyWithImpl<$Res>
    implements _$SyncItemCopyWith<$Res> {
  __$SyncItemCopyWithImpl(this._self, this._then);

  final _SyncItem _self;
  final $Res Function(_SyncItem) _then;

/// Create a copy of SyncItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientScanId = null,Object? result = null,Object? conflict = null,Object? message = null,}) {
  return _then(_SyncItem(
clientScanId: null == clientScanId ? _self.clientScanId : clientScanId // ignore: cast_nullable_to_non_nullable
as String,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,conflict: null == conflict ? _self.conflict : conflict // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SyncReport {

 int get processed; int get granted; int get conflicts; int get alreadySynced; List<SyncItem> get items;
/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncReportCopyWith<SyncReport> get copyWith => _$SyncReportCopyWithImpl<SyncReport>(this as SyncReport, _$identity);

  /// Serializes this SyncReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncReport&&(identical(other.processed, processed) || other.processed == processed)&&(identical(other.granted, granted) || other.granted == granted)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.alreadySynced, alreadySynced) || other.alreadySynced == alreadySynced)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,processed,granted,conflicts,alreadySynced,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'SyncReport(processed: $processed, granted: $granted, conflicts: $conflicts, alreadySynced: $alreadySynced, items: $items)';
}


}

/// @nodoc
abstract mixin class $SyncReportCopyWith<$Res>  {
  factory $SyncReportCopyWith(SyncReport value, $Res Function(SyncReport) _then) = _$SyncReportCopyWithImpl;
@useResult
$Res call({
 int processed, int granted, int conflicts, int alreadySynced, List<SyncItem> items
});




}
/// @nodoc
class _$SyncReportCopyWithImpl<$Res>
    implements $SyncReportCopyWith<$Res> {
  _$SyncReportCopyWithImpl(this._self, this._then);

  final SyncReport _self;
  final $Res Function(SyncReport) _then;

/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? processed = null,Object? granted = null,Object? conflicts = null,Object? alreadySynced = null,Object? items = null,}) {
  return _then(_self.copyWith(
processed: null == processed ? _self.processed : processed // ignore: cast_nullable_to_non_nullable
as int,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,alreadySynced: null == alreadySynced ? _self.alreadySynced : alreadySynced // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SyncItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncReport].
extension SyncReportPatterns on SyncReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncReport value)  $default,){
final _that = this;
switch (_that) {
case _SyncReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncReport value)?  $default,){
final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int processed,  int granted,  int conflicts,  int alreadySynced,  List<SyncItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.processed,_that.granted,_that.conflicts,_that.alreadySynced,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int processed,  int granted,  int conflicts,  int alreadySynced,  List<SyncItem> items)  $default,) {final _that = this;
switch (_that) {
case _SyncReport():
return $default(_that.processed,_that.granted,_that.conflicts,_that.alreadySynced,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int processed,  int granted,  int conflicts,  int alreadySynced,  List<SyncItem> items)?  $default,) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.processed,_that.granted,_that.conflicts,_that.alreadySynced,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncReport implements SyncReport {
  const _SyncReport({this.processed = 0, this.granted = 0, this.conflicts = 0, this.alreadySynced = 0, final  List<SyncItem> items = const <SyncItem>[]}): _items = items;
  factory _SyncReport.fromJson(Map<String, dynamic> json) => _$SyncReportFromJson(json);

@override@JsonKey() final  int processed;
@override@JsonKey() final  int granted;
@override@JsonKey() final  int conflicts;
@override@JsonKey() final  int alreadySynced;
 final  List<SyncItem> _items;
@override@JsonKey() List<SyncItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncReportCopyWith<_SyncReport> get copyWith => __$SyncReportCopyWithImpl<_SyncReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncReportToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncReport&&(identical(other.processed, processed) || other.processed == processed)&&(identical(other.granted, granted) || other.granted == granted)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.alreadySynced, alreadySynced) || other.alreadySynced == alreadySynced)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,processed,granted,conflicts,alreadySynced,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'SyncReport(processed: $processed, granted: $granted, conflicts: $conflicts, alreadySynced: $alreadySynced, items: $items)';
}


}

/// @nodoc
abstract mixin class _$SyncReportCopyWith<$Res> implements $SyncReportCopyWith<$Res> {
  factory _$SyncReportCopyWith(_SyncReport value, $Res Function(_SyncReport) _then) = __$SyncReportCopyWithImpl;
@override @useResult
$Res call({
 int processed, int granted, int conflicts, int alreadySynced, List<SyncItem> items
});




}
/// @nodoc
class __$SyncReportCopyWithImpl<$Res>
    implements _$SyncReportCopyWith<$Res> {
  __$SyncReportCopyWithImpl(this._self, this._then);

  final _SyncReport _self;
  final $Res Function(_SyncReport) _then;

/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? processed = null,Object? granted = null,Object? conflicts = null,Object? alreadySynced = null,Object? items = null,}) {
  return _then(_SyncReport(
processed: null == processed ? _self.processed : processed // ignore: cast_nullable_to_non_nullable
as int,granted: null == granted ? _self.granted : granted // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,alreadySynced: null == alreadySynced ? _self.alreadySynced : alreadySynced // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SyncItem>,
  ));
}


}


/// @nodoc
mixin _$TicketTypeEntryStats {

 String get ticketTypeName; int get sold; int get entered;
/// Create a copy of TicketTypeEntryStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketTypeEntryStatsCopyWith<TicketTypeEntryStats> get copyWith => _$TicketTypeEntryStatsCopyWithImpl<TicketTypeEntryStats>(this as TicketTypeEntryStats, _$identity);

  /// Serializes this TicketTypeEntryStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketTypeEntryStats&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.entered, entered) || other.entered == entered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeName,sold,entered);

@override
String toString() {
  return 'TicketTypeEntryStats(ticketTypeName: $ticketTypeName, sold: $sold, entered: $entered)';
}


}

/// @nodoc
abstract mixin class $TicketTypeEntryStatsCopyWith<$Res>  {
  factory $TicketTypeEntryStatsCopyWith(TicketTypeEntryStats value, $Res Function(TicketTypeEntryStats) _then) = _$TicketTypeEntryStatsCopyWithImpl;
@useResult
$Res call({
 String ticketTypeName, int sold, int entered
});




}
/// @nodoc
class _$TicketTypeEntryStatsCopyWithImpl<$Res>
    implements $TicketTypeEntryStatsCopyWith<$Res> {
  _$TicketTypeEntryStatsCopyWithImpl(this._self, this._then);

  final TicketTypeEntryStats _self;
  final $Res Function(TicketTypeEntryStats) _then;

/// Create a copy of TicketTypeEntryStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ticketTypeName = null,Object? sold = null,Object? entered = null,}) {
  return _then(_self.copyWith(
ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketTypeEntryStats].
extension TicketTypeEntryStatsPatterns on TicketTypeEntryStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketTypeEntryStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketTypeEntryStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketTypeEntryStats value)  $default,){
final _that = this;
switch (_that) {
case _TicketTypeEntryStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketTypeEntryStats value)?  $default,){
final _that = this;
switch (_that) {
case _TicketTypeEntryStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ticketTypeName,  int sold,  int entered)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketTypeEntryStats() when $default != null:
return $default(_that.ticketTypeName,_that.sold,_that.entered);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ticketTypeName,  int sold,  int entered)  $default,) {final _that = this;
switch (_that) {
case _TicketTypeEntryStats():
return $default(_that.ticketTypeName,_that.sold,_that.entered);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ticketTypeName,  int sold,  int entered)?  $default,) {final _that = this;
switch (_that) {
case _TicketTypeEntryStats() when $default != null:
return $default(_that.ticketTypeName,_that.sold,_that.entered);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketTypeEntryStats implements TicketTypeEntryStats {
  const _TicketTypeEntryStats({required this.ticketTypeName, this.sold = 0, this.entered = 0});
  factory _TicketTypeEntryStats.fromJson(Map<String, dynamic> json) => _$TicketTypeEntryStatsFromJson(json);

@override final  String ticketTypeName;
@override@JsonKey() final  int sold;
@override@JsonKey() final  int entered;

/// Create a copy of TicketTypeEntryStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketTypeEntryStatsCopyWith<_TicketTypeEntryStats> get copyWith => __$TicketTypeEntryStatsCopyWithImpl<_TicketTypeEntryStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketTypeEntryStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketTypeEntryStats&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.entered, entered) || other.entered == entered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeName,sold,entered);

@override
String toString() {
  return 'TicketTypeEntryStats(ticketTypeName: $ticketTypeName, sold: $sold, entered: $entered)';
}


}

/// @nodoc
abstract mixin class _$TicketTypeEntryStatsCopyWith<$Res> implements $TicketTypeEntryStatsCopyWith<$Res> {
  factory _$TicketTypeEntryStatsCopyWith(_TicketTypeEntryStats value, $Res Function(_TicketTypeEntryStats) _then) = __$TicketTypeEntryStatsCopyWithImpl;
@override @useResult
$Res call({
 String ticketTypeName, int sold, int entered
});




}
/// @nodoc
class __$TicketTypeEntryStatsCopyWithImpl<$Res>
    implements _$TicketTypeEntryStatsCopyWith<$Res> {
  __$TicketTypeEntryStatsCopyWithImpl(this._self, this._then);

  final _TicketTypeEntryStats _self;
  final $Res Function(_TicketTypeEntryStats) _then;

/// Create a copy of TicketTypeEntryStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ticketTypeName = null,Object? sold = null,Object? entered = null,}) {
  return _then(_TicketTypeEntryStats(
ticketTypeName: null == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RecentScan {

@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult get result; String? get code; String? get ticketTypeName; String get controllerName; String? get gate; DateTime get scannedAt; bool get isOffline; bool get isConflict;
/// Create a copy of RecentScan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentScanCopyWith<RecentScan> get copyWith => _$RecentScanCopyWithImpl<RecentScan>(this as RecentScan, _$identity);

  /// Serializes this RecentScan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentScan&&(identical(other.result, result) || other.result == result)&&(identical(other.code, code) || other.code == code)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.controllerName, controllerName) || other.controllerName == controllerName)&&(identical(other.gate, gate) || other.gate == gate)&&(identical(other.scannedAt, scannedAt) || other.scannedAt == scannedAt)&&(identical(other.isOffline, isOffline) || other.isOffline == isOffline)&&(identical(other.isConflict, isConflict) || other.isConflict == isConflict));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,code,ticketTypeName,controllerName,gate,scannedAt,isOffline,isConflict);

@override
String toString() {
  return 'RecentScan(result: $result, code: $code, ticketTypeName: $ticketTypeName, controllerName: $controllerName, gate: $gate, scannedAt: $scannedAt, isOffline: $isOffline, isConflict: $isConflict)';
}


}

/// @nodoc
abstract mixin class $RecentScanCopyWith<$Res>  {
  factory $RecentScanCopyWith(RecentScan value, $Res Function(RecentScan) _then) = _$RecentScanCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, String? code, String? ticketTypeName, String controllerName, String? gate, DateTime scannedAt, bool isOffline, bool isConflict
});




}
/// @nodoc
class _$RecentScanCopyWithImpl<$Res>
    implements $RecentScanCopyWith<$Res> {
  _$RecentScanCopyWithImpl(this._self, this._then);

  final RecentScan _self;
  final $Res Function(RecentScan) _then;

/// Create a copy of RecentScan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? result = null,Object? code = freezed,Object? ticketTypeName = freezed,Object? controllerName = null,Object? gate = freezed,Object? scannedAt = null,Object? isOffline = null,Object? isConflict = null,}) {
  return _then(_self.copyWith(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,ticketTypeName: freezed == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String?,controllerName: null == controllerName ? _self.controllerName : controllerName // ignore: cast_nullable_to_non_nullable
as String,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as String?,scannedAt: null == scannedAt ? _self.scannedAt : scannedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,isConflict: null == isConflict ? _self.isConflict : isConflict // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RecentScan].
extension RecentScanPatterns on RecentScan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecentScan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecentScan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecentScan value)  $default,){
final _that = this;
switch (_that) {
case _RecentScan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecentScan value)?  $default,){
final _that = this;
switch (_that) {
case _RecentScan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  String? code,  String? ticketTypeName,  String controllerName,  String? gate,  DateTime scannedAt,  bool isOffline,  bool isConflict)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentScan() when $default != null:
return $default(_that.result,_that.code,_that.ticketTypeName,_that.controllerName,_that.gate,_that.scannedAt,_that.isOffline,_that.isConflict);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  String? code,  String? ticketTypeName,  String controllerName,  String? gate,  DateTime scannedAt,  bool isOffline,  bool isConflict)  $default,) {final _that = this;
switch (_that) {
case _RecentScan():
return $default(_that.result,_that.code,_that.ticketTypeName,_that.controllerName,_that.gate,_that.scannedAt,_that.isOffline,_that.isConflict);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ScanResult.unknown)  ScanResult result,  String? code,  String? ticketTypeName,  String controllerName,  String? gate,  DateTime scannedAt,  bool isOffline,  bool isConflict)?  $default,) {final _that = this;
switch (_that) {
case _RecentScan() when $default != null:
return $default(_that.result,_that.code,_that.ticketTypeName,_that.controllerName,_that.gate,_that.scannedAt,_that.isOffline,_that.isConflict);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecentScan implements RecentScan {
  const _RecentScan({@JsonKey(unknownEnumValue: ScanResult.unknown) required this.result, this.code, this.ticketTypeName, required this.controllerName, this.gate, required this.scannedAt, this.isOffline = false, this.isConflict = false});
  factory _RecentScan.fromJson(Map<String, dynamic> json) => _$RecentScanFromJson(json);

@override@JsonKey(unknownEnumValue: ScanResult.unknown) final  ScanResult result;
@override final  String? code;
@override final  String? ticketTypeName;
@override final  String controllerName;
@override final  String? gate;
@override final  DateTime scannedAt;
@override@JsonKey() final  bool isOffline;
@override@JsonKey() final  bool isConflict;

/// Create a copy of RecentScan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentScanCopyWith<_RecentScan> get copyWith => __$RecentScanCopyWithImpl<_RecentScan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecentScanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentScan&&(identical(other.result, result) || other.result == result)&&(identical(other.code, code) || other.code == code)&&(identical(other.ticketTypeName, ticketTypeName) || other.ticketTypeName == ticketTypeName)&&(identical(other.controllerName, controllerName) || other.controllerName == controllerName)&&(identical(other.gate, gate) || other.gate == gate)&&(identical(other.scannedAt, scannedAt) || other.scannedAt == scannedAt)&&(identical(other.isOffline, isOffline) || other.isOffline == isOffline)&&(identical(other.isConflict, isConflict) || other.isConflict == isConflict));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,code,ticketTypeName,controllerName,gate,scannedAt,isOffline,isConflict);

@override
String toString() {
  return 'RecentScan(result: $result, code: $code, ticketTypeName: $ticketTypeName, controllerName: $controllerName, gate: $gate, scannedAt: $scannedAt, isOffline: $isOffline, isConflict: $isConflict)';
}


}

/// @nodoc
abstract mixin class _$RecentScanCopyWith<$Res> implements $RecentScanCopyWith<$Res> {
  factory _$RecentScanCopyWith(_RecentScan value, $Res Function(_RecentScan) _then) = __$RecentScanCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ScanResult.unknown) ScanResult result, String? code, String? ticketTypeName, String controllerName, String? gate, DateTime scannedAt, bool isOffline, bool isConflict
});




}
/// @nodoc
class __$RecentScanCopyWithImpl<$Res>
    implements _$RecentScanCopyWith<$Res> {
  __$RecentScanCopyWithImpl(this._self, this._then);

  final _RecentScan _self;
  final $Res Function(_RecentScan) _then;

/// Create a copy of RecentScan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? result = null,Object? code = freezed,Object? ticketTypeName = freezed,Object? controllerName = null,Object? gate = freezed,Object? scannedAt = null,Object? isOffline = null,Object? isConflict = null,}) {
  return _then(_RecentScan(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ScanResult,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,ticketTypeName: freezed == ticketTypeName ? _self.ticketTypeName : ticketTypeName // ignore: cast_nullable_to_non_nullable
as String?,controllerName: null == controllerName ? _self.controllerName : controllerName // ignore: cast_nullable_to_non_nullable
as String,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as String?,scannedAt: null == scannedAt ? _self.scannedAt : scannedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isOffline: null == isOffline ? _self.isOffline : isOffline // ignore: cast_nullable_to_non_nullable
as bool,isConflict: null == isConflict ? _self.isConflict : isConflict // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ScanStats {

 String get eventId; int get sold; int get entered; int get remaining; int get refusedScans; int get conflicts; List<TicketTypeEntryStats> get byTicketType; List<RecentScan> get recent;
/// Create a copy of ScanStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanStatsCopyWith<ScanStats> get copyWith => _$ScanStatsCopyWithImpl<ScanStats>(this as ScanStats, _$identity);

  /// Serializes this ScanStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanStats&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.entered, entered) || other.entered == entered)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.refusedScans, refusedScans) || other.refusedScans == refusedScans)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&const DeepCollectionEquality().equals(other.byTicketType, byTicketType)&&const DeepCollectionEquality().equals(other.recent, recent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,sold,entered,remaining,refusedScans,conflicts,const DeepCollectionEquality().hash(byTicketType),const DeepCollectionEquality().hash(recent));

@override
String toString() {
  return 'ScanStats(eventId: $eventId, sold: $sold, entered: $entered, remaining: $remaining, refusedScans: $refusedScans, conflicts: $conflicts, byTicketType: $byTicketType, recent: $recent)';
}


}

/// @nodoc
abstract mixin class $ScanStatsCopyWith<$Res>  {
  factory $ScanStatsCopyWith(ScanStats value, $Res Function(ScanStats) _then) = _$ScanStatsCopyWithImpl;
@useResult
$Res call({
 String eventId, int sold, int entered, int remaining, int refusedScans, int conflicts, List<TicketTypeEntryStats> byTicketType, List<RecentScan> recent
});




}
/// @nodoc
class _$ScanStatsCopyWithImpl<$Res>
    implements $ScanStatsCopyWith<$Res> {
  _$ScanStatsCopyWithImpl(this._self, this._then);

  final ScanStats _self;
  final $Res Function(ScanStats) _then;

/// Create a copy of ScanStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? sold = null,Object? entered = null,Object? remaining = null,Object? refusedScans = null,Object? conflicts = null,Object? byTicketType = null,Object? recent = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,refusedScans: null == refusedScans ? _self.refusedScans : refusedScans // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,byTicketType: null == byTicketType ? _self.byTicketType : byTicketType // ignore: cast_nullable_to_non_nullable
as List<TicketTypeEntryStats>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<RecentScan>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanStats].
extension ScanStatsPatterns on ScanStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanStats value)  $default,){
final _that = this;
switch (_that) {
case _ScanStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanStats value)?  $default,){
final _that = this;
switch (_that) {
case _ScanStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  int sold,  int entered,  int remaining,  int refusedScans,  int conflicts,  List<TicketTypeEntryStats> byTicketType,  List<RecentScan> recent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanStats() when $default != null:
return $default(_that.eventId,_that.sold,_that.entered,_that.remaining,_that.refusedScans,_that.conflicts,_that.byTicketType,_that.recent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  int sold,  int entered,  int remaining,  int refusedScans,  int conflicts,  List<TicketTypeEntryStats> byTicketType,  List<RecentScan> recent)  $default,) {final _that = this;
switch (_that) {
case _ScanStats():
return $default(_that.eventId,_that.sold,_that.entered,_that.remaining,_that.refusedScans,_that.conflicts,_that.byTicketType,_that.recent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  int sold,  int entered,  int remaining,  int refusedScans,  int conflicts,  List<TicketTypeEntryStats> byTicketType,  List<RecentScan> recent)?  $default,) {final _that = this;
switch (_that) {
case _ScanStats() when $default != null:
return $default(_that.eventId,_that.sold,_that.entered,_that.remaining,_that.refusedScans,_that.conflicts,_that.byTicketType,_that.recent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScanStats implements ScanStats {
  const _ScanStats({required this.eventId, this.sold = 0, this.entered = 0, this.remaining = 0, this.refusedScans = 0, this.conflicts = 0, final  List<TicketTypeEntryStats> byTicketType = const <TicketTypeEntryStats>[], final  List<RecentScan> recent = const <RecentScan>[]}): _byTicketType = byTicketType,_recent = recent;
  factory _ScanStats.fromJson(Map<String, dynamic> json) => _$ScanStatsFromJson(json);

@override final  String eventId;
@override@JsonKey() final  int sold;
@override@JsonKey() final  int entered;
@override@JsonKey() final  int remaining;
@override@JsonKey() final  int refusedScans;
@override@JsonKey() final  int conflicts;
 final  List<TicketTypeEntryStats> _byTicketType;
@override@JsonKey() List<TicketTypeEntryStats> get byTicketType {
  if (_byTicketType is EqualUnmodifiableListView) return _byTicketType;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byTicketType);
}

 final  List<RecentScan> _recent;
@override@JsonKey() List<RecentScan> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}


/// Create a copy of ScanStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanStatsCopyWith<_ScanStats> get copyWith => __$ScanStatsCopyWithImpl<_ScanStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScanStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanStats&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.entered, entered) || other.entered == entered)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.refusedScans, refusedScans) || other.refusedScans == refusedScans)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&const DeepCollectionEquality().equals(other._byTicketType, _byTicketType)&&const DeepCollectionEquality().equals(other._recent, _recent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,sold,entered,remaining,refusedScans,conflicts,const DeepCollectionEquality().hash(_byTicketType),const DeepCollectionEquality().hash(_recent));

@override
String toString() {
  return 'ScanStats(eventId: $eventId, sold: $sold, entered: $entered, remaining: $remaining, refusedScans: $refusedScans, conflicts: $conflicts, byTicketType: $byTicketType, recent: $recent)';
}


}

/// @nodoc
abstract mixin class _$ScanStatsCopyWith<$Res> implements $ScanStatsCopyWith<$Res> {
  factory _$ScanStatsCopyWith(_ScanStats value, $Res Function(_ScanStats) _then) = __$ScanStatsCopyWithImpl;
@override @useResult
$Res call({
 String eventId, int sold, int entered, int remaining, int refusedScans, int conflicts, List<TicketTypeEntryStats> byTicketType, List<RecentScan> recent
});




}
/// @nodoc
class __$ScanStatsCopyWithImpl<$Res>
    implements _$ScanStatsCopyWith<$Res> {
  __$ScanStatsCopyWithImpl(this._self, this._then);

  final _ScanStats _self;
  final $Res Function(_ScanStats) _then;

/// Create a copy of ScanStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? sold = null,Object? entered = null,Object? remaining = null,Object? refusedScans = null,Object? conflicts = null,Object? byTicketType = null,Object? recent = null,}) {
  return _then(_ScanStats(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,entered: null == entered ? _self.entered : entered // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,refusedScans: null == refusedScans ? _self.refusedScans : refusedScans // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,byTicketType: null == byTicketType ? _self._byTicketType : byTicketType // ignore: cast_nullable_to_non_nullable
as List<TicketTypeEntryStats>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<RecentScan>,
  ));
}


}

// dart format on
