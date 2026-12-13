// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supervision_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentAdmin {

 String get id; String get orderId; String get orderReference; String get provider; String? get externalReference; int get amount; int? get feeAmount; String get currency; String? get method;@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus get status; String? get failureReason; DateTime get createdAt; DateTime? get completedAt;
/// Create a copy of PaymentAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentAdminCopyWith<PaymentAdmin> get copyWith => _$PaymentAdminCopyWithImpl<PaymentAdmin>(this as PaymentAdmin, _$identity);

  /// Serializes this PaymentAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.externalReference, externalReference) || other.externalReference == externalReference)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.feeAmount, feeAmount) || other.feeAmount == feeAmount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.method, method) || other.method == method)&&(identical(other.status, status) || other.status == status)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,orderReference,provider,externalReference,amount,feeAmount,currency,method,status,failureReason,createdAt,completedAt);

@override
String toString() {
  return 'PaymentAdmin(id: $id, orderId: $orderId, orderReference: $orderReference, provider: $provider, externalReference: $externalReference, amount: $amount, feeAmount: $feeAmount, currency: $currency, method: $method, status: $status, failureReason: $failureReason, createdAt: $createdAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class $PaymentAdminCopyWith<$Res>  {
  factory $PaymentAdminCopyWith(PaymentAdmin value, $Res Function(PaymentAdmin) _then) = _$PaymentAdminCopyWithImpl;
@useResult
$Res call({
 String id, String orderId, String orderReference, String provider, String? externalReference, int amount, int? feeAmount, String currency, String? method,@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus status, String? failureReason, DateTime createdAt, DateTime? completedAt
});




}
/// @nodoc
class _$PaymentAdminCopyWithImpl<$Res>
    implements $PaymentAdminCopyWith<$Res> {
  _$PaymentAdminCopyWithImpl(this._self, this._then);

  final PaymentAdmin _self;
  final $Res Function(PaymentAdmin) _then;

/// Create a copy of PaymentAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? orderReference = null,Object? provider = null,Object? externalReference = freezed,Object? amount = null,Object? feeAmount = freezed,Object? currency = null,Object? method = freezed,Object? status = null,Object? failureReason = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,externalReference: freezed == externalReference ? _self.externalReference : externalReference // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,feeAmount: freezed == feeAmount ? _self.feeAmount : feeAmount // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentAdmin].
extension PaymentAdminPatterns on PaymentAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentAdmin value)  $default,){
final _that = this;
switch (_that) {
case _PaymentAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderId,  String orderReference,  String provider,  String? externalReference,  int amount,  int? feeAmount,  String currency,  String? method, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentAdmin() when $default != null:
return $default(_that.id,_that.orderId,_that.orderReference,_that.provider,_that.externalReference,_that.amount,_that.feeAmount,_that.currency,_that.method,_that.status,_that.failureReason,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderId,  String orderReference,  String provider,  String? externalReference,  int amount,  int? feeAmount,  String currency,  String? method, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentAdmin():
return $default(_that.id,_that.orderId,_that.orderReference,_that.provider,_that.externalReference,_that.amount,_that.feeAmount,_that.currency,_that.method,_that.status,_that.failureReason,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderId,  String orderReference,  String provider,  String? externalReference,  int amount,  int? feeAmount,  String currency,  String? method, @JsonKey(unknownEnumValue: PaymentStatus.unknown)  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentAdmin() when $default != null:
return $default(_that.id,_that.orderId,_that.orderReference,_that.provider,_that.externalReference,_that.amount,_that.feeAmount,_that.currency,_that.method,_that.status,_that.failureReason,_that.createdAt,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentAdmin implements PaymentAdmin {
  const _PaymentAdmin({required this.id, required this.orderId, required this.orderReference, required this.provider, this.externalReference, required this.amount, this.feeAmount, this.currency = 'XOF', this.method, @JsonKey(unknownEnumValue: PaymentStatus.unknown) required this.status, this.failureReason, required this.createdAt, this.completedAt});
  factory _PaymentAdmin.fromJson(Map<String, dynamic> json) => _$PaymentAdminFromJson(json);

@override final  String id;
@override final  String orderId;
@override final  String orderReference;
@override final  String provider;
@override final  String? externalReference;
@override final  int amount;
@override final  int? feeAmount;
@override@JsonKey() final  String currency;
@override final  String? method;
@override@JsonKey(unknownEnumValue: PaymentStatus.unknown) final  PaymentStatus status;
@override final  String? failureReason;
@override final  DateTime createdAt;
@override final  DateTime? completedAt;

/// Create a copy of PaymentAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentAdminCopyWith<_PaymentAdmin> get copyWith => __$PaymentAdminCopyWithImpl<_PaymentAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.externalReference, externalReference) || other.externalReference == externalReference)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.feeAmount, feeAmount) || other.feeAmount == feeAmount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.method, method) || other.method == method)&&(identical(other.status, status) || other.status == status)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,orderReference,provider,externalReference,amount,feeAmount,currency,method,status,failureReason,createdAt,completedAt);

@override
String toString() {
  return 'PaymentAdmin(id: $id, orderId: $orderId, orderReference: $orderReference, provider: $provider, externalReference: $externalReference, amount: $amount, feeAmount: $feeAmount, currency: $currency, method: $method, status: $status, failureReason: $failureReason, createdAt: $createdAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentAdminCopyWith<$Res> implements $PaymentAdminCopyWith<$Res> {
  factory _$PaymentAdminCopyWith(_PaymentAdmin value, $Res Function(_PaymentAdmin) _then) = __$PaymentAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderId, String orderReference, String provider, String? externalReference, int amount, int? feeAmount, String currency, String? method,@JsonKey(unknownEnumValue: PaymentStatus.unknown) PaymentStatus status, String? failureReason, DateTime createdAt, DateTime? completedAt
});




}
/// @nodoc
class __$PaymentAdminCopyWithImpl<$Res>
    implements _$PaymentAdminCopyWith<$Res> {
  __$PaymentAdminCopyWithImpl(this._self, this._then);

  final _PaymentAdmin _self;
  final $Res Function(_PaymentAdmin) _then;

/// Create a copy of PaymentAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? orderReference = null,Object? provider = null,Object? externalReference = freezed,Object? amount = null,Object? feeAmount = freezed,Object? currency = null,Object? method = freezed,Object? status = null,Object? failureReason = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(_PaymentAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,externalReference: freezed == externalReference ? _self.externalReference : externalReference // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,feeAmount: freezed == feeAmount ? _self.feeAmount : feeAmount // ignore: cast_nullable_to_non_nullable
as int?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AuditLogEntry {

 String get id; String? get actorId; String get actorName; List<String> get actorRoles;/// « POST /admin/spaces/{space_id}/publish ».
 String get action; String get resource; String? get targetId; Map<String, dynamic> get pathParams; Map<String, dynamic>? get payload;/// success / failure.
 String get outcome; String? get errorCode; String? get ipAddress; String? get userAgent; DateTime get createdAt;
/// Create a copy of AuditLogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditLogEntryCopyWith<AuditLogEntry> get copyWith => _$AuditLogEntryCopyWithImpl<AuditLogEntry>(this as AuditLogEntry, _$identity);

  /// Serializes this AuditLogEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditLogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&const DeepCollectionEquality().equals(other.actorRoles, actorRoles)&&(identical(other.action, action) || other.action == action)&&(identical(other.resource, resource) || other.resource == resource)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&const DeepCollectionEquality().equals(other.pathParams, pathParams)&&const DeepCollectionEquality().equals(other.payload, payload)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.userAgent, userAgent) || other.userAgent == userAgent)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorName,const DeepCollectionEquality().hash(actorRoles),action,resource,targetId,const DeepCollectionEquality().hash(pathParams),const DeepCollectionEquality().hash(payload),outcome,errorCode,ipAddress,userAgent,createdAt);

@override
String toString() {
  return 'AuditLogEntry(id: $id, actorId: $actorId, actorName: $actorName, actorRoles: $actorRoles, action: $action, resource: $resource, targetId: $targetId, pathParams: $pathParams, payload: $payload, outcome: $outcome, errorCode: $errorCode, ipAddress: $ipAddress, userAgent: $userAgent, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $AuditLogEntryCopyWith<$Res>  {
  factory $AuditLogEntryCopyWith(AuditLogEntry value, $Res Function(AuditLogEntry) _then) = _$AuditLogEntryCopyWithImpl;
@useResult
$Res call({
 String id, String? actorId, String actorName, List<String> actorRoles, String action, String resource, String? targetId, Map<String, dynamic> pathParams, Map<String, dynamic>? payload, String outcome, String? errorCode, String? ipAddress, String? userAgent, DateTime createdAt
});




}
/// @nodoc
class _$AuditLogEntryCopyWithImpl<$Res>
    implements $AuditLogEntryCopyWith<$Res> {
  _$AuditLogEntryCopyWithImpl(this._self, this._then);

  final AuditLogEntry _self;
  final $Res Function(AuditLogEntry) _then;

/// Create a copy of AuditLogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? actorId = freezed,Object? actorName = null,Object? actorRoles = null,Object? action = null,Object? resource = null,Object? targetId = freezed,Object? pathParams = null,Object? payload = freezed,Object? outcome = null,Object? errorCode = freezed,Object? ipAddress = freezed,Object? userAgent = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorName: null == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String,actorRoles: null == actorRoles ? _self.actorRoles : actorRoles // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,resource: null == resource ? _self.resource : resource // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,pathParams: null == pathParams ? _self.pathParams : pathParams // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,payload: freezed == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditLogEntry].
extension AuditLogEntryPatterns on AuditLogEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditLogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditLogEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditLogEntry value)  $default,){
final _that = this;
switch (_that) {
case _AuditLogEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditLogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _AuditLogEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? actorId,  String actorName,  List<String> actorRoles,  String action,  String resource,  String? targetId,  Map<String, dynamic> pathParams,  Map<String, dynamic>? payload,  String outcome,  String? errorCode,  String? ipAddress,  String? userAgent,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditLogEntry() when $default != null:
return $default(_that.id,_that.actorId,_that.actorName,_that.actorRoles,_that.action,_that.resource,_that.targetId,_that.pathParams,_that.payload,_that.outcome,_that.errorCode,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? actorId,  String actorName,  List<String> actorRoles,  String action,  String resource,  String? targetId,  Map<String, dynamic> pathParams,  Map<String, dynamic>? payload,  String outcome,  String? errorCode,  String? ipAddress,  String? userAgent,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AuditLogEntry():
return $default(_that.id,_that.actorId,_that.actorName,_that.actorRoles,_that.action,_that.resource,_that.targetId,_that.pathParams,_that.payload,_that.outcome,_that.errorCode,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? actorId,  String actorName,  List<String> actorRoles,  String action,  String resource,  String? targetId,  Map<String, dynamic> pathParams,  Map<String, dynamic>? payload,  String outcome,  String? errorCode,  String? ipAddress,  String? userAgent,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AuditLogEntry() when $default != null:
return $default(_that.id,_that.actorId,_that.actorName,_that.actorRoles,_that.action,_that.resource,_that.targetId,_that.pathParams,_that.payload,_that.outcome,_that.errorCode,_that.ipAddress,_that.userAgent,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuditLogEntry extends AuditLogEntry {
  const _AuditLogEntry({required this.id, this.actorId, this.actorName = '', final  List<String> actorRoles = const <String>[], required this.action, required this.resource, this.targetId, final  Map<String, dynamic> pathParams = const <String, dynamic>{}, final  Map<String, dynamic>? payload, required this.outcome, this.errorCode, this.ipAddress, this.userAgent, required this.createdAt}): _actorRoles = actorRoles,_pathParams = pathParams,_payload = payload,super._();
  factory _AuditLogEntry.fromJson(Map<String, dynamic> json) => _$AuditLogEntryFromJson(json);

@override final  String id;
@override final  String? actorId;
@override@JsonKey() final  String actorName;
 final  List<String> _actorRoles;
@override@JsonKey() List<String> get actorRoles {
  if (_actorRoles is EqualUnmodifiableListView) return _actorRoles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actorRoles);
}

/// « POST /admin/spaces/{space_id}/publish ».
@override final  String action;
@override final  String resource;
@override final  String? targetId;
 final  Map<String, dynamic> _pathParams;
@override@JsonKey() Map<String, dynamic> get pathParams {
  if (_pathParams is EqualUnmodifiableMapView) return _pathParams;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pathParams);
}

 final  Map<String, dynamic>? _payload;
@override Map<String, dynamic>? get payload {
  final value = _payload;
  if (value == null) return null;
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// success / failure.
@override final  String outcome;
@override final  String? errorCode;
@override final  String? ipAddress;
@override final  String? userAgent;
@override final  DateTime createdAt;

/// Create a copy of AuditLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditLogEntryCopyWith<_AuditLogEntry> get copyWith => __$AuditLogEntryCopyWithImpl<_AuditLogEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuditLogEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditLogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&const DeepCollectionEquality().equals(other._actorRoles, _actorRoles)&&(identical(other.action, action) || other.action == action)&&(identical(other.resource, resource) || other.resource == resource)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&const DeepCollectionEquality().equals(other._pathParams, _pathParams)&&const DeepCollectionEquality().equals(other._payload, _payload)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.userAgent, userAgent) || other.userAgent == userAgent)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,actorId,actorName,const DeepCollectionEquality().hash(_actorRoles),action,resource,targetId,const DeepCollectionEquality().hash(_pathParams),const DeepCollectionEquality().hash(_payload),outcome,errorCode,ipAddress,userAgent,createdAt);

@override
String toString() {
  return 'AuditLogEntry(id: $id, actorId: $actorId, actorName: $actorName, actorRoles: $actorRoles, action: $action, resource: $resource, targetId: $targetId, pathParams: $pathParams, payload: $payload, outcome: $outcome, errorCode: $errorCode, ipAddress: $ipAddress, userAgent: $userAgent, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AuditLogEntryCopyWith<$Res> implements $AuditLogEntryCopyWith<$Res> {
  factory _$AuditLogEntryCopyWith(_AuditLogEntry value, $Res Function(_AuditLogEntry) _then) = __$AuditLogEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String? actorId, String actorName, List<String> actorRoles, String action, String resource, String? targetId, Map<String, dynamic> pathParams, Map<String, dynamic>? payload, String outcome, String? errorCode, String? ipAddress, String? userAgent, DateTime createdAt
});




}
/// @nodoc
class __$AuditLogEntryCopyWithImpl<$Res>
    implements _$AuditLogEntryCopyWith<$Res> {
  __$AuditLogEntryCopyWithImpl(this._self, this._then);

  final _AuditLogEntry _self;
  final $Res Function(_AuditLogEntry) _then;

/// Create a copy of AuditLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? actorId = freezed,Object? actorName = null,Object? actorRoles = null,Object? action = null,Object? resource = null,Object? targetId = freezed,Object? pathParams = null,Object? payload = freezed,Object? outcome = null,Object? errorCode = freezed,Object? ipAddress = freezed,Object? userAgent = freezed,Object? createdAt = null,}) {
  return _then(_AuditLogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,actorName: null == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String,actorRoles: null == actorRoles ? _self._actorRoles : actorRoles // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,resource: null == resource ? _self.resource : resource // ignore: cast_nullable_to_non_nullable
as String,targetId: freezed == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String?,pathParams: null == pathParams ? _self._pathParams : pathParams // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,payload: freezed == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
