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
mixin _$FinanceBalance {

 int get grossSales;/// Commission nette des commissions rendues.
 int get commission; int get paymentFees; int get refunds;/// Corrections de l'équipe PLAN SHAP (±).
 int get adjustments;/// Gains nets avant retraits.
 int get netEarned;/// Événements à venir ou terminés depuis moins que le délai.
 int get pending; int get available; int get withdrawn; int get withdrawalsInProgress; String get currency; int get fundsHoldHours;
/// Create a copy of FinanceBalance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceBalanceCopyWith<FinanceBalance> get copyWith => _$FinanceBalanceCopyWithImpl<FinanceBalance>(this as FinanceBalance, _$identity);

  /// Serializes this FinanceBalance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceBalance&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.paymentFees, paymentFees) || other.paymentFees == paymentFees)&&(identical(other.refunds, refunds) || other.refunds == refunds)&&(identical(other.adjustments, adjustments) || other.adjustments == adjustments)&&(identical(other.netEarned, netEarned) || other.netEarned == netEarned)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.available, available) || other.available == available)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.withdrawalsInProgress, withdrawalsInProgress) || other.withdrawalsInProgress == withdrawalsInProgress)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.fundsHoldHours, fundsHoldHours) || other.fundsHoldHours == fundsHoldHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,grossSales,commission,paymentFees,refunds,adjustments,netEarned,pending,available,withdrawn,withdrawalsInProgress,currency,fundsHoldHours);

@override
String toString() {
  return 'FinanceBalance(grossSales: $grossSales, commission: $commission, paymentFees: $paymentFees, refunds: $refunds, adjustments: $adjustments, netEarned: $netEarned, pending: $pending, available: $available, withdrawn: $withdrawn, withdrawalsInProgress: $withdrawalsInProgress, currency: $currency, fundsHoldHours: $fundsHoldHours)';
}


}

/// @nodoc
abstract mixin class $FinanceBalanceCopyWith<$Res>  {
  factory $FinanceBalanceCopyWith(FinanceBalance value, $Res Function(FinanceBalance) _then) = _$FinanceBalanceCopyWithImpl;
@useResult
$Res call({
 int grossSales, int commission, int paymentFees, int refunds, int adjustments, int netEarned, int pending, int available, int withdrawn, int withdrawalsInProgress, String currency, int fundsHoldHours
});




}
/// @nodoc
class _$FinanceBalanceCopyWithImpl<$Res>
    implements $FinanceBalanceCopyWith<$Res> {
  _$FinanceBalanceCopyWithImpl(this._self, this._then);

  final FinanceBalance _self;
  final $Res Function(FinanceBalance) _then;

/// Create a copy of FinanceBalance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? grossSales = null,Object? commission = null,Object? paymentFees = null,Object? refunds = null,Object? adjustments = null,Object? netEarned = null,Object? pending = null,Object? available = null,Object? withdrawn = null,Object? withdrawalsInProgress = null,Object? currency = null,Object? fundsHoldHours = null,}) {
  return _then(_self.copyWith(
grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as int,paymentFees: null == paymentFees ? _self.paymentFees : paymentFees // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,adjustments: null == adjustments ? _self.adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as int,netEarned: null == netEarned ? _self.netEarned : netEarned // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as int,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as int,withdrawalsInProgress: null == withdrawalsInProgress ? _self.withdrawalsInProgress : withdrawalsInProgress // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,fundsHoldHours: null == fundsHoldHours ? _self.fundsHoldHours : fundsHoldHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceBalance].
extension FinanceBalancePatterns on FinanceBalance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceBalance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceBalance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceBalance value)  $default,){
final _that = this;
switch (_that) {
case _FinanceBalance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceBalance value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceBalance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int grossSales,  int commission,  int paymentFees,  int refunds,  int adjustments,  int netEarned,  int pending,  int available,  int withdrawn,  int withdrawalsInProgress,  String currency,  int fundsHoldHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceBalance() when $default != null:
return $default(_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.adjustments,_that.netEarned,_that.pending,_that.available,_that.withdrawn,_that.withdrawalsInProgress,_that.currency,_that.fundsHoldHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int grossSales,  int commission,  int paymentFees,  int refunds,  int adjustments,  int netEarned,  int pending,  int available,  int withdrawn,  int withdrawalsInProgress,  String currency,  int fundsHoldHours)  $default,) {final _that = this;
switch (_that) {
case _FinanceBalance():
return $default(_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.adjustments,_that.netEarned,_that.pending,_that.available,_that.withdrawn,_that.withdrawalsInProgress,_that.currency,_that.fundsHoldHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int grossSales,  int commission,  int paymentFees,  int refunds,  int adjustments,  int netEarned,  int pending,  int available,  int withdrawn,  int withdrawalsInProgress,  String currency,  int fundsHoldHours)?  $default,) {final _that = this;
switch (_that) {
case _FinanceBalance() when $default != null:
return $default(_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.adjustments,_that.netEarned,_that.pending,_that.available,_that.withdrawn,_that.withdrawalsInProgress,_that.currency,_that.fundsHoldHours);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceBalance implements FinanceBalance {
  const _FinanceBalance({this.grossSales = 0, this.commission = 0, this.paymentFees = 0, this.refunds = 0, this.adjustments = 0, this.netEarned = 0, this.pending = 0, this.available = 0, this.withdrawn = 0, this.withdrawalsInProgress = 0, this.currency = 'XOF', this.fundsHoldHours = 0});
  factory _FinanceBalance.fromJson(Map<String, dynamic> json) => _$FinanceBalanceFromJson(json);

@override@JsonKey() final  int grossSales;
/// Commission nette des commissions rendues.
@override@JsonKey() final  int commission;
@override@JsonKey() final  int paymentFees;
@override@JsonKey() final  int refunds;
/// Corrections de l'équipe PLAN SHAP (±).
@override@JsonKey() final  int adjustments;
/// Gains nets avant retraits.
@override@JsonKey() final  int netEarned;
/// Événements à venir ou terminés depuis moins que le délai.
@override@JsonKey() final  int pending;
@override@JsonKey() final  int available;
@override@JsonKey() final  int withdrawn;
@override@JsonKey() final  int withdrawalsInProgress;
@override@JsonKey() final  String currency;
@override@JsonKey() final  int fundsHoldHours;

/// Create a copy of FinanceBalance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceBalanceCopyWith<_FinanceBalance> get copyWith => __$FinanceBalanceCopyWithImpl<_FinanceBalance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceBalanceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceBalance&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.paymentFees, paymentFees) || other.paymentFees == paymentFees)&&(identical(other.refunds, refunds) || other.refunds == refunds)&&(identical(other.adjustments, adjustments) || other.adjustments == adjustments)&&(identical(other.netEarned, netEarned) || other.netEarned == netEarned)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.available, available) || other.available == available)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.withdrawalsInProgress, withdrawalsInProgress) || other.withdrawalsInProgress == withdrawalsInProgress)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.fundsHoldHours, fundsHoldHours) || other.fundsHoldHours == fundsHoldHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,grossSales,commission,paymentFees,refunds,adjustments,netEarned,pending,available,withdrawn,withdrawalsInProgress,currency,fundsHoldHours);

@override
String toString() {
  return 'FinanceBalance(grossSales: $grossSales, commission: $commission, paymentFees: $paymentFees, refunds: $refunds, adjustments: $adjustments, netEarned: $netEarned, pending: $pending, available: $available, withdrawn: $withdrawn, withdrawalsInProgress: $withdrawalsInProgress, currency: $currency, fundsHoldHours: $fundsHoldHours)';
}


}

/// @nodoc
abstract mixin class _$FinanceBalanceCopyWith<$Res> implements $FinanceBalanceCopyWith<$Res> {
  factory _$FinanceBalanceCopyWith(_FinanceBalance value, $Res Function(_FinanceBalance) _then) = __$FinanceBalanceCopyWithImpl;
@override @useResult
$Res call({
 int grossSales, int commission, int paymentFees, int refunds, int adjustments, int netEarned, int pending, int available, int withdrawn, int withdrawalsInProgress, String currency, int fundsHoldHours
});




}
/// @nodoc
class __$FinanceBalanceCopyWithImpl<$Res>
    implements _$FinanceBalanceCopyWith<$Res> {
  __$FinanceBalanceCopyWithImpl(this._self, this._then);

  final _FinanceBalance _self;
  final $Res Function(_FinanceBalance) _then;

/// Create a copy of FinanceBalance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? grossSales = null,Object? commission = null,Object? paymentFees = null,Object? refunds = null,Object? adjustments = null,Object? netEarned = null,Object? pending = null,Object? available = null,Object? withdrawn = null,Object? withdrawalsInProgress = null,Object? currency = null,Object? fundsHoldHours = null,}) {
  return _then(_FinanceBalance(
grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as int,paymentFees: null == paymentFees ? _self.paymentFees : paymentFees // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,adjustments: null == adjustments ? _self.adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as int,netEarned: null == netEarned ? _self.netEarned : netEarned // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as int,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as int,withdrawalsInProgress: null == withdrawalsInProgress ? _self.withdrawalsInProgress : withdrawalsInProgress // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,fundsHoldHours: null == fundsHoldHours ? _self.fundsHoldHours : fundsHoldHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$EventFinance {

 String get eventId; String get title; DateTime get startsAt; DateTime get endsAt;/// Billets payants vendus.
 int get ticketsSold; int get grossSales; int get commission; int get paymentFees; int get refunds; int get net;/// Fin de l'événement + délai de blocage.
 DateTime get fundsAvailableAt; bool get isAvailable;
/// Create a copy of EventFinance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventFinanceCopyWith<EventFinance> get copyWith => _$EventFinanceCopyWithImpl<EventFinance>(this as EventFinance, _$identity);

  /// Serializes this EventFinance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventFinance&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.paymentFees, paymentFees) || other.paymentFees == paymentFees)&&(identical(other.refunds, refunds) || other.refunds == refunds)&&(identical(other.net, net) || other.net == net)&&(identical(other.fundsAvailableAt, fundsAvailableAt) || other.fundsAvailableAt == fundsAvailableAt)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,title,startsAt,endsAt,ticketsSold,grossSales,commission,paymentFees,refunds,net,fundsAvailableAt,isAvailable);

@override
String toString() {
  return 'EventFinance(eventId: $eventId, title: $title, startsAt: $startsAt, endsAt: $endsAt, ticketsSold: $ticketsSold, grossSales: $grossSales, commission: $commission, paymentFees: $paymentFees, refunds: $refunds, net: $net, fundsAvailableAt: $fundsAvailableAt, isAvailable: $isAvailable)';
}


}

/// @nodoc
abstract mixin class $EventFinanceCopyWith<$Res>  {
  factory $EventFinanceCopyWith(EventFinance value, $Res Function(EventFinance) _then) = _$EventFinanceCopyWithImpl;
@useResult
$Res call({
 String eventId, String title, DateTime startsAt, DateTime endsAt, int ticketsSold, int grossSales, int commission, int paymentFees, int refunds, int net, DateTime fundsAvailableAt, bool isAvailable
});




}
/// @nodoc
class _$EventFinanceCopyWithImpl<$Res>
    implements $EventFinanceCopyWith<$Res> {
  _$EventFinanceCopyWithImpl(this._self, this._then);

  final EventFinance _self;
  final $Res Function(EventFinance) _then;

/// Create a copy of EventFinance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? title = null,Object? startsAt = null,Object? endsAt = null,Object? ticketsSold = null,Object? grossSales = null,Object? commission = null,Object? paymentFees = null,Object? refunds = null,Object? net = null,Object? fundsAvailableAt = null,Object? isAvailable = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as int,paymentFees: null == paymentFees ? _self.paymentFees : paymentFees // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as int,fundsAvailableAt: null == fundsAvailableAt ? _self.fundsAvailableAt : fundsAvailableAt // ignore: cast_nullable_to_non_nullable
as DateTime,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventFinance].
extension EventFinancePatterns on EventFinance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventFinance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventFinance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventFinance value)  $default,){
final _that = this;
switch (_that) {
case _EventFinance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventFinance value)?  $default,){
final _that = this;
switch (_that) {
case _EventFinance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String title,  DateTime startsAt,  DateTime endsAt,  int ticketsSold,  int grossSales,  int commission,  int paymentFees,  int refunds,  int net,  DateTime fundsAvailableAt,  bool isAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventFinance() when $default != null:
return $default(_that.eventId,_that.title,_that.startsAt,_that.endsAt,_that.ticketsSold,_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.net,_that.fundsAvailableAt,_that.isAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String title,  DateTime startsAt,  DateTime endsAt,  int ticketsSold,  int grossSales,  int commission,  int paymentFees,  int refunds,  int net,  DateTime fundsAvailableAt,  bool isAvailable)  $default,) {final _that = this;
switch (_that) {
case _EventFinance():
return $default(_that.eventId,_that.title,_that.startsAt,_that.endsAt,_that.ticketsSold,_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.net,_that.fundsAvailableAt,_that.isAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String title,  DateTime startsAt,  DateTime endsAt,  int ticketsSold,  int grossSales,  int commission,  int paymentFees,  int refunds,  int net,  DateTime fundsAvailableAt,  bool isAvailable)?  $default,) {final _that = this;
switch (_that) {
case _EventFinance() when $default != null:
return $default(_that.eventId,_that.title,_that.startsAt,_that.endsAt,_that.ticketsSold,_that.grossSales,_that.commission,_that.paymentFees,_that.refunds,_that.net,_that.fundsAvailableAt,_that.isAvailable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventFinance implements EventFinance {
  const _EventFinance({required this.eventId, required this.title, required this.startsAt, required this.endsAt, this.ticketsSold = 0, this.grossSales = 0, this.commission = 0, this.paymentFees = 0, this.refunds = 0, this.net = 0, required this.fundsAvailableAt, this.isAvailable = false});
  factory _EventFinance.fromJson(Map<String, dynamic> json) => _$EventFinanceFromJson(json);

@override final  String eventId;
@override final  String title;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
/// Billets payants vendus.
@override@JsonKey() final  int ticketsSold;
@override@JsonKey() final  int grossSales;
@override@JsonKey() final  int commission;
@override@JsonKey() final  int paymentFees;
@override@JsonKey() final  int refunds;
@override@JsonKey() final  int net;
/// Fin de l'événement + délai de blocage.
@override final  DateTime fundsAvailableAt;
@override@JsonKey() final  bool isAvailable;

/// Create a copy of EventFinance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventFinanceCopyWith<_EventFinance> get copyWith => __$EventFinanceCopyWithImpl<_EventFinance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventFinanceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventFinance&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commission, commission) || other.commission == commission)&&(identical(other.paymentFees, paymentFees) || other.paymentFees == paymentFees)&&(identical(other.refunds, refunds) || other.refunds == refunds)&&(identical(other.net, net) || other.net == net)&&(identical(other.fundsAvailableAt, fundsAvailableAt) || other.fundsAvailableAt == fundsAvailableAt)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,title,startsAt,endsAt,ticketsSold,grossSales,commission,paymentFees,refunds,net,fundsAvailableAt,isAvailable);

@override
String toString() {
  return 'EventFinance(eventId: $eventId, title: $title, startsAt: $startsAt, endsAt: $endsAt, ticketsSold: $ticketsSold, grossSales: $grossSales, commission: $commission, paymentFees: $paymentFees, refunds: $refunds, net: $net, fundsAvailableAt: $fundsAvailableAt, isAvailable: $isAvailable)';
}


}

/// @nodoc
abstract mixin class _$EventFinanceCopyWith<$Res> implements $EventFinanceCopyWith<$Res> {
  factory _$EventFinanceCopyWith(_EventFinance value, $Res Function(_EventFinance) _then) = __$EventFinanceCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String title, DateTime startsAt, DateTime endsAt, int ticketsSold, int grossSales, int commission, int paymentFees, int refunds, int net, DateTime fundsAvailableAt, bool isAvailable
});




}
/// @nodoc
class __$EventFinanceCopyWithImpl<$Res>
    implements _$EventFinanceCopyWith<$Res> {
  __$EventFinanceCopyWithImpl(this._self, this._then);

  final _EventFinance _self;
  final $Res Function(_EventFinance) _then;

/// Create a copy of EventFinance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? title = null,Object? startsAt = null,Object? endsAt = null,Object? ticketsSold = null,Object? grossSales = null,Object? commission = null,Object? paymentFees = null,Object? refunds = null,Object? net = null,Object? fundsAvailableAt = null,Object? isAvailable = null,}) {
  return _then(_EventFinance(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commission: null == commission ? _self.commission : commission // ignore: cast_nullable_to_non_nullable
as int,paymentFees: null == paymentFees ? _self.paymentFees : paymentFees // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as int,fundsAvailableAt: null == fundsAvailableAt ? _self.fundsAvailableAt : fundsAvailableAt // ignore: cast_nullable_to_non_nullable
as DateTime,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$LedgerEntryItem {

 String get id;@JsonKey(unknownEnumValue: LedgerEntryType.unknown) LedgerEntryType get type; int get amount; String get description; String? get eventId; String? get orderId; String? get withdrawalId; DateTime get createdAt;
/// Create a copy of LedgerEntryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LedgerEntryItemCopyWith<LedgerEntryItem> get copyWith => _$LedgerEntryItemCopyWithImpl<LedgerEntryItem>(this as LedgerEntryItem, _$identity);

  /// Serializes this LedgerEntryItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LedgerEntryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.description, description) || other.description == description)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.withdrawalId, withdrawalId) || other.withdrawalId == withdrawalId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,amount,description,eventId,orderId,withdrawalId,createdAt);

@override
String toString() {
  return 'LedgerEntryItem(id: $id, type: $type, amount: $amount, description: $description, eventId: $eventId, orderId: $orderId, withdrawalId: $withdrawalId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $LedgerEntryItemCopyWith<$Res>  {
  factory $LedgerEntryItemCopyWith(LedgerEntryItem value, $Res Function(LedgerEntryItem) _then) = _$LedgerEntryItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: LedgerEntryType.unknown) LedgerEntryType type, int amount, String description, String? eventId, String? orderId, String? withdrawalId, DateTime createdAt
});




}
/// @nodoc
class _$LedgerEntryItemCopyWithImpl<$Res>
    implements $LedgerEntryItemCopyWith<$Res> {
  _$LedgerEntryItemCopyWithImpl(this._self, this._then);

  final LedgerEntryItem _self;
  final $Res Function(LedgerEntryItem) _then;

/// Create a copy of LedgerEntryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? description = null,Object? eventId = freezed,Object? orderId = freezed,Object? withdrawalId = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerEntryType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,withdrawalId: freezed == withdrawalId ? _self.withdrawalId : withdrawalId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LedgerEntryItem].
extension LedgerEntryItemPatterns on LedgerEntryItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LedgerEntryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LedgerEntryItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LedgerEntryItem value)  $default,){
final _that = this;
switch (_that) {
case _LedgerEntryItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LedgerEntryItem value)?  $default,){
final _that = this;
switch (_that) {
case _LedgerEntryItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: LedgerEntryType.unknown)  LedgerEntryType type,  int amount,  String description,  String? eventId,  String? orderId,  String? withdrawalId,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LedgerEntryItem() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.description,_that.eventId,_that.orderId,_that.withdrawalId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: LedgerEntryType.unknown)  LedgerEntryType type,  int amount,  String description,  String? eventId,  String? orderId,  String? withdrawalId,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _LedgerEntryItem():
return $default(_that.id,_that.type,_that.amount,_that.description,_that.eventId,_that.orderId,_that.withdrawalId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: LedgerEntryType.unknown)  LedgerEntryType type,  int amount,  String description,  String? eventId,  String? orderId,  String? withdrawalId,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _LedgerEntryItem() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.description,_that.eventId,_that.orderId,_that.withdrawalId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LedgerEntryItem extends LedgerEntryItem {
  const _LedgerEntryItem({required this.id, @JsonKey(unknownEnumValue: LedgerEntryType.unknown) required this.type, required this.amount, required this.description, this.eventId, this.orderId, this.withdrawalId, required this.createdAt}): super._();
  factory _LedgerEntryItem.fromJson(Map<String, dynamic> json) => _$LedgerEntryItemFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: LedgerEntryType.unknown) final  LedgerEntryType type;
@override final  int amount;
@override final  String description;
@override final  String? eventId;
@override final  String? orderId;
@override final  String? withdrawalId;
@override final  DateTime createdAt;

/// Create a copy of LedgerEntryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerEntryItemCopyWith<_LedgerEntryItem> get copyWith => __$LedgerEntryItemCopyWithImpl<_LedgerEntryItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LedgerEntryItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerEntryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.description, description) || other.description == description)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.withdrawalId, withdrawalId) || other.withdrawalId == withdrawalId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,amount,description,eventId,orderId,withdrawalId,createdAt);

@override
String toString() {
  return 'LedgerEntryItem(id: $id, type: $type, amount: $amount, description: $description, eventId: $eventId, orderId: $orderId, withdrawalId: $withdrawalId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$LedgerEntryItemCopyWith<$Res> implements $LedgerEntryItemCopyWith<$Res> {
  factory _$LedgerEntryItemCopyWith(_LedgerEntryItem value, $Res Function(_LedgerEntryItem) _then) = __$LedgerEntryItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: LedgerEntryType.unknown) LedgerEntryType type, int amount, String description, String? eventId, String? orderId, String? withdrawalId, DateTime createdAt
});




}
/// @nodoc
class __$LedgerEntryItemCopyWithImpl<$Res>
    implements _$LedgerEntryItemCopyWith<$Res> {
  __$LedgerEntryItemCopyWithImpl(this._self, this._then);

  final _LedgerEntryItem _self;
  final $Res Function(_LedgerEntryItem) _then;

/// Create a copy of LedgerEntryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? description = null,Object? eventId = freezed,Object? orderId = freezed,Object? withdrawalId = freezed,Object? createdAt = null,}) {
  return _then(_LedgerEntryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LedgerEntryType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,withdrawalId: freezed == withdrawalId ? _self.withdrawalId : withdrawalId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PayoutMethod {

 String get id;@JsonKey(unknownEnumValue: PayoutMethodType.unknown) PayoutMethodType get type; String get providerName; String get accountHolder;/// ex. « +22507 •• •• 03 04 », « •••• 9012 ».
 String get maskedDetails;@JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) PayoutMethodStatus get status; bool get isDefault; DateTime? get verifiedAt; DateTime get createdAt;
/// Create a copy of PayoutMethod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutMethodCopyWith<PayoutMethod> get copyWith => _$PayoutMethodCopyWithImpl<PayoutMethod>(this as PayoutMethod, _$identity);

  /// Serializes this PayoutMethod to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayoutMethod&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.maskedDetails, maskedDetails) || other.maskedDetails == maskedDetails)&&(identical(other.status, status) || other.status == status)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,providerName,accountHolder,maskedDetails,status,isDefault,verifiedAt,createdAt);

@override
String toString() {
  return 'PayoutMethod(id: $id, type: $type, providerName: $providerName, accountHolder: $accountHolder, maskedDetails: $maskedDetails, status: $status, isDefault: $isDefault, verifiedAt: $verifiedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PayoutMethodCopyWith<$Res>  {
  factory $PayoutMethodCopyWith(PayoutMethod value, $Res Function(PayoutMethod) _then) = _$PayoutMethodCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: PayoutMethodType.unknown) PayoutMethodType type, String providerName, String accountHolder, String maskedDetails,@JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) PayoutMethodStatus status, bool isDefault, DateTime? verifiedAt, DateTime createdAt
});




}
/// @nodoc
class _$PayoutMethodCopyWithImpl<$Res>
    implements $PayoutMethodCopyWith<$Res> {
  _$PayoutMethodCopyWithImpl(this._self, this._then);

  final PayoutMethod _self;
  final $Res Function(PayoutMethod) _then;

/// Create a copy of PayoutMethod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? providerName = null,Object? accountHolder = null,Object? maskedDetails = null,Object? status = null,Object? isDefault = null,Object? verifiedAt = freezed,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PayoutMethodType,providerName: null == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,maskedDetails: null == maskedDetails ? _self.maskedDetails : maskedDetails // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayoutMethodStatus,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PayoutMethod].
extension PayoutMethodPatterns on PayoutMethod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayoutMethod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayoutMethod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayoutMethod value)  $default,){
final _that = this;
switch (_that) {
case _PayoutMethod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayoutMethod value)?  $default,){
final _that = this;
switch (_that) {
case _PayoutMethod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: PayoutMethodType.unknown)  PayoutMethodType type,  String providerName,  String accountHolder,  String maskedDetails, @JsonKey(unknownEnumValue: PayoutMethodStatus.unknown)  PayoutMethodStatus status,  bool isDefault,  DateTime? verifiedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayoutMethod() when $default != null:
return $default(_that.id,_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails,_that.status,_that.isDefault,_that.verifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: PayoutMethodType.unknown)  PayoutMethodType type,  String providerName,  String accountHolder,  String maskedDetails, @JsonKey(unknownEnumValue: PayoutMethodStatus.unknown)  PayoutMethodStatus status,  bool isDefault,  DateTime? verifiedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PayoutMethod():
return $default(_that.id,_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails,_that.status,_that.isDefault,_that.verifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: PayoutMethodType.unknown)  PayoutMethodType type,  String providerName,  String accountHolder,  String maskedDetails, @JsonKey(unknownEnumValue: PayoutMethodStatus.unknown)  PayoutMethodStatus status,  bool isDefault,  DateTime? verifiedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PayoutMethod() when $default != null:
return $default(_that.id,_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails,_that.status,_that.isDefault,_that.verifiedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayoutMethod extends PayoutMethod {
  const _PayoutMethod({required this.id, @JsonKey(unknownEnumValue: PayoutMethodType.unknown) required this.type, required this.providerName, required this.accountHolder, required this.maskedDetails, @JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) required this.status, this.isDefault = false, this.verifiedAt, required this.createdAt}): super._();
  factory _PayoutMethod.fromJson(Map<String, dynamic> json) => _$PayoutMethodFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: PayoutMethodType.unknown) final  PayoutMethodType type;
@override final  String providerName;
@override final  String accountHolder;
/// ex. « +22507 •• •• 03 04 », « •••• 9012 ».
@override final  String maskedDetails;
@override@JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) final  PayoutMethodStatus status;
@override@JsonKey() final  bool isDefault;
@override final  DateTime? verifiedAt;
@override final  DateTime createdAt;

/// Create a copy of PayoutMethod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutMethodCopyWith<_PayoutMethod> get copyWith => __$PayoutMethodCopyWithImpl<_PayoutMethod>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayoutMethodToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayoutMethod&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.maskedDetails, maskedDetails) || other.maskedDetails == maskedDetails)&&(identical(other.status, status) || other.status == status)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.verifiedAt, verifiedAt) || other.verifiedAt == verifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,providerName,accountHolder,maskedDetails,status,isDefault,verifiedAt,createdAt);

@override
String toString() {
  return 'PayoutMethod(id: $id, type: $type, providerName: $providerName, accountHolder: $accountHolder, maskedDetails: $maskedDetails, status: $status, isDefault: $isDefault, verifiedAt: $verifiedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PayoutMethodCopyWith<$Res> implements $PayoutMethodCopyWith<$Res> {
  factory _$PayoutMethodCopyWith(_PayoutMethod value, $Res Function(_PayoutMethod) _then) = __$PayoutMethodCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: PayoutMethodType.unknown) PayoutMethodType type, String providerName, String accountHolder, String maskedDetails,@JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) PayoutMethodStatus status, bool isDefault, DateTime? verifiedAt, DateTime createdAt
});




}
/// @nodoc
class __$PayoutMethodCopyWithImpl<$Res>
    implements _$PayoutMethodCopyWith<$Res> {
  __$PayoutMethodCopyWithImpl(this._self, this._then);

  final _PayoutMethod _self;
  final $Res Function(_PayoutMethod) _then;

/// Create a copy of PayoutMethod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? providerName = null,Object? accountHolder = null,Object? maskedDetails = null,Object? status = null,Object? isDefault = null,Object? verifiedAt = freezed,Object? createdAt = null,}) {
  return _then(_PayoutMethod(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PayoutMethodType,providerName: null == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,maskedDetails: null == maskedDetails ? _self.maskedDetails : maskedDetails // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayoutMethodStatus,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,verifiedAt: freezed == verifiedAt ? _self.verifiedAt : verifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$WithdrawalPayout {

 String? get type; String? get providerName; String? get accountHolder; String? get maskedDetails;
/// Create a copy of WithdrawalPayout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalPayoutCopyWith<WithdrawalPayout> get copyWith => _$WithdrawalPayoutCopyWithImpl<WithdrawalPayout>(this as WithdrawalPayout, _$identity);

  /// Serializes this WithdrawalPayout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalPayout&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.maskedDetails, maskedDetails) || other.maskedDetails == maskedDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,providerName,accountHolder,maskedDetails);

@override
String toString() {
  return 'WithdrawalPayout(type: $type, providerName: $providerName, accountHolder: $accountHolder, maskedDetails: $maskedDetails)';
}


}

/// @nodoc
abstract mixin class $WithdrawalPayoutCopyWith<$Res>  {
  factory $WithdrawalPayoutCopyWith(WithdrawalPayout value, $Res Function(WithdrawalPayout) _then) = _$WithdrawalPayoutCopyWithImpl;
@useResult
$Res call({
 String? type, String? providerName, String? accountHolder, String? maskedDetails
});




}
/// @nodoc
class _$WithdrawalPayoutCopyWithImpl<$Res>
    implements $WithdrawalPayoutCopyWith<$Res> {
  _$WithdrawalPayoutCopyWithImpl(this._self, this._then);

  final WithdrawalPayout _self;
  final $Res Function(WithdrawalPayout) _then;

/// Create a copy of WithdrawalPayout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = freezed,Object? providerName = freezed,Object? accountHolder = freezed,Object? maskedDetails = freezed,}) {
  return _then(_self.copyWith(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,accountHolder: freezed == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String?,maskedDetails: freezed == maskedDetails ? _self.maskedDetails : maskedDetails // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WithdrawalPayout].
extension WithdrawalPayoutPatterns on WithdrawalPayout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalPayout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalPayout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalPayout value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalPayout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalPayout value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalPayout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? type,  String? providerName,  String? accountHolder,  String? maskedDetails)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalPayout() when $default != null:
return $default(_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? type,  String? providerName,  String? accountHolder,  String? maskedDetails)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalPayout():
return $default(_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? type,  String? providerName,  String? accountHolder,  String? maskedDetails)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalPayout() when $default != null:
return $default(_that.type,_that.providerName,_that.accountHolder,_that.maskedDetails);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WithdrawalPayout extends WithdrawalPayout {
  const _WithdrawalPayout({this.type, this.providerName, this.accountHolder, this.maskedDetails}): super._();
  factory _WithdrawalPayout.fromJson(Map<String, dynamic> json) => _$WithdrawalPayoutFromJson(json);

@override final  String? type;
@override final  String? providerName;
@override final  String? accountHolder;
@override final  String? maskedDetails;

/// Create a copy of WithdrawalPayout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalPayoutCopyWith<_WithdrawalPayout> get copyWith => __$WithdrawalPayoutCopyWithImpl<_WithdrawalPayout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalPayoutToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalPayout&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.maskedDetails, maskedDetails) || other.maskedDetails == maskedDetails));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,providerName,accountHolder,maskedDetails);

@override
String toString() {
  return 'WithdrawalPayout(type: $type, providerName: $providerName, accountHolder: $accountHolder, maskedDetails: $maskedDetails)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalPayoutCopyWith<$Res> implements $WithdrawalPayoutCopyWith<$Res> {
  factory _$WithdrawalPayoutCopyWith(_WithdrawalPayout value, $Res Function(_WithdrawalPayout) _then) = __$WithdrawalPayoutCopyWithImpl;
@override @useResult
$Res call({
 String? type, String? providerName, String? accountHolder, String? maskedDetails
});




}
/// @nodoc
class __$WithdrawalPayoutCopyWithImpl<$Res>
    implements _$WithdrawalPayoutCopyWith<$Res> {
  __$WithdrawalPayoutCopyWithImpl(this._self, this._then);

  final _WithdrawalPayout _self;
  final $Res Function(_WithdrawalPayout) _then;

/// Create a copy of WithdrawalPayout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = freezed,Object? providerName = freezed,Object? accountHolder = freezed,Object? maskedDetails = freezed,}) {
  return _then(_WithdrawalPayout(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,accountHolder: freezed == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String?,maskedDetails: freezed == maskedDetails ? _self.maskedDetails : maskedDetails // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Withdrawal {

 String get id;/// RET-2026-XXXXXX
 String get reference; int get amount;@JsonKey(unknownEnumValue: WithdrawalStatus.unknown) WithdrawalStatus get status; WithdrawalPayout get payoutMethod;/// Référence du transfert (retrait effectué).
 String? get externalReference; String? get failureReason; String? get note; DateTime get createdAt; DateTime? get processingAt; DateTime? get completedAt; DateTime? get closedAt;
/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalCopyWith<Withdrawal> get copyWith => _$WithdrawalCopyWithImpl<Withdrawal>(this as Withdrawal, _$identity);

  /// Serializes this Withdrawal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Withdrawal&&(identical(other.id, id) || other.id == id)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.payoutMethod, payoutMethod) || other.payoutMethod == payoutMethod)&&(identical(other.externalReference, externalReference) || other.externalReference == externalReference)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.processingAt, processingAt) || other.processingAt == processingAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reference,amount,status,payoutMethod,externalReference,failureReason,note,createdAt,processingAt,completedAt,closedAt);

@override
String toString() {
  return 'Withdrawal(id: $id, reference: $reference, amount: $amount, status: $status, payoutMethod: $payoutMethod, externalReference: $externalReference, failureReason: $failureReason, note: $note, createdAt: $createdAt, processingAt: $processingAt, completedAt: $completedAt, closedAt: $closedAt)';
}


}

/// @nodoc
abstract mixin class $WithdrawalCopyWith<$Res>  {
  factory $WithdrawalCopyWith(Withdrawal value, $Res Function(Withdrawal) _then) = _$WithdrawalCopyWithImpl;
@useResult
$Res call({
 String id, String reference, int amount,@JsonKey(unknownEnumValue: WithdrawalStatus.unknown) WithdrawalStatus status, WithdrawalPayout payoutMethod, String? externalReference, String? failureReason, String? note, DateTime createdAt, DateTime? processingAt, DateTime? completedAt, DateTime? closedAt
});


$WithdrawalPayoutCopyWith<$Res> get payoutMethod;

}
/// @nodoc
class _$WithdrawalCopyWithImpl<$Res>
    implements $WithdrawalCopyWith<$Res> {
  _$WithdrawalCopyWithImpl(this._self, this._then);

  final Withdrawal _self;
  final $Res Function(Withdrawal) _then;

/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reference = null,Object? amount = null,Object? status = null,Object? payoutMethod = null,Object? externalReference = freezed,Object? failureReason = freezed,Object? note = freezed,Object? createdAt = null,Object? processingAt = freezed,Object? completedAt = freezed,Object? closedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WithdrawalStatus,payoutMethod: null == payoutMethod ? _self.payoutMethod : payoutMethod // ignore: cast_nullable_to_non_nullable
as WithdrawalPayout,externalReference: freezed == externalReference ? _self.externalReference : externalReference // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,processingAt: freezed == processingAt ? _self.processingAt : processingAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalPayoutCopyWith<$Res> get payoutMethod {
  
  return $WithdrawalPayoutCopyWith<$Res>(_self.payoutMethod, (value) {
    return _then(_self.copyWith(payoutMethod: value));
  });
}
}


/// Adds pattern-matching-related methods to [Withdrawal].
extension WithdrawalPatterns on Withdrawal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Withdrawal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Withdrawal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Withdrawal value)  $default,){
final _that = this;
switch (_that) {
case _Withdrawal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Withdrawal value)?  $default,){
final _that = this;
switch (_that) {
case _Withdrawal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reference,  int amount, @JsonKey(unknownEnumValue: WithdrawalStatus.unknown)  WithdrawalStatus status,  WithdrawalPayout payoutMethod,  String? externalReference,  String? failureReason,  String? note,  DateTime createdAt,  DateTime? processingAt,  DateTime? completedAt,  DateTime? closedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Withdrawal() when $default != null:
return $default(_that.id,_that.reference,_that.amount,_that.status,_that.payoutMethod,_that.externalReference,_that.failureReason,_that.note,_that.createdAt,_that.processingAt,_that.completedAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reference,  int amount, @JsonKey(unknownEnumValue: WithdrawalStatus.unknown)  WithdrawalStatus status,  WithdrawalPayout payoutMethod,  String? externalReference,  String? failureReason,  String? note,  DateTime createdAt,  DateTime? processingAt,  DateTime? completedAt,  DateTime? closedAt)  $default,) {final _that = this;
switch (_that) {
case _Withdrawal():
return $default(_that.id,_that.reference,_that.amount,_that.status,_that.payoutMethod,_that.externalReference,_that.failureReason,_that.note,_that.createdAt,_that.processingAt,_that.completedAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reference,  int amount, @JsonKey(unknownEnumValue: WithdrawalStatus.unknown)  WithdrawalStatus status,  WithdrawalPayout payoutMethod,  String? externalReference,  String? failureReason,  String? note,  DateTime createdAt,  DateTime? processingAt,  DateTime? completedAt,  DateTime? closedAt)?  $default,) {final _that = this;
switch (_that) {
case _Withdrawal() when $default != null:
return $default(_that.id,_that.reference,_that.amount,_that.status,_that.payoutMethod,_that.externalReference,_that.failureReason,_that.note,_that.createdAt,_that.processingAt,_that.completedAt,_that.closedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Withdrawal implements Withdrawal {
  const _Withdrawal({required this.id, required this.reference, required this.amount, @JsonKey(unknownEnumValue: WithdrawalStatus.unknown) required this.status, this.payoutMethod = const WithdrawalPayout(), this.externalReference, this.failureReason, this.note, required this.createdAt, this.processingAt, this.completedAt, this.closedAt});
  factory _Withdrawal.fromJson(Map<String, dynamic> json) => _$WithdrawalFromJson(json);

@override final  String id;
/// RET-2026-XXXXXX
@override final  String reference;
@override final  int amount;
@override@JsonKey(unknownEnumValue: WithdrawalStatus.unknown) final  WithdrawalStatus status;
@override@JsonKey() final  WithdrawalPayout payoutMethod;
/// Référence du transfert (retrait effectué).
@override final  String? externalReference;
@override final  String? failureReason;
@override final  String? note;
@override final  DateTime createdAt;
@override final  DateTime? processingAt;
@override final  DateTime? completedAt;
@override final  DateTime? closedAt;

/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalCopyWith<_Withdrawal> get copyWith => __$WithdrawalCopyWithImpl<_Withdrawal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Withdrawal&&(identical(other.id, id) || other.id == id)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.status, status) || other.status == status)&&(identical(other.payoutMethod, payoutMethod) || other.payoutMethod == payoutMethod)&&(identical(other.externalReference, externalReference) || other.externalReference == externalReference)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.processingAt, processingAt) || other.processingAt == processingAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reference,amount,status,payoutMethod,externalReference,failureReason,note,createdAt,processingAt,completedAt,closedAt);

@override
String toString() {
  return 'Withdrawal(id: $id, reference: $reference, amount: $amount, status: $status, payoutMethod: $payoutMethod, externalReference: $externalReference, failureReason: $failureReason, note: $note, createdAt: $createdAt, processingAt: $processingAt, completedAt: $completedAt, closedAt: $closedAt)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalCopyWith<$Res> implements $WithdrawalCopyWith<$Res> {
  factory _$WithdrawalCopyWith(_Withdrawal value, $Res Function(_Withdrawal) _then) = __$WithdrawalCopyWithImpl;
@override @useResult
$Res call({
 String id, String reference, int amount,@JsonKey(unknownEnumValue: WithdrawalStatus.unknown) WithdrawalStatus status, WithdrawalPayout payoutMethod, String? externalReference, String? failureReason, String? note, DateTime createdAt, DateTime? processingAt, DateTime? completedAt, DateTime? closedAt
});


@override $WithdrawalPayoutCopyWith<$Res> get payoutMethod;

}
/// @nodoc
class __$WithdrawalCopyWithImpl<$Res>
    implements _$WithdrawalCopyWith<$Res> {
  __$WithdrawalCopyWithImpl(this._self, this._then);

  final _Withdrawal _self;
  final $Res Function(_Withdrawal) _then;

/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reference = null,Object? amount = null,Object? status = null,Object? payoutMethod = null,Object? externalReference = freezed,Object? failureReason = freezed,Object? note = freezed,Object? createdAt = null,Object? processingAt = freezed,Object? completedAt = freezed,Object? closedAt = freezed,}) {
  return _then(_Withdrawal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WithdrawalStatus,payoutMethod: null == payoutMethod ? _self.payoutMethod : payoutMethod // ignore: cast_nullable_to_non_nullable
as WithdrawalPayout,externalReference: freezed == externalReference ? _self.externalReference : externalReference // ignore: cast_nullable_to_non_nullable
as String?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,processingAt: freezed == processingAt ? _self.processingAt : processingAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Withdrawal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalPayoutCopyWith<$Res> get payoutMethod {
  
  return $WithdrawalPayoutCopyWith<$Res>(_self.payoutMethod, (value) {
    return _then(_self.copyWith(payoutMethod: value));
  });
}
}

// dart format on
