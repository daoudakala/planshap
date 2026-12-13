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
mixin _$RankedItem {

 String? get id; String get label; int get value; int? get secondary;
/// Create a copy of RankedItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RankedItemCopyWith<RankedItem> get copyWith => _$RankedItemCopyWithImpl<RankedItem>(this as RankedItem, _$identity);

  /// Serializes this RankedItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RankedItem&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.secondary, secondary) || other.secondary == secondary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,value,secondary);

@override
String toString() {
  return 'RankedItem(id: $id, label: $label, value: $value, secondary: $secondary)';
}


}

/// @nodoc
abstract mixin class $RankedItemCopyWith<$Res>  {
  factory $RankedItemCopyWith(RankedItem value, $Res Function(RankedItem) _then) = _$RankedItemCopyWithImpl;
@useResult
$Res call({
 String? id, String label, int value, int? secondary
});




}
/// @nodoc
class _$RankedItemCopyWithImpl<$Res>
    implements $RankedItemCopyWith<$Res> {
  _$RankedItemCopyWithImpl(this._self, this._then);

  final RankedItem _self;
  final $Res Function(RankedItem) _then;

/// Create a copy of RankedItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? label = null,Object? value = null,Object? secondary = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RankedItem].
extension RankedItemPatterns on RankedItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RankedItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RankedItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RankedItem value)  $default,){
final _that = this;
switch (_that) {
case _RankedItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RankedItem value)?  $default,){
final _that = this;
switch (_that) {
case _RankedItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String label,  int value,  int? secondary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RankedItem() when $default != null:
return $default(_that.id,_that.label,_that.value,_that.secondary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String label,  int value,  int? secondary)  $default,) {final _that = this;
switch (_that) {
case _RankedItem():
return $default(_that.id,_that.label,_that.value,_that.secondary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String label,  int value,  int? secondary)?  $default,) {final _that = this;
switch (_that) {
case _RankedItem() when $default != null:
return $default(_that.id,_that.label,_that.value,_that.secondary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RankedItem implements RankedItem {
  const _RankedItem({this.id, required this.label, this.value = 0, this.secondary});
  factory _RankedItem.fromJson(Map<String, dynamic> json) => _$RankedItemFromJson(json);

@override final  String? id;
@override final  String label;
@override@JsonKey() final  int value;
@override final  int? secondary;

/// Create a copy of RankedItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RankedItemCopyWith<_RankedItem> get copyWith => __$RankedItemCopyWithImpl<_RankedItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RankedItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RankedItem&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.secondary, secondary) || other.secondary == secondary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,value,secondary);

@override
String toString() {
  return 'RankedItem(id: $id, label: $label, value: $value, secondary: $secondary)';
}


}

/// @nodoc
abstract mixin class _$RankedItemCopyWith<$Res> implements $RankedItemCopyWith<$Res> {
  factory _$RankedItemCopyWith(_RankedItem value, $Res Function(_RankedItem) _then) = __$RankedItemCopyWithImpl;
@override @useResult
$Res call({
 String? id, String label, int value, int? secondary
});




}
/// @nodoc
class __$RankedItemCopyWithImpl<$Res>
    implements _$RankedItemCopyWith<$Res> {
  __$RankedItemCopyWithImpl(this._self, this._then);

  final _RankedItem _self;
  final $Res Function(_RankedItem) _then;

/// Create a copy of RankedItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? label = null,Object? value = null,Object? secondary = freezed,}) {
  return _then(_RankedItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,secondary: freezed == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$AdminDailyPoint {

 DateTime get day; int get signups; int get ticketsSold;/// Ventes brutes (FCFA).
 int get revenue;
/// Create a copy of AdminDailyPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDailyPointCopyWith<AdminDailyPoint> get copyWith => _$AdminDailyPointCopyWithImpl<AdminDailyPoint>(this as AdminDailyPoint, _$identity);

  /// Serializes this AdminDailyPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDailyPoint&&(identical(other.day, day) || other.day == day)&&(identical(other.signups, signups) || other.signups == signups)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,signups,ticketsSold,revenue);

@override
String toString() {
  return 'AdminDailyPoint(day: $day, signups: $signups, ticketsSold: $ticketsSold, revenue: $revenue)';
}


}

/// @nodoc
abstract mixin class $AdminDailyPointCopyWith<$Res>  {
  factory $AdminDailyPointCopyWith(AdminDailyPoint value, $Res Function(AdminDailyPoint) _then) = _$AdminDailyPointCopyWithImpl;
@useResult
$Res call({
 DateTime day, int signups, int ticketsSold, int revenue
});




}
/// @nodoc
class _$AdminDailyPointCopyWithImpl<$Res>
    implements $AdminDailyPointCopyWith<$Res> {
  _$AdminDailyPointCopyWithImpl(this._self, this._then);

  final AdminDailyPoint _self;
  final $Res Function(AdminDailyPoint) _then;

/// Create a copy of AdminDailyPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? signups = null,Object? ticketsSold = null,Object? revenue = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,signups: null == signups ? _self.signups : signups // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminDailyPoint].
extension AdminDailyPointPatterns on AdminDailyPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDailyPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDailyPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDailyPoint value)  $default,){
final _that = this;
switch (_that) {
case _AdminDailyPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDailyPoint value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDailyPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  int signups,  int ticketsSold,  int revenue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDailyPoint() when $default != null:
return $default(_that.day,_that.signups,_that.ticketsSold,_that.revenue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  int signups,  int ticketsSold,  int revenue)  $default,) {final _that = this;
switch (_that) {
case _AdminDailyPoint():
return $default(_that.day,_that.signups,_that.ticketsSold,_that.revenue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  int signups,  int ticketsSold,  int revenue)?  $default,) {final _that = this;
switch (_that) {
case _AdminDailyPoint() when $default != null:
return $default(_that.day,_that.signups,_that.ticketsSold,_that.revenue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDailyPoint implements AdminDailyPoint {
  const _AdminDailyPoint({required this.day, this.signups = 0, this.ticketsSold = 0, this.revenue = 0});
  factory _AdminDailyPoint.fromJson(Map<String, dynamic> json) => _$AdminDailyPointFromJson(json);

@override final  DateTime day;
@override@JsonKey() final  int signups;
@override@JsonKey() final  int ticketsSold;
/// Ventes brutes (FCFA).
@override@JsonKey() final  int revenue;

/// Create a copy of AdminDailyPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDailyPointCopyWith<_AdminDailyPoint> get copyWith => __$AdminDailyPointCopyWithImpl<_AdminDailyPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDailyPointToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDailyPoint&&(identical(other.day, day) || other.day == day)&&(identical(other.signups, signups) || other.signups == signups)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,signups,ticketsSold,revenue);

@override
String toString() {
  return 'AdminDailyPoint(day: $day, signups: $signups, ticketsSold: $ticketsSold, revenue: $revenue)';
}


}

/// @nodoc
abstract mixin class _$AdminDailyPointCopyWith<$Res> implements $AdminDailyPointCopyWith<$Res> {
  factory _$AdminDailyPointCopyWith(_AdminDailyPoint value, $Res Function(_AdminDailyPoint) _then) = __$AdminDailyPointCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, int signups, int ticketsSold, int revenue
});




}
/// @nodoc
class __$AdminDailyPointCopyWithImpl<$Res>
    implements _$AdminDailyPointCopyWith<$Res> {
  __$AdminDailyPointCopyWithImpl(this._self, this._then);

  final _AdminDailyPoint _self;
  final $Res Function(_AdminDailyPoint) _then;

/// Create a copy of AdminDailyPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? signups = null,Object? ticketsSold = null,Object? revenue = null,}) {
  return _then(_AdminDailyPoint(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,signups: null == signups ? _self.signups : signups // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AdminOverview {

 int get periodDays;// Plateforme (totaux actuels, sauf nouveaux et actifs : sur la période)
 int get usersTotal; int get usersNew; int get usersActive; int get organizersTotal;/// Organisateurs actifs autorisés à vendre (niveau 4).
 int get organizersSelling; int get spacesPublished; int get eventsUpcoming; int get citiesCovered;// Argent, sur la période (grand livre)
 int get ticketsSold; int get grossSales;/// Commissions PLAN SHAP, nettes des commissions rendues aux remboursements.
 int get commissions; int get successfulPayments;/// Montant des retraits effectués sur la période (FCFA).
 int get withdrawalsCompleted;/// Nombre de retraits en attente ou en traitement (à l'instant).
 int get withdrawalsPending; List<RankedItem> get topCategories; List<RankedItem> get topSpaces; List<RankedItem> get topEvents; List<RankedItem> get popularSearches; List<AdminDailyPoint> get daily;
/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminOverviewCopyWith<AdminOverview> get copyWith => _$AdminOverviewCopyWithImpl<AdminOverview>(this as AdminOverview, _$identity);

  /// Serializes this AdminOverview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminOverview&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.usersTotal, usersTotal) || other.usersTotal == usersTotal)&&(identical(other.usersNew, usersNew) || other.usersNew == usersNew)&&(identical(other.usersActive, usersActive) || other.usersActive == usersActive)&&(identical(other.organizersTotal, organizersTotal) || other.organizersTotal == organizersTotal)&&(identical(other.organizersSelling, organizersSelling) || other.organizersSelling == organizersSelling)&&(identical(other.spacesPublished, spacesPublished) || other.spacesPublished == spacesPublished)&&(identical(other.eventsUpcoming, eventsUpcoming) || other.eventsUpcoming == eventsUpcoming)&&(identical(other.citiesCovered, citiesCovered) || other.citiesCovered == citiesCovered)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commissions, commissions) || other.commissions == commissions)&&(identical(other.successfulPayments, successfulPayments) || other.successfulPayments == successfulPayments)&&(identical(other.withdrawalsCompleted, withdrawalsCompleted) || other.withdrawalsCompleted == withdrawalsCompleted)&&(identical(other.withdrawalsPending, withdrawalsPending) || other.withdrawalsPending == withdrawalsPending)&&const DeepCollectionEquality().equals(other.topCategories, topCategories)&&const DeepCollectionEquality().equals(other.topSpaces, topSpaces)&&const DeepCollectionEquality().equals(other.topEvents, topEvents)&&const DeepCollectionEquality().equals(other.popularSearches, popularSearches)&&const DeepCollectionEquality().equals(other.daily, daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,periodDays,usersTotal,usersNew,usersActive,organizersTotal,organizersSelling,spacesPublished,eventsUpcoming,citiesCovered,ticketsSold,grossSales,commissions,successfulPayments,withdrawalsCompleted,withdrawalsPending,const DeepCollectionEquality().hash(topCategories),const DeepCollectionEquality().hash(topSpaces),const DeepCollectionEquality().hash(topEvents),const DeepCollectionEquality().hash(popularSearches),const DeepCollectionEquality().hash(daily)]);

@override
String toString() {
  return 'AdminOverview(periodDays: $periodDays, usersTotal: $usersTotal, usersNew: $usersNew, usersActive: $usersActive, organizersTotal: $organizersTotal, organizersSelling: $organizersSelling, spacesPublished: $spacesPublished, eventsUpcoming: $eventsUpcoming, citiesCovered: $citiesCovered, ticketsSold: $ticketsSold, grossSales: $grossSales, commissions: $commissions, successfulPayments: $successfulPayments, withdrawalsCompleted: $withdrawalsCompleted, withdrawalsPending: $withdrawalsPending, topCategories: $topCategories, topSpaces: $topSpaces, topEvents: $topEvents, popularSearches: $popularSearches, daily: $daily)';
}


}

/// @nodoc
abstract mixin class $AdminOverviewCopyWith<$Res>  {
  factory $AdminOverviewCopyWith(AdminOverview value, $Res Function(AdminOverview) _then) = _$AdminOverviewCopyWithImpl;
@useResult
$Res call({
 int periodDays, int usersTotal, int usersNew, int usersActive, int organizersTotal, int organizersSelling, int spacesPublished, int eventsUpcoming, int citiesCovered, int ticketsSold, int grossSales, int commissions, int successfulPayments, int withdrawalsCompleted, int withdrawalsPending, List<RankedItem> topCategories, List<RankedItem> topSpaces, List<RankedItem> topEvents, List<RankedItem> popularSearches, List<AdminDailyPoint> daily
});




}
/// @nodoc
class _$AdminOverviewCopyWithImpl<$Res>
    implements $AdminOverviewCopyWith<$Res> {
  _$AdminOverviewCopyWithImpl(this._self, this._then);

  final AdminOverview _self;
  final $Res Function(AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? periodDays = null,Object? usersTotal = null,Object? usersNew = null,Object? usersActive = null,Object? organizersTotal = null,Object? organizersSelling = null,Object? spacesPublished = null,Object? eventsUpcoming = null,Object? citiesCovered = null,Object? ticketsSold = null,Object? grossSales = null,Object? commissions = null,Object? successfulPayments = null,Object? withdrawalsCompleted = null,Object? withdrawalsPending = null,Object? topCategories = null,Object? topSpaces = null,Object? topEvents = null,Object? popularSearches = null,Object? daily = null,}) {
  return _then(_self.copyWith(
periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,usersTotal: null == usersTotal ? _self.usersTotal : usersTotal // ignore: cast_nullable_to_non_nullable
as int,usersNew: null == usersNew ? _self.usersNew : usersNew // ignore: cast_nullable_to_non_nullable
as int,usersActive: null == usersActive ? _self.usersActive : usersActive // ignore: cast_nullable_to_non_nullable
as int,organizersTotal: null == organizersTotal ? _self.organizersTotal : organizersTotal // ignore: cast_nullable_to_non_nullable
as int,organizersSelling: null == organizersSelling ? _self.organizersSelling : organizersSelling // ignore: cast_nullable_to_non_nullable
as int,spacesPublished: null == spacesPublished ? _self.spacesPublished : spacesPublished // ignore: cast_nullable_to_non_nullable
as int,eventsUpcoming: null == eventsUpcoming ? _self.eventsUpcoming : eventsUpcoming // ignore: cast_nullable_to_non_nullable
as int,citiesCovered: null == citiesCovered ? _self.citiesCovered : citiesCovered // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commissions: null == commissions ? _self.commissions : commissions // ignore: cast_nullable_to_non_nullable
as int,successfulPayments: null == successfulPayments ? _self.successfulPayments : successfulPayments // ignore: cast_nullable_to_non_nullable
as int,withdrawalsCompleted: null == withdrawalsCompleted ? _self.withdrawalsCompleted : withdrawalsCompleted // ignore: cast_nullable_to_non_nullable
as int,withdrawalsPending: null == withdrawalsPending ? _self.withdrawalsPending : withdrawalsPending // ignore: cast_nullable_to_non_nullable
as int,topCategories: null == topCategories ? _self.topCategories : topCategories // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,topSpaces: null == topSpaces ? _self.topSpaces : topSpaces // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,topEvents: null == topEvents ? _self.topEvents : topEvents // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,popularSearches: null == popularSearches ? _self.popularSearches : popularSearches // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<AdminDailyPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminOverview].
extension AdminOverviewPatterns on AdminOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminOverview value)  $default,){
final _that = this;
switch (_that) {
case _AdminOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminOverview value)?  $default,){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int periodDays,  int usersTotal,  int usersNew,  int usersActive,  int organizersTotal,  int organizersSelling,  int spacesPublished,  int eventsUpcoming,  int citiesCovered,  int ticketsSold,  int grossSales,  int commissions,  int successfulPayments,  int withdrawalsCompleted,  int withdrawalsPending,  List<RankedItem> topCategories,  List<RankedItem> topSpaces,  List<RankedItem> topEvents,  List<RankedItem> popularSearches,  List<AdminDailyPoint> daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.periodDays,_that.usersTotal,_that.usersNew,_that.usersActive,_that.organizersTotal,_that.organizersSelling,_that.spacesPublished,_that.eventsUpcoming,_that.citiesCovered,_that.ticketsSold,_that.grossSales,_that.commissions,_that.successfulPayments,_that.withdrawalsCompleted,_that.withdrawalsPending,_that.topCategories,_that.topSpaces,_that.topEvents,_that.popularSearches,_that.daily);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int periodDays,  int usersTotal,  int usersNew,  int usersActive,  int organizersTotal,  int organizersSelling,  int spacesPublished,  int eventsUpcoming,  int citiesCovered,  int ticketsSold,  int grossSales,  int commissions,  int successfulPayments,  int withdrawalsCompleted,  int withdrawalsPending,  List<RankedItem> topCategories,  List<RankedItem> topSpaces,  List<RankedItem> topEvents,  List<RankedItem> popularSearches,  List<AdminDailyPoint> daily)  $default,) {final _that = this;
switch (_that) {
case _AdminOverview():
return $default(_that.periodDays,_that.usersTotal,_that.usersNew,_that.usersActive,_that.organizersTotal,_that.organizersSelling,_that.spacesPublished,_that.eventsUpcoming,_that.citiesCovered,_that.ticketsSold,_that.grossSales,_that.commissions,_that.successfulPayments,_that.withdrawalsCompleted,_that.withdrawalsPending,_that.topCategories,_that.topSpaces,_that.topEvents,_that.popularSearches,_that.daily);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int periodDays,  int usersTotal,  int usersNew,  int usersActive,  int organizersTotal,  int organizersSelling,  int spacesPublished,  int eventsUpcoming,  int citiesCovered,  int ticketsSold,  int grossSales,  int commissions,  int successfulPayments,  int withdrawalsCompleted,  int withdrawalsPending,  List<RankedItem> topCategories,  List<RankedItem> topSpaces,  List<RankedItem> topEvents,  List<RankedItem> popularSearches,  List<AdminDailyPoint> daily)?  $default,) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.periodDays,_that.usersTotal,_that.usersNew,_that.usersActive,_that.organizersTotal,_that.organizersSelling,_that.spacesPublished,_that.eventsUpcoming,_that.citiesCovered,_that.ticketsSold,_that.grossSales,_that.commissions,_that.successfulPayments,_that.withdrawalsCompleted,_that.withdrawalsPending,_that.topCategories,_that.topSpaces,_that.topEvents,_that.popularSearches,_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminOverview implements AdminOverview {
  const _AdminOverview({required this.periodDays, this.usersTotal = 0, this.usersNew = 0, this.usersActive = 0, this.organizersTotal = 0, this.organizersSelling = 0, this.spacesPublished = 0, this.eventsUpcoming = 0, this.citiesCovered = 0, this.ticketsSold = 0, this.grossSales = 0, this.commissions = 0, this.successfulPayments = 0, this.withdrawalsCompleted = 0, this.withdrawalsPending = 0, final  List<RankedItem> topCategories = const <RankedItem>[], final  List<RankedItem> topSpaces = const <RankedItem>[], final  List<RankedItem> topEvents = const <RankedItem>[], final  List<RankedItem> popularSearches = const <RankedItem>[], final  List<AdminDailyPoint> daily = const <AdminDailyPoint>[]}): _topCategories = topCategories,_topSpaces = topSpaces,_topEvents = topEvents,_popularSearches = popularSearches,_daily = daily;
  factory _AdminOverview.fromJson(Map<String, dynamic> json) => _$AdminOverviewFromJson(json);

@override final  int periodDays;
// Plateforme (totaux actuels, sauf nouveaux et actifs : sur la période)
@override@JsonKey() final  int usersTotal;
@override@JsonKey() final  int usersNew;
@override@JsonKey() final  int usersActive;
@override@JsonKey() final  int organizersTotal;
/// Organisateurs actifs autorisés à vendre (niveau 4).
@override@JsonKey() final  int organizersSelling;
@override@JsonKey() final  int spacesPublished;
@override@JsonKey() final  int eventsUpcoming;
@override@JsonKey() final  int citiesCovered;
// Argent, sur la période (grand livre)
@override@JsonKey() final  int ticketsSold;
@override@JsonKey() final  int grossSales;
/// Commissions PLAN SHAP, nettes des commissions rendues aux remboursements.
@override@JsonKey() final  int commissions;
@override@JsonKey() final  int successfulPayments;
/// Montant des retraits effectués sur la période (FCFA).
@override@JsonKey() final  int withdrawalsCompleted;
/// Nombre de retraits en attente ou en traitement (à l'instant).
@override@JsonKey() final  int withdrawalsPending;
 final  List<RankedItem> _topCategories;
@override@JsonKey() List<RankedItem> get topCategories {
  if (_topCategories is EqualUnmodifiableListView) return _topCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topCategories);
}

 final  List<RankedItem> _topSpaces;
@override@JsonKey() List<RankedItem> get topSpaces {
  if (_topSpaces is EqualUnmodifiableListView) return _topSpaces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topSpaces);
}

 final  List<RankedItem> _topEvents;
@override@JsonKey() List<RankedItem> get topEvents {
  if (_topEvents is EqualUnmodifiableListView) return _topEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topEvents);
}

 final  List<RankedItem> _popularSearches;
@override@JsonKey() List<RankedItem> get popularSearches {
  if (_popularSearches is EqualUnmodifiableListView) return _popularSearches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_popularSearches);
}

 final  List<AdminDailyPoint> _daily;
@override@JsonKey() List<AdminDailyPoint> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}


/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminOverviewCopyWith<_AdminOverview> get copyWith => __$AdminOverviewCopyWithImpl<_AdminOverview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminOverviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminOverview&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.usersTotal, usersTotal) || other.usersTotal == usersTotal)&&(identical(other.usersNew, usersNew) || other.usersNew == usersNew)&&(identical(other.usersActive, usersActive) || other.usersActive == usersActive)&&(identical(other.organizersTotal, organizersTotal) || other.organizersTotal == organizersTotal)&&(identical(other.organizersSelling, organizersSelling) || other.organizersSelling == organizersSelling)&&(identical(other.spacesPublished, spacesPublished) || other.spacesPublished == spacesPublished)&&(identical(other.eventsUpcoming, eventsUpcoming) || other.eventsUpcoming == eventsUpcoming)&&(identical(other.citiesCovered, citiesCovered) || other.citiesCovered == citiesCovered)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.commissions, commissions) || other.commissions == commissions)&&(identical(other.successfulPayments, successfulPayments) || other.successfulPayments == successfulPayments)&&(identical(other.withdrawalsCompleted, withdrawalsCompleted) || other.withdrawalsCompleted == withdrawalsCompleted)&&(identical(other.withdrawalsPending, withdrawalsPending) || other.withdrawalsPending == withdrawalsPending)&&const DeepCollectionEquality().equals(other._topCategories, _topCategories)&&const DeepCollectionEquality().equals(other._topSpaces, _topSpaces)&&const DeepCollectionEquality().equals(other._topEvents, _topEvents)&&const DeepCollectionEquality().equals(other._popularSearches, _popularSearches)&&const DeepCollectionEquality().equals(other._daily, _daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,periodDays,usersTotal,usersNew,usersActive,organizersTotal,organizersSelling,spacesPublished,eventsUpcoming,citiesCovered,ticketsSold,grossSales,commissions,successfulPayments,withdrawalsCompleted,withdrawalsPending,const DeepCollectionEquality().hash(_topCategories),const DeepCollectionEquality().hash(_topSpaces),const DeepCollectionEquality().hash(_topEvents),const DeepCollectionEquality().hash(_popularSearches),const DeepCollectionEquality().hash(_daily)]);

@override
String toString() {
  return 'AdminOverview(periodDays: $periodDays, usersTotal: $usersTotal, usersNew: $usersNew, usersActive: $usersActive, organizersTotal: $organizersTotal, organizersSelling: $organizersSelling, spacesPublished: $spacesPublished, eventsUpcoming: $eventsUpcoming, citiesCovered: $citiesCovered, ticketsSold: $ticketsSold, grossSales: $grossSales, commissions: $commissions, successfulPayments: $successfulPayments, withdrawalsCompleted: $withdrawalsCompleted, withdrawalsPending: $withdrawalsPending, topCategories: $topCategories, topSpaces: $topSpaces, topEvents: $topEvents, popularSearches: $popularSearches, daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$AdminOverviewCopyWith<$Res> implements $AdminOverviewCopyWith<$Res> {
  factory _$AdminOverviewCopyWith(_AdminOverview value, $Res Function(_AdminOverview) _then) = __$AdminOverviewCopyWithImpl;
@override @useResult
$Res call({
 int periodDays, int usersTotal, int usersNew, int usersActive, int organizersTotal, int organizersSelling, int spacesPublished, int eventsUpcoming, int citiesCovered, int ticketsSold, int grossSales, int commissions, int successfulPayments, int withdrawalsCompleted, int withdrawalsPending, List<RankedItem> topCategories, List<RankedItem> topSpaces, List<RankedItem> topEvents, List<RankedItem> popularSearches, List<AdminDailyPoint> daily
});




}
/// @nodoc
class __$AdminOverviewCopyWithImpl<$Res>
    implements _$AdminOverviewCopyWith<$Res> {
  __$AdminOverviewCopyWithImpl(this._self, this._then);

  final _AdminOverview _self;
  final $Res Function(_AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? periodDays = null,Object? usersTotal = null,Object? usersNew = null,Object? usersActive = null,Object? organizersTotal = null,Object? organizersSelling = null,Object? spacesPublished = null,Object? eventsUpcoming = null,Object? citiesCovered = null,Object? ticketsSold = null,Object? grossSales = null,Object? commissions = null,Object? successfulPayments = null,Object? withdrawalsCompleted = null,Object? withdrawalsPending = null,Object? topCategories = null,Object? topSpaces = null,Object? topEvents = null,Object? popularSearches = null,Object? daily = null,}) {
  return _then(_AdminOverview(
periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,usersTotal: null == usersTotal ? _self.usersTotal : usersTotal // ignore: cast_nullable_to_non_nullable
as int,usersNew: null == usersNew ? _self.usersNew : usersNew // ignore: cast_nullable_to_non_nullable
as int,usersActive: null == usersActive ? _self.usersActive : usersActive // ignore: cast_nullable_to_non_nullable
as int,organizersTotal: null == organizersTotal ? _self.organizersTotal : organizersTotal // ignore: cast_nullable_to_non_nullable
as int,organizersSelling: null == organizersSelling ? _self.organizersSelling : organizersSelling // ignore: cast_nullable_to_non_nullable
as int,spacesPublished: null == spacesPublished ? _self.spacesPublished : spacesPublished // ignore: cast_nullable_to_non_nullable
as int,eventsUpcoming: null == eventsUpcoming ? _self.eventsUpcoming : eventsUpcoming // ignore: cast_nullable_to_non_nullable
as int,citiesCovered: null == citiesCovered ? _self.citiesCovered : citiesCovered // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,grossSales: null == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as int,commissions: null == commissions ? _self.commissions : commissions // ignore: cast_nullable_to_non_nullable
as int,successfulPayments: null == successfulPayments ? _self.successfulPayments : successfulPayments // ignore: cast_nullable_to_non_nullable
as int,withdrawalsCompleted: null == withdrawalsCompleted ? _self.withdrawalsCompleted : withdrawalsCompleted // ignore: cast_nullable_to_non_nullable
as int,withdrawalsPending: null == withdrawalsPending ? _self.withdrawalsPending : withdrawalsPending // ignore: cast_nullable_to_non_nullable
as int,topCategories: null == topCategories ? _self._topCategories : topCategories // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,topSpaces: null == topSpaces ? _self._topSpaces : topSpaces // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,topEvents: null == topEvents ? _self._topEvents : topEvents // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,popularSearches: null == popularSearches ? _self._popularSearches : popularSearches // ignore: cast_nullable_to_non_nullable
as List<RankedItem>,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<AdminDailyPoint>,
  ));
}


}


/// @nodoc
mixin _$SpaceManagerItem {

 String get userId; String get fullName; String get phone; String? get email;@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus get userStatus;@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole get role; DateTime get createdAt;
/// Create a copy of SpaceManagerItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceManagerItemCopyWith<SpaceManagerItem> get copyWith => _$SpaceManagerItemCopyWithImpl<SpaceManagerItem>(this as SpaceManagerItem, _$identity);

  /// Serializes this SpaceManagerItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceManagerItem&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.userStatus, userStatus) || other.userStatus == userStatus)&&(identical(other.role, role) || other.role == role)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,phone,email,userStatus,role,createdAt);

@override
String toString() {
  return 'SpaceManagerItem(userId: $userId, fullName: $fullName, phone: $phone, email: $email, userStatus: $userStatus, role: $role, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $SpaceManagerItemCopyWith<$Res>  {
  factory $SpaceManagerItemCopyWith(SpaceManagerItem value, $Res Function(SpaceManagerItem) _then) = _$SpaceManagerItemCopyWithImpl;
@useResult
$Res call({
 String userId, String fullName, String phone, String? email,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus userStatus,@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole role, DateTime createdAt
});




}
/// @nodoc
class _$SpaceManagerItemCopyWithImpl<$Res>
    implements $SpaceManagerItemCopyWith<$Res> {
  _$SpaceManagerItemCopyWithImpl(this._self, this._then);

  final SpaceManagerItem _self;
  final $Res Function(SpaceManagerItem) _then;

/// Create a copy of SpaceManagerItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? userStatus = null,Object? role = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,userStatus: null == userStatus ? _self.userStatus : userStatus // ignore: cast_nullable_to_non_nullable
as UserStatus,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SpaceManagerRole,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceManagerItem].
extension SpaceManagerItemPatterns on SpaceManagerItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceManagerItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceManagerItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceManagerItem value)  $default,){
final _that = this;
switch (_that) {
case _SpaceManagerItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceManagerItem value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceManagerItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String fullName,  String phone,  String? email, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus userStatus, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole role,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceManagerItem() when $default != null:
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.userStatus,_that.role,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String fullName,  String phone,  String? email, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus userStatus, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole role,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _SpaceManagerItem():
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.userStatus,_that.role,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String fullName,  String phone,  String? email, @JsonKey(unknownEnumValue: UserStatus.unknown)  UserStatus userStatus, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)  SpaceManagerRole role,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _SpaceManagerItem() when $default != null:
return $default(_that.userId,_that.fullName,_that.phone,_that.email,_that.userStatus,_that.role,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceManagerItem implements SpaceManagerItem {
  const _SpaceManagerItem({required this.userId, required this.fullName, required this.phone, this.email, @JsonKey(unknownEnumValue: UserStatus.unknown) required this.userStatus, @JsonKey(unknownEnumValue: SpaceManagerRole.unknown) required this.role, required this.createdAt});
  factory _SpaceManagerItem.fromJson(Map<String, dynamic> json) => _$SpaceManagerItemFromJson(json);

@override final  String userId;
@override final  String fullName;
@override final  String phone;
@override final  String? email;
@override@JsonKey(unknownEnumValue: UserStatus.unknown) final  UserStatus userStatus;
@override@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) final  SpaceManagerRole role;
@override final  DateTime createdAt;

/// Create a copy of SpaceManagerItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceManagerItemCopyWith<_SpaceManagerItem> get copyWith => __$SpaceManagerItemCopyWithImpl<_SpaceManagerItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceManagerItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceManagerItem&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.userStatus, userStatus) || other.userStatus == userStatus)&&(identical(other.role, role) || other.role == role)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,fullName,phone,email,userStatus,role,createdAt);

@override
String toString() {
  return 'SpaceManagerItem(userId: $userId, fullName: $fullName, phone: $phone, email: $email, userStatus: $userStatus, role: $role, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SpaceManagerItemCopyWith<$Res> implements $SpaceManagerItemCopyWith<$Res> {
  factory _$SpaceManagerItemCopyWith(_SpaceManagerItem value, $Res Function(_SpaceManagerItem) _then) = __$SpaceManagerItemCopyWithImpl;
@override @useResult
$Res call({
 String userId, String fullName, String phone, String? email,@JsonKey(unknownEnumValue: UserStatus.unknown) UserStatus userStatus,@JsonKey(unknownEnumValue: SpaceManagerRole.unknown) SpaceManagerRole role, DateTime createdAt
});




}
/// @nodoc
class __$SpaceManagerItemCopyWithImpl<$Res>
    implements _$SpaceManagerItemCopyWith<$Res> {
  __$SpaceManagerItemCopyWithImpl(this._self, this._then);

  final _SpaceManagerItem _self;
  final $Res Function(_SpaceManagerItem) _then;

/// Create a copy of SpaceManagerItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? fullName = null,Object? phone = null,Object? email = freezed,Object? userStatus = null,Object? role = null,Object? createdAt = null,}) {
  return _then(_SpaceManagerItem(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,userStatus: null == userStatus ? _self.userStatus : userStatus // ignore: cast_nullable_to_non_nullable
as UserStatus,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SpaceManagerRole,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PayoutDetails {

 String? get type; String? get providerName; String? get accountHolder; String? get phone; String? get accountNumber;@JsonKey(name: 'masked') String? get masked;
/// Create a copy of PayoutDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutDetailsCopyWith<PayoutDetails> get copyWith => _$PayoutDetailsCopyWithImpl<PayoutDetails>(this as PayoutDetails, _$identity);

  /// Serializes this PayoutDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayoutDetails&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.masked, masked) || other.masked == masked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,providerName,accountHolder,phone,accountNumber,masked);

@override
String toString() {
  return 'PayoutDetails(type: $type, providerName: $providerName, accountHolder: $accountHolder, phone: $phone, accountNumber: $accountNumber, masked: $masked)';
}


}

/// @nodoc
abstract mixin class $PayoutDetailsCopyWith<$Res>  {
  factory $PayoutDetailsCopyWith(PayoutDetails value, $Res Function(PayoutDetails) _then) = _$PayoutDetailsCopyWithImpl;
@useResult
$Res call({
 String? type, String? providerName, String? accountHolder, String? phone, String? accountNumber,@JsonKey(name: 'masked') String? masked
});




}
/// @nodoc
class _$PayoutDetailsCopyWithImpl<$Res>
    implements $PayoutDetailsCopyWith<$Res> {
  _$PayoutDetailsCopyWithImpl(this._self, this._then);

  final PayoutDetails _self;
  final $Res Function(PayoutDetails) _then;

/// Create a copy of PayoutDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = freezed,Object? providerName = freezed,Object? accountHolder = freezed,Object? phone = freezed,Object? accountNumber = freezed,Object? masked = freezed,}) {
  return _then(_self.copyWith(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,accountHolder: freezed == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,masked: freezed == masked ? _self.masked : masked // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayoutDetails].
extension PayoutDetailsPatterns on PayoutDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayoutDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayoutDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayoutDetails value)  $default,){
final _that = this;
switch (_that) {
case _PayoutDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayoutDetails value)?  $default,){
final _that = this;
switch (_that) {
case _PayoutDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? type,  String? providerName,  String? accountHolder,  String? phone,  String? accountNumber, @JsonKey(name: 'masked')  String? masked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayoutDetails() when $default != null:
return $default(_that.type,_that.providerName,_that.accountHolder,_that.phone,_that.accountNumber,_that.masked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? type,  String? providerName,  String? accountHolder,  String? phone,  String? accountNumber, @JsonKey(name: 'masked')  String? masked)  $default,) {final _that = this;
switch (_that) {
case _PayoutDetails():
return $default(_that.type,_that.providerName,_that.accountHolder,_that.phone,_that.accountNumber,_that.masked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? type,  String? providerName,  String? accountHolder,  String? phone,  String? accountNumber, @JsonKey(name: 'masked')  String? masked)?  $default,) {final _that = this;
switch (_that) {
case _PayoutDetails() when $default != null:
return $default(_that.type,_that.providerName,_that.accountHolder,_that.phone,_that.accountNumber,_that.masked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayoutDetails extends PayoutDetails {
  const _PayoutDetails({this.type, this.providerName, this.accountHolder, this.phone, this.accountNumber, @JsonKey(name: 'masked') this.masked}): super._();
  factory _PayoutDetails.fromJson(Map<String, dynamic> json) => _$PayoutDetailsFromJson(json);

@override final  String? type;
@override final  String? providerName;
@override final  String? accountHolder;
@override final  String? phone;
@override final  String? accountNumber;
@override@JsonKey(name: 'masked') final  String? masked;

/// Create a copy of PayoutDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutDetailsCopyWith<_PayoutDetails> get copyWith => __$PayoutDetailsCopyWithImpl<_PayoutDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayoutDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayoutDetails&&(identical(other.type, type) || other.type == type)&&(identical(other.providerName, providerName) || other.providerName == providerName)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.masked, masked) || other.masked == masked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,providerName,accountHolder,phone,accountNumber,masked);

@override
String toString() {
  return 'PayoutDetails(type: $type, providerName: $providerName, accountHolder: $accountHolder, phone: $phone, accountNumber: $accountNumber, masked: $masked)';
}


}

/// @nodoc
abstract mixin class _$PayoutDetailsCopyWith<$Res> implements $PayoutDetailsCopyWith<$Res> {
  factory _$PayoutDetailsCopyWith(_PayoutDetails value, $Res Function(_PayoutDetails) _then) = __$PayoutDetailsCopyWithImpl;
@override @useResult
$Res call({
 String? type, String? providerName, String? accountHolder, String? phone, String? accountNumber,@JsonKey(name: 'masked') String? masked
});




}
/// @nodoc
class __$PayoutDetailsCopyWithImpl<$Res>
    implements _$PayoutDetailsCopyWith<$Res> {
  __$PayoutDetailsCopyWithImpl(this._self, this._then);

  final _PayoutDetails _self;
  final $Res Function(_PayoutDetails) _then;

/// Create a copy of PayoutDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = freezed,Object? providerName = freezed,Object? accountHolder = freezed,Object? phone = freezed,Object? accountNumber = freezed,Object? masked = freezed,}) {
  return _then(_PayoutDetails(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,providerName: freezed == providerName ? _self.providerName : providerName // ignore: cast_nullable_to_non_nullable
as String?,accountHolder: freezed == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,masked: freezed == masked ? _self.masked : masked // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WithdrawalAdmin {

@JsonKey(readValue: readSelf, includeToJson: false) Withdrawal get withdrawal; String get organizerId; String get organizerName; PayoutDetails get payoutDetails; String get requestedByName;
/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalAdminCopyWith<WithdrawalAdmin> get copyWith => _$WithdrawalAdminCopyWithImpl<WithdrawalAdmin>(this as WithdrawalAdmin, _$identity);

  /// Serializes this WithdrawalAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalAdmin&&(identical(other.withdrawal, withdrawal) || other.withdrawal == withdrawal)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.payoutDetails, payoutDetails) || other.payoutDetails == payoutDetails)&&(identical(other.requestedByName, requestedByName) || other.requestedByName == requestedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,withdrawal,organizerId,organizerName,payoutDetails,requestedByName);

@override
String toString() {
  return 'WithdrawalAdmin(withdrawal: $withdrawal, organizerId: $organizerId, organizerName: $organizerName, payoutDetails: $payoutDetails, requestedByName: $requestedByName)';
}


}

/// @nodoc
abstract mixin class $WithdrawalAdminCopyWith<$Res>  {
  factory $WithdrawalAdminCopyWith(WithdrawalAdmin value, $Res Function(WithdrawalAdmin) _then) = _$WithdrawalAdminCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) Withdrawal withdrawal, String organizerId, String organizerName, PayoutDetails payoutDetails, String requestedByName
});


$WithdrawalCopyWith<$Res> get withdrawal;$PayoutDetailsCopyWith<$Res> get payoutDetails;

}
/// @nodoc
class _$WithdrawalAdminCopyWithImpl<$Res>
    implements $WithdrawalAdminCopyWith<$Res> {
  _$WithdrawalAdminCopyWithImpl(this._self, this._then);

  final WithdrawalAdmin _self;
  final $Res Function(WithdrawalAdmin) _then;

/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? withdrawal = null,Object? organizerId = null,Object? organizerName = null,Object? payoutDetails = null,Object? requestedByName = null,}) {
  return _then(_self.copyWith(
withdrawal: null == withdrawal ? _self.withdrawal : withdrawal // ignore: cast_nullable_to_non_nullable
as Withdrawal,organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,payoutDetails: null == payoutDetails ? _self.payoutDetails : payoutDetails // ignore: cast_nullable_to_non_nullable
as PayoutDetails,requestedByName: null == requestedByName ? _self.requestedByName : requestedByName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalCopyWith<$Res> get withdrawal {
  
  return $WithdrawalCopyWith<$Res>(_self.withdrawal, (value) {
    return _then(_self.copyWith(withdrawal: value));
  });
}/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayoutDetailsCopyWith<$Res> get payoutDetails {
  
  return $PayoutDetailsCopyWith<$Res>(_self.payoutDetails, (value) {
    return _then(_self.copyWith(payoutDetails: value));
  });
}
}


/// Adds pattern-matching-related methods to [WithdrawalAdmin].
extension WithdrawalAdminPatterns on WithdrawalAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalAdmin value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  Withdrawal withdrawal,  String organizerId,  String organizerName,  PayoutDetails payoutDetails,  String requestedByName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalAdmin() when $default != null:
return $default(_that.withdrawal,_that.organizerId,_that.organizerName,_that.payoutDetails,_that.requestedByName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  Withdrawal withdrawal,  String organizerId,  String organizerName,  PayoutDetails payoutDetails,  String requestedByName)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalAdmin():
return $default(_that.withdrawal,_that.organizerId,_that.organizerName,_that.payoutDetails,_that.requestedByName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  Withdrawal withdrawal,  String organizerId,  String organizerName,  PayoutDetails payoutDetails,  String requestedByName)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalAdmin() when $default != null:
return $default(_that.withdrawal,_that.organizerId,_that.organizerName,_that.payoutDetails,_that.requestedByName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WithdrawalAdmin extends WithdrawalAdmin {
  const _WithdrawalAdmin({@JsonKey(readValue: readSelf, includeToJson: false) required this.withdrawal, required this.organizerId, this.organizerName = '', this.payoutDetails = const PayoutDetails(), this.requestedByName = ''}): super._();
  factory _WithdrawalAdmin.fromJson(Map<String, dynamic> json) => _$WithdrawalAdminFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  Withdrawal withdrawal;
@override final  String organizerId;
@override@JsonKey() final  String organizerName;
@override@JsonKey() final  PayoutDetails payoutDetails;
@override@JsonKey() final  String requestedByName;

/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalAdminCopyWith<_WithdrawalAdmin> get copyWith => __$WithdrawalAdminCopyWithImpl<_WithdrawalAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalAdmin&&(identical(other.withdrawal, withdrawal) || other.withdrawal == withdrawal)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.payoutDetails, payoutDetails) || other.payoutDetails == payoutDetails)&&(identical(other.requestedByName, requestedByName) || other.requestedByName == requestedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,withdrawal,organizerId,organizerName,payoutDetails,requestedByName);

@override
String toString() {
  return 'WithdrawalAdmin(withdrawal: $withdrawal, organizerId: $organizerId, organizerName: $organizerName, payoutDetails: $payoutDetails, requestedByName: $requestedByName)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalAdminCopyWith<$Res> implements $WithdrawalAdminCopyWith<$Res> {
  factory _$WithdrawalAdminCopyWith(_WithdrawalAdmin value, $Res Function(_WithdrawalAdmin) _then) = __$WithdrawalAdminCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) Withdrawal withdrawal, String organizerId, String organizerName, PayoutDetails payoutDetails, String requestedByName
});


@override $WithdrawalCopyWith<$Res> get withdrawal;@override $PayoutDetailsCopyWith<$Res> get payoutDetails;

}
/// @nodoc
class __$WithdrawalAdminCopyWithImpl<$Res>
    implements _$WithdrawalAdminCopyWith<$Res> {
  __$WithdrawalAdminCopyWithImpl(this._self, this._then);

  final _WithdrawalAdmin _self;
  final $Res Function(_WithdrawalAdmin) _then;

/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? withdrawal = null,Object? organizerId = null,Object? organizerName = null,Object? payoutDetails = null,Object? requestedByName = null,}) {
  return _then(_WithdrawalAdmin(
withdrawal: null == withdrawal ? _self.withdrawal : withdrawal // ignore: cast_nullable_to_non_nullable
as Withdrawal,organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,payoutDetails: null == payoutDetails ? _self.payoutDetails : payoutDetails // ignore: cast_nullable_to_non_nullable
as PayoutDetails,requestedByName: null == requestedByName ? _self.requestedByName : requestedByName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalCopyWith<$Res> get withdrawal {
  
  return $WithdrawalCopyWith<$Res>(_self.withdrawal, (value) {
    return _then(_self.copyWith(withdrawal: value));
  });
}/// Create a copy of WithdrawalAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayoutDetailsCopyWith<$Res> get payoutDetails {
  
  return $PayoutDetailsCopyWith<$Res>(_self.payoutDetails, (value) {
    return _then(_self.copyWith(payoutDetails: value));
  });
}
}


/// @nodoc
mixin _$PayoutMethodAdmin {

@JsonKey(readValue: readSelf, includeToJson: false) PayoutMethod get method; String get organizerId; String get organizerName; String? get phone; String? get accountNumber;
/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutMethodAdminCopyWith<PayoutMethodAdmin> get copyWith => _$PayoutMethodAdminCopyWithImpl<PayoutMethodAdmin>(this as PayoutMethodAdmin, _$identity);

  /// Serializes this PayoutMethodAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayoutMethodAdmin&&(identical(other.method, method) || other.method == method)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,method,organizerId,organizerName,phone,accountNumber);

@override
String toString() {
  return 'PayoutMethodAdmin(method: $method, organizerId: $organizerId, organizerName: $organizerName, phone: $phone, accountNumber: $accountNumber)';
}


}

/// @nodoc
abstract mixin class $PayoutMethodAdminCopyWith<$Res>  {
  factory $PayoutMethodAdminCopyWith(PayoutMethodAdmin value, $Res Function(PayoutMethodAdmin) _then) = _$PayoutMethodAdminCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) PayoutMethod method, String organizerId, String organizerName, String? phone, String? accountNumber
});


$PayoutMethodCopyWith<$Res> get method;

}
/// @nodoc
class _$PayoutMethodAdminCopyWithImpl<$Res>
    implements $PayoutMethodAdminCopyWith<$Res> {
  _$PayoutMethodAdminCopyWithImpl(this._self, this._then);

  final PayoutMethodAdmin _self;
  final $Res Function(PayoutMethodAdmin) _then;

/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? organizerId = null,Object? organizerName = null,Object? phone = freezed,Object? accountNumber = freezed,}) {
  return _then(_self.copyWith(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PayoutMethod,organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayoutMethodCopyWith<$Res> get method {
  
  return $PayoutMethodCopyWith<$Res>(_self.method, (value) {
    return _then(_self.copyWith(method: value));
  });
}
}


/// Adds pattern-matching-related methods to [PayoutMethodAdmin].
extension PayoutMethodAdminPatterns on PayoutMethodAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayoutMethodAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayoutMethodAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayoutMethodAdmin value)  $default,){
final _that = this;
switch (_that) {
case _PayoutMethodAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayoutMethodAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _PayoutMethodAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  PayoutMethod method,  String organizerId,  String organizerName,  String? phone,  String? accountNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayoutMethodAdmin() when $default != null:
return $default(_that.method,_that.organizerId,_that.organizerName,_that.phone,_that.accountNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  PayoutMethod method,  String organizerId,  String organizerName,  String? phone,  String? accountNumber)  $default,) {final _that = this;
switch (_that) {
case _PayoutMethodAdmin():
return $default(_that.method,_that.organizerId,_that.organizerName,_that.phone,_that.accountNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  PayoutMethod method,  String organizerId,  String organizerName,  String? phone,  String? accountNumber)?  $default,) {final _that = this;
switch (_that) {
case _PayoutMethodAdmin() when $default != null:
return $default(_that.method,_that.organizerId,_that.organizerName,_that.phone,_that.accountNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayoutMethodAdmin extends PayoutMethodAdmin {
  const _PayoutMethodAdmin({@JsonKey(readValue: readSelf, includeToJson: false) required this.method, required this.organizerId, this.organizerName = '', this.phone, this.accountNumber}): super._();
  factory _PayoutMethodAdmin.fromJson(Map<String, dynamic> json) => _$PayoutMethodAdminFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  PayoutMethod method;
@override final  String organizerId;
@override@JsonKey() final  String organizerName;
@override final  String? phone;
@override final  String? accountNumber;

/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutMethodAdminCopyWith<_PayoutMethodAdmin> get copyWith => __$PayoutMethodAdminCopyWithImpl<_PayoutMethodAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayoutMethodAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayoutMethodAdmin&&(identical(other.method, method) || other.method == method)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,method,organizerId,organizerName,phone,accountNumber);

@override
String toString() {
  return 'PayoutMethodAdmin(method: $method, organizerId: $organizerId, organizerName: $organizerName, phone: $phone, accountNumber: $accountNumber)';
}


}

/// @nodoc
abstract mixin class _$PayoutMethodAdminCopyWith<$Res> implements $PayoutMethodAdminCopyWith<$Res> {
  factory _$PayoutMethodAdminCopyWith(_PayoutMethodAdmin value, $Res Function(_PayoutMethodAdmin) _then) = __$PayoutMethodAdminCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) PayoutMethod method, String organizerId, String organizerName, String? phone, String? accountNumber
});


@override $PayoutMethodCopyWith<$Res> get method;

}
/// @nodoc
class __$PayoutMethodAdminCopyWithImpl<$Res>
    implements _$PayoutMethodAdminCopyWith<$Res> {
  __$PayoutMethodAdminCopyWithImpl(this._self, this._then);

  final _PayoutMethodAdmin _self;
  final $Res Function(_PayoutMethodAdmin) _then;

/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? organizerId = null,Object? organizerName = null,Object? phone = freezed,Object? accountNumber = freezed,}) {
  return _then(_PayoutMethodAdmin(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PayoutMethod,organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,organizerName: null == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PayoutMethodAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayoutMethodCopyWith<$Res> get method {
  
  return $PayoutMethodCopyWith<$Res>(_self.method, (value) {
    return _then(_self.copyWith(method: value));
  });
}
}


/// @nodoc
mixin _$CommissionRule {

 String get id;@JsonKey(unknownEnumValue: CommissionScope.unknown) CommissionScope get scope; String? get organizerId; String? get eventId;@JsonKey(fromJson: _decimalText) String get percent; int get fixedPerTicket; DateTime? get validFrom; DateTime? get validUntil; bool get isActive; String? get label; DateTime get createdAt; String? get organizerName; String? get eventTitle;
/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionRuleCopyWith<CommissionRule> get copyWith => _$CommissionRuleCopyWithImpl<CommissionRule>(this as CommissionRule, _$identity);

  /// Serializes this CommissionRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionRule&&(identical(other.id, id) || other.id == id)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.fixedPerTicket, fixedPerTicket) || other.fixedPerTicket == fixedPerTicket)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.label, label) || other.label == label)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,scope,organizerId,eventId,percent,fixedPerTicket,validFrom,validUntil,isActive,label,createdAt,organizerName,eventTitle);

@override
String toString() {
  return 'CommissionRule(id: $id, scope: $scope, organizerId: $organizerId, eventId: $eventId, percent: $percent, fixedPerTicket: $fixedPerTicket, validFrom: $validFrom, validUntil: $validUntil, isActive: $isActive, label: $label, createdAt: $createdAt, organizerName: $organizerName, eventTitle: $eventTitle)';
}


}

/// @nodoc
abstract mixin class $CommissionRuleCopyWith<$Res>  {
  factory $CommissionRuleCopyWith(CommissionRule value, $Res Function(CommissionRule) _then) = _$CommissionRuleCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: CommissionScope.unknown) CommissionScope scope, String? organizerId, String? eventId,@JsonKey(fromJson: _decimalText) String percent, int fixedPerTicket, DateTime? validFrom, DateTime? validUntil, bool isActive, String? label, DateTime createdAt, String? organizerName, String? eventTitle
});




}
/// @nodoc
class _$CommissionRuleCopyWithImpl<$Res>
    implements $CommissionRuleCopyWith<$Res> {
  _$CommissionRuleCopyWithImpl(this._self, this._then);

  final CommissionRule _self;
  final $Res Function(CommissionRule) _then;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? scope = null,Object? organizerId = freezed,Object? eventId = freezed,Object? percent = null,Object? fixedPerTicket = null,Object? validFrom = freezed,Object? validUntil = freezed,Object? isActive = null,Object? label = freezed,Object? createdAt = null,Object? organizerName = freezed,Object? eventTitle = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as CommissionScope,organizerId: freezed == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as String,fixedPerTicket: null == fixedPerTicket ? _self.fixedPerTicket : fixedPerTicket // ignore: cast_nullable_to_non_nullable
as int,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,organizerName: freezed == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String?,eventTitle: freezed == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionRule].
extension CommissionRulePatterns on CommissionRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionRule value)  $default,){
final _that = this;
switch (_that) {
case _CommissionRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionRule value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: CommissionScope.unknown)  CommissionScope scope,  String? organizerId,  String? eventId, @JsonKey(fromJson: _decimalText)  String percent,  int fixedPerTicket,  DateTime? validFrom,  DateTime? validUntil,  bool isActive,  String? label,  DateTime createdAt,  String? organizerName,  String? eventTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
return $default(_that.id,_that.scope,_that.organizerId,_that.eventId,_that.percent,_that.fixedPerTicket,_that.validFrom,_that.validUntil,_that.isActive,_that.label,_that.createdAt,_that.organizerName,_that.eventTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: CommissionScope.unknown)  CommissionScope scope,  String? organizerId,  String? eventId, @JsonKey(fromJson: _decimalText)  String percent,  int fixedPerTicket,  DateTime? validFrom,  DateTime? validUntil,  bool isActive,  String? label,  DateTime createdAt,  String? organizerName,  String? eventTitle)  $default,) {final _that = this;
switch (_that) {
case _CommissionRule():
return $default(_that.id,_that.scope,_that.organizerId,_that.eventId,_that.percent,_that.fixedPerTicket,_that.validFrom,_that.validUntil,_that.isActive,_that.label,_that.createdAt,_that.organizerName,_that.eventTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: CommissionScope.unknown)  CommissionScope scope,  String? organizerId,  String? eventId, @JsonKey(fromJson: _decimalText)  String percent,  int fixedPerTicket,  DateTime? validFrom,  DateTime? validUntil,  bool isActive,  String? label,  DateTime createdAt,  String? organizerName,  String? eventTitle)?  $default,) {final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
return $default(_that.id,_that.scope,_that.organizerId,_that.eventId,_that.percent,_that.fixedPerTicket,_that.validFrom,_that.validUntil,_that.isActive,_that.label,_that.createdAt,_that.organizerName,_that.eventTitle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommissionRule extends CommissionRule {
  const _CommissionRule({required this.id, @JsonKey(unknownEnumValue: CommissionScope.unknown) required this.scope, this.organizerId, this.eventId, @JsonKey(fromJson: _decimalText) required this.percent, this.fixedPerTicket = 0, this.validFrom, this.validUntil, this.isActive = true, this.label, required this.createdAt, this.organizerName, this.eventTitle}): super._();
  factory _CommissionRule.fromJson(Map<String, dynamic> json) => _$CommissionRuleFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: CommissionScope.unknown) final  CommissionScope scope;
@override final  String? organizerId;
@override final  String? eventId;
@override@JsonKey(fromJson: _decimalText) final  String percent;
@override@JsonKey() final  int fixedPerTicket;
@override final  DateTime? validFrom;
@override final  DateTime? validUntil;
@override@JsonKey() final  bool isActive;
@override final  String? label;
@override final  DateTime createdAt;
@override final  String? organizerName;
@override final  String? eventTitle;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionRuleCopyWith<_CommissionRule> get copyWith => __$CommissionRuleCopyWithImpl<_CommissionRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommissionRuleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionRule&&(identical(other.id, id) || other.id == id)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.fixedPerTicket, fixedPerTicket) || other.fixedPerTicket == fixedPerTicket)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.validUntil, validUntil) || other.validUntil == validUntil)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.label, label) || other.label == label)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.organizerName, organizerName) || other.organizerName == organizerName)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,scope,organizerId,eventId,percent,fixedPerTicket,validFrom,validUntil,isActive,label,createdAt,organizerName,eventTitle);

@override
String toString() {
  return 'CommissionRule(id: $id, scope: $scope, organizerId: $organizerId, eventId: $eventId, percent: $percent, fixedPerTicket: $fixedPerTicket, validFrom: $validFrom, validUntil: $validUntil, isActive: $isActive, label: $label, createdAt: $createdAt, organizerName: $organizerName, eventTitle: $eventTitle)';
}


}

/// @nodoc
abstract mixin class _$CommissionRuleCopyWith<$Res> implements $CommissionRuleCopyWith<$Res> {
  factory _$CommissionRuleCopyWith(_CommissionRule value, $Res Function(_CommissionRule) _then) = __$CommissionRuleCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: CommissionScope.unknown) CommissionScope scope, String? organizerId, String? eventId,@JsonKey(fromJson: _decimalText) String percent, int fixedPerTicket, DateTime? validFrom, DateTime? validUntil, bool isActive, String? label, DateTime createdAt, String? organizerName, String? eventTitle
});




}
/// @nodoc
class __$CommissionRuleCopyWithImpl<$Res>
    implements _$CommissionRuleCopyWith<$Res> {
  __$CommissionRuleCopyWithImpl(this._self, this._then);

  final _CommissionRule _self;
  final $Res Function(_CommissionRule) _then;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? scope = null,Object? organizerId = freezed,Object? eventId = freezed,Object? percent = null,Object? fixedPerTicket = null,Object? validFrom = freezed,Object? validUntil = freezed,Object? isActive = null,Object? label = freezed,Object? createdAt = null,Object? organizerName = freezed,Object? eventTitle = freezed,}) {
  return _then(_CommissionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as CommissionScope,organizerId: freezed == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as String,fixedPerTicket: null == fixedPerTicket ? _self.fixedPerTicket : fixedPerTicket // ignore: cast_nullable_to_non_nullable
as int,validFrom: freezed == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,validUntil: freezed == validUntil ? _self.validUntil : validUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,organizerName: freezed == organizerName ? _self.organizerName : organizerName // ignore: cast_nullable_to_non_nullable
as String?,eventTitle: freezed == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RefundResult {

 String get orderId; String get orderReference; int get refundedAmount; int get ticketsRefunded;/// « MANUEL » pour un remboursement fait hors plateforme.
 String? get providerReference;
/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundResultCopyWith<RefundResult> get copyWith => _$RefundResultCopyWithImpl<RefundResult>(this as RefundResult, _$identity);

  /// Serializes this RefundResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefundResult&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.refundedAmount, refundedAmount) || other.refundedAmount == refundedAmount)&&(identical(other.ticketsRefunded, ticketsRefunded) || other.ticketsRefunded == ticketsRefunded)&&(identical(other.providerReference, providerReference) || other.providerReference == providerReference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orderId,orderReference,refundedAmount,ticketsRefunded,providerReference);

@override
String toString() {
  return 'RefundResult(orderId: $orderId, orderReference: $orderReference, refundedAmount: $refundedAmount, ticketsRefunded: $ticketsRefunded, providerReference: $providerReference)';
}


}

/// @nodoc
abstract mixin class $RefundResultCopyWith<$Res>  {
  factory $RefundResultCopyWith(RefundResult value, $Res Function(RefundResult) _then) = _$RefundResultCopyWithImpl;
@useResult
$Res call({
 String orderId, String orderReference, int refundedAmount, int ticketsRefunded, String? providerReference
});




}
/// @nodoc
class _$RefundResultCopyWithImpl<$Res>
    implements $RefundResultCopyWith<$Res> {
  _$RefundResultCopyWithImpl(this._self, this._then);

  final RefundResult _self;
  final $Res Function(RefundResult) _then;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? orderReference = null,Object? refundedAmount = null,Object? ticketsRefunded = null,Object? providerReference = freezed,}) {
  return _then(_self.copyWith(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,refundedAmount: null == refundedAmount ? _self.refundedAmount : refundedAmount // ignore: cast_nullable_to_non_nullable
as int,ticketsRefunded: null == ticketsRefunded ? _self.ticketsRefunded : ticketsRefunded // ignore: cast_nullable_to_non_nullable
as int,providerReference: freezed == providerReference ? _self.providerReference : providerReference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RefundResult].
extension RefundResultPatterns on RefundResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefundResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefundResult value)  $default,){
final _that = this;
switch (_that) {
case _RefundResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefundResult value)?  $default,){
final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String orderId,  String orderReference,  int refundedAmount,  int ticketsRefunded,  String? providerReference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
return $default(_that.orderId,_that.orderReference,_that.refundedAmount,_that.ticketsRefunded,_that.providerReference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String orderId,  String orderReference,  int refundedAmount,  int ticketsRefunded,  String? providerReference)  $default,) {final _that = this;
switch (_that) {
case _RefundResult():
return $default(_that.orderId,_that.orderReference,_that.refundedAmount,_that.ticketsRefunded,_that.providerReference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String orderId,  String orderReference,  int refundedAmount,  int ticketsRefunded,  String? providerReference)?  $default,) {final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
return $default(_that.orderId,_that.orderReference,_that.refundedAmount,_that.ticketsRefunded,_that.providerReference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RefundResult implements RefundResult {
  const _RefundResult({required this.orderId, required this.orderReference, this.refundedAmount = 0, this.ticketsRefunded = 0, this.providerReference});
  factory _RefundResult.fromJson(Map<String, dynamic> json) => _$RefundResultFromJson(json);

@override final  String orderId;
@override final  String orderReference;
@override@JsonKey() final  int refundedAmount;
@override@JsonKey() final  int ticketsRefunded;
/// « MANUEL » pour un remboursement fait hors plateforme.
@override final  String? providerReference;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundResultCopyWith<_RefundResult> get copyWith => __$RefundResultCopyWithImpl<_RefundResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefundResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefundResult&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderReference, orderReference) || other.orderReference == orderReference)&&(identical(other.refundedAmount, refundedAmount) || other.refundedAmount == refundedAmount)&&(identical(other.ticketsRefunded, ticketsRefunded) || other.ticketsRefunded == ticketsRefunded)&&(identical(other.providerReference, providerReference) || other.providerReference == providerReference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orderId,orderReference,refundedAmount,ticketsRefunded,providerReference);

@override
String toString() {
  return 'RefundResult(orderId: $orderId, orderReference: $orderReference, refundedAmount: $refundedAmount, ticketsRefunded: $ticketsRefunded, providerReference: $providerReference)';
}


}

/// @nodoc
abstract mixin class _$RefundResultCopyWith<$Res> implements $RefundResultCopyWith<$Res> {
  factory _$RefundResultCopyWith(_RefundResult value, $Res Function(_RefundResult) _then) = __$RefundResultCopyWithImpl;
@override @useResult
$Res call({
 String orderId, String orderReference, int refundedAmount, int ticketsRefunded, String? providerReference
});




}
/// @nodoc
class __$RefundResultCopyWithImpl<$Res>
    implements _$RefundResultCopyWith<$Res> {
  __$RefundResultCopyWithImpl(this._self, this._then);

  final _RefundResult _self;
  final $Res Function(_RefundResult) _then;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? orderReference = null,Object? refundedAmount = null,Object? ticketsRefunded = null,Object? providerReference = freezed,}) {
  return _then(_RefundResult(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,orderReference: null == orderReference ? _self.orderReference : orderReference // ignore: cast_nullable_to_non_nullable
as String,refundedAmount: null == refundedAmount ? _self.refundedAmount : refundedAmount // ignore: cast_nullable_to_non_nullable
as int,ticketsRefunded: null == ticketsRefunded ? _self.ticketsRefunded : ticketsRefunded // ignore: cast_nullable_to_non_nullable
as int,providerReference: freezed == providerReference ? _self.providerReference : providerReference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$EventRefundResult {

 String get eventId; int get ordersRefunded; int get totalRefunded; List<String> get failures;
/// Create a copy of EventRefundResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventRefundResultCopyWith<EventRefundResult> get copyWith => _$EventRefundResultCopyWithImpl<EventRefundResult>(this as EventRefundResult, _$identity);

  /// Serializes this EventRefundResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventRefundResult&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.ordersRefunded, ordersRefunded) || other.ordersRefunded == ordersRefunded)&&(identical(other.totalRefunded, totalRefunded) || other.totalRefunded == totalRefunded)&&const DeepCollectionEquality().equals(other.failures, failures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,ordersRefunded,totalRefunded,const DeepCollectionEquality().hash(failures));

@override
String toString() {
  return 'EventRefundResult(eventId: $eventId, ordersRefunded: $ordersRefunded, totalRefunded: $totalRefunded, failures: $failures)';
}


}

/// @nodoc
abstract mixin class $EventRefundResultCopyWith<$Res>  {
  factory $EventRefundResultCopyWith(EventRefundResult value, $Res Function(EventRefundResult) _then) = _$EventRefundResultCopyWithImpl;
@useResult
$Res call({
 String eventId, int ordersRefunded, int totalRefunded, List<String> failures
});




}
/// @nodoc
class _$EventRefundResultCopyWithImpl<$Res>
    implements $EventRefundResultCopyWith<$Res> {
  _$EventRefundResultCopyWithImpl(this._self, this._then);

  final EventRefundResult _self;
  final $Res Function(EventRefundResult) _then;

/// Create a copy of EventRefundResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? ordersRefunded = null,Object? totalRefunded = null,Object? failures = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,ordersRefunded: null == ordersRefunded ? _self.ordersRefunded : ordersRefunded // ignore: cast_nullable_to_non_nullable
as int,totalRefunded: null == totalRefunded ? _self.totalRefunded : totalRefunded // ignore: cast_nullable_to_non_nullable
as int,failures: null == failures ? _self.failures : failures // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [EventRefundResult].
extension EventRefundResultPatterns on EventRefundResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventRefundResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventRefundResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventRefundResult value)  $default,){
final _that = this;
switch (_that) {
case _EventRefundResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventRefundResult value)?  $default,){
final _that = this;
switch (_that) {
case _EventRefundResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  int ordersRefunded,  int totalRefunded,  List<String> failures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventRefundResult() when $default != null:
return $default(_that.eventId,_that.ordersRefunded,_that.totalRefunded,_that.failures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  int ordersRefunded,  int totalRefunded,  List<String> failures)  $default,) {final _that = this;
switch (_that) {
case _EventRefundResult():
return $default(_that.eventId,_that.ordersRefunded,_that.totalRefunded,_that.failures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  int ordersRefunded,  int totalRefunded,  List<String> failures)?  $default,) {final _that = this;
switch (_that) {
case _EventRefundResult() when $default != null:
return $default(_that.eventId,_that.ordersRefunded,_that.totalRefunded,_that.failures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventRefundResult implements EventRefundResult {
  const _EventRefundResult({required this.eventId, this.ordersRefunded = 0, this.totalRefunded = 0, final  List<String> failures = const <String>[]}): _failures = failures;
  factory _EventRefundResult.fromJson(Map<String, dynamic> json) => _$EventRefundResultFromJson(json);

@override final  String eventId;
@override@JsonKey() final  int ordersRefunded;
@override@JsonKey() final  int totalRefunded;
 final  List<String> _failures;
@override@JsonKey() List<String> get failures {
  if (_failures is EqualUnmodifiableListView) return _failures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failures);
}


/// Create a copy of EventRefundResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventRefundResultCopyWith<_EventRefundResult> get copyWith => __$EventRefundResultCopyWithImpl<_EventRefundResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventRefundResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventRefundResult&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.ordersRefunded, ordersRefunded) || other.ordersRefunded == ordersRefunded)&&(identical(other.totalRefunded, totalRefunded) || other.totalRefunded == totalRefunded)&&const DeepCollectionEquality().equals(other._failures, _failures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,ordersRefunded,totalRefunded,const DeepCollectionEquality().hash(_failures));

@override
String toString() {
  return 'EventRefundResult(eventId: $eventId, ordersRefunded: $ordersRefunded, totalRefunded: $totalRefunded, failures: $failures)';
}


}

/// @nodoc
abstract mixin class _$EventRefundResultCopyWith<$Res> implements $EventRefundResultCopyWith<$Res> {
  factory _$EventRefundResultCopyWith(_EventRefundResult value, $Res Function(_EventRefundResult) _then) = __$EventRefundResultCopyWithImpl;
@override @useResult
$Res call({
 String eventId, int ordersRefunded, int totalRefunded, List<String> failures
});




}
/// @nodoc
class __$EventRefundResultCopyWithImpl<$Res>
    implements _$EventRefundResultCopyWith<$Res> {
  __$EventRefundResultCopyWithImpl(this._self, this._then);

  final _EventRefundResult _self;
  final $Res Function(_EventRefundResult) _then;

/// Create a copy of EventRefundResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? ordersRefunded = null,Object? totalRefunded = null,Object? failures = null,}) {
  return _then(_EventRefundResult(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,ordersRefunded: null == ordersRefunded ? _self.ordersRefunded : ordersRefunded // ignore: cast_nullable_to_non_nullable
as int,totalRefunded: null == totalRefunded ? _self.totalRefunded : totalRefunded // ignore: cast_nullable_to_non_nullable
as int,failures: null == failures ? _self._failures : failures // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$ReviewAdmin {

@JsonKey(readValue: readSelf, includeToJson: false) Review get review; String get spaceId; String get spaceName; String? get spaceSlug;@JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) ReviewModerationStatus get status; int get openReportCount; String? get hiddenReason; DateTime? get hiddenAt;
/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewAdminCopyWith<ReviewAdmin> get copyWith => _$ReviewAdminCopyWithImpl<ReviewAdmin>(this as ReviewAdmin, _$identity);

  /// Serializes this ReviewAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewAdmin&&(identical(other.review, review) || other.review == review)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.spaceSlug, spaceSlug) || other.spaceSlug == spaceSlug)&&(identical(other.status, status) || other.status == status)&&(identical(other.openReportCount, openReportCount) || other.openReportCount == openReportCount)&&(identical(other.hiddenReason, hiddenReason) || other.hiddenReason == hiddenReason)&&(identical(other.hiddenAt, hiddenAt) || other.hiddenAt == hiddenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,review,spaceId,spaceName,spaceSlug,status,openReportCount,hiddenReason,hiddenAt);

@override
String toString() {
  return 'ReviewAdmin(review: $review, spaceId: $spaceId, spaceName: $spaceName, spaceSlug: $spaceSlug, status: $status, openReportCount: $openReportCount, hiddenReason: $hiddenReason, hiddenAt: $hiddenAt)';
}


}

/// @nodoc
abstract mixin class $ReviewAdminCopyWith<$Res>  {
  factory $ReviewAdminCopyWith(ReviewAdmin value, $Res Function(ReviewAdmin) _then) = _$ReviewAdminCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) Review review, String spaceId, String spaceName, String? spaceSlug,@JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) ReviewModerationStatus status, int openReportCount, String? hiddenReason, DateTime? hiddenAt
});


$ReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$ReviewAdminCopyWithImpl<$Res>
    implements $ReviewAdminCopyWith<$Res> {
  _$ReviewAdminCopyWithImpl(this._self, this._then);

  final ReviewAdmin _self;
  final $Res Function(ReviewAdmin) _then;

/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? review = null,Object? spaceId = null,Object? spaceName = null,Object? spaceSlug = freezed,Object? status = null,Object? openReportCount = null,Object? hiddenReason = freezed,Object? hiddenAt = freezed,}) {
  return _then(_self.copyWith(
review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as Review,spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,spaceSlug: freezed == spaceSlug ? _self.spaceSlug : spaceSlug // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewModerationStatus,openReportCount: null == openReportCount ? _self.openReportCount : openReportCount // ignore: cast_nullable_to_non_nullable
as int,hiddenReason: freezed == hiddenReason ? _self.hiddenReason : hiddenReason // ignore: cast_nullable_to_non_nullable
as String?,hiddenAt: freezed == hiddenAt ? _self.hiddenAt : hiddenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewCopyWith<$Res> get review {
  
  return $ReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewAdmin].
extension ReviewAdminPatterns on ReviewAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewAdmin value)  $default,){
final _that = this;
switch (_that) {
case _ReviewAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  Review review,  String spaceId,  String spaceName,  String? spaceSlug, @JsonKey(unknownEnumValue: ReviewModerationStatus.unknown)  ReviewModerationStatus status,  int openReportCount,  String? hiddenReason,  DateTime? hiddenAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewAdmin() when $default != null:
return $default(_that.review,_that.spaceId,_that.spaceName,_that.spaceSlug,_that.status,_that.openReportCount,_that.hiddenReason,_that.hiddenAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  Review review,  String spaceId,  String spaceName,  String? spaceSlug, @JsonKey(unknownEnumValue: ReviewModerationStatus.unknown)  ReviewModerationStatus status,  int openReportCount,  String? hiddenReason,  DateTime? hiddenAt)  $default,) {final _that = this;
switch (_that) {
case _ReviewAdmin():
return $default(_that.review,_that.spaceId,_that.spaceName,_that.spaceSlug,_that.status,_that.openReportCount,_that.hiddenReason,_that.hiddenAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  Review review,  String spaceId,  String spaceName,  String? spaceSlug, @JsonKey(unknownEnumValue: ReviewModerationStatus.unknown)  ReviewModerationStatus status,  int openReportCount,  String? hiddenReason,  DateTime? hiddenAt)?  $default,) {final _that = this;
switch (_that) {
case _ReviewAdmin() when $default != null:
return $default(_that.review,_that.spaceId,_that.spaceName,_that.spaceSlug,_that.status,_that.openReportCount,_that.hiddenReason,_that.hiddenAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReviewAdmin extends ReviewAdmin {
  const _ReviewAdmin({@JsonKey(readValue: readSelf, includeToJson: false) required this.review, required this.spaceId, this.spaceName = '', this.spaceSlug, @JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) required this.status, this.openReportCount = 0, this.hiddenReason, this.hiddenAt}): super._();
  factory _ReviewAdmin.fromJson(Map<String, dynamic> json) => _$ReviewAdminFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  Review review;
@override final  String spaceId;
@override@JsonKey() final  String spaceName;
@override final  String? spaceSlug;
@override@JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) final  ReviewModerationStatus status;
@override@JsonKey() final  int openReportCount;
@override final  String? hiddenReason;
@override final  DateTime? hiddenAt;

/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewAdminCopyWith<_ReviewAdmin> get copyWith => __$ReviewAdminCopyWithImpl<_ReviewAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewAdmin&&(identical(other.review, review) || other.review == review)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.spaceSlug, spaceSlug) || other.spaceSlug == spaceSlug)&&(identical(other.status, status) || other.status == status)&&(identical(other.openReportCount, openReportCount) || other.openReportCount == openReportCount)&&(identical(other.hiddenReason, hiddenReason) || other.hiddenReason == hiddenReason)&&(identical(other.hiddenAt, hiddenAt) || other.hiddenAt == hiddenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,review,spaceId,spaceName,spaceSlug,status,openReportCount,hiddenReason,hiddenAt);

@override
String toString() {
  return 'ReviewAdmin(review: $review, spaceId: $spaceId, spaceName: $spaceName, spaceSlug: $spaceSlug, status: $status, openReportCount: $openReportCount, hiddenReason: $hiddenReason, hiddenAt: $hiddenAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewAdminCopyWith<$Res> implements $ReviewAdminCopyWith<$Res> {
  factory _$ReviewAdminCopyWith(_ReviewAdmin value, $Res Function(_ReviewAdmin) _then) = __$ReviewAdminCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) Review review, String spaceId, String spaceName, String? spaceSlug,@JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) ReviewModerationStatus status, int openReportCount, String? hiddenReason, DateTime? hiddenAt
});


@override $ReviewCopyWith<$Res> get review;

}
/// @nodoc
class __$ReviewAdminCopyWithImpl<$Res>
    implements _$ReviewAdminCopyWith<$Res> {
  __$ReviewAdminCopyWithImpl(this._self, this._then);

  final _ReviewAdmin _self;
  final $Res Function(_ReviewAdmin) _then;

/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? review = null,Object? spaceId = null,Object? spaceName = null,Object? spaceSlug = freezed,Object? status = null,Object? openReportCount = null,Object? hiddenReason = freezed,Object? hiddenAt = freezed,}) {
  return _then(_ReviewAdmin(
review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as Review,spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,spaceSlug: freezed == spaceSlug ? _self.spaceSlug : spaceSlug // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewModerationStatus,openReportCount: null == openReportCount ? _self.openReportCount : openReportCount // ignore: cast_nullable_to_non_nullable
as int,hiddenReason: freezed == hiddenReason ? _self.hiddenReason : hiddenReason // ignore: cast_nullable_to_non_nullable
as String?,hiddenAt: freezed == hiddenAt ? _self.hiddenAt : hiddenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of ReviewAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewCopyWith<$Res> get review {
  
  return $ReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// @nodoc
mixin _$ReviewReportAdmin {

 String get id;/// Valeur brute (spam, offensive, fake, other) : voir `reportReason`.
 String get reason; String? get comment;@JsonKey(unknownEnumValue: ReportStatus.unknown) ReportStatus get status; String? get reporterId; DateTime get createdAt; DateTime? get resolvedAt; ReviewAdmin get review;
/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReportAdminCopyWith<ReviewReportAdmin> get copyWith => _$ReviewReportAdminCopyWithImpl<ReviewReportAdmin>(this as ReviewReportAdmin, _$identity);

  /// Serializes this ReviewReportAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReportAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.status, status) || other.status == status)&&(identical(other.reporterId, reporterId) || other.reporterId == reporterId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.review, review) || other.review == review));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reason,comment,status,reporterId,createdAt,resolvedAt,review);

@override
String toString() {
  return 'ReviewReportAdmin(id: $id, reason: $reason, comment: $comment, status: $status, reporterId: $reporterId, createdAt: $createdAt, resolvedAt: $resolvedAt, review: $review)';
}


}

/// @nodoc
abstract mixin class $ReviewReportAdminCopyWith<$Res>  {
  factory $ReviewReportAdminCopyWith(ReviewReportAdmin value, $Res Function(ReviewReportAdmin) _then) = _$ReviewReportAdminCopyWithImpl;
@useResult
$Res call({
 String id, String reason, String? comment,@JsonKey(unknownEnumValue: ReportStatus.unknown) ReportStatus status, String? reporterId, DateTime createdAt, DateTime? resolvedAt, ReviewAdmin review
});


$ReviewAdminCopyWith<$Res> get review;

}
/// @nodoc
class _$ReviewReportAdminCopyWithImpl<$Res>
    implements $ReviewReportAdminCopyWith<$Res> {
  _$ReviewReportAdminCopyWithImpl(this._self, this._then);

  final ReviewReportAdmin _self;
  final $Res Function(ReviewReportAdmin) _then;

/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reason = null,Object? comment = freezed,Object? status = null,Object? reporterId = freezed,Object? createdAt = null,Object? resolvedAt = freezed,Object? review = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReportStatus,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as ReviewAdmin,
  ));
}
/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewAdminCopyWith<$Res> get review {
  
  return $ReviewAdminCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewReportAdmin].
extension ReviewReportAdminPatterns on ReviewReportAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReportAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReportAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReportAdmin value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReportAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReportAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReportAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reason,  String? comment, @JsonKey(unknownEnumValue: ReportStatus.unknown)  ReportStatus status,  String? reporterId,  DateTime createdAt,  DateTime? resolvedAt,  ReviewAdmin review)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReportAdmin() when $default != null:
return $default(_that.id,_that.reason,_that.comment,_that.status,_that.reporterId,_that.createdAt,_that.resolvedAt,_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reason,  String? comment, @JsonKey(unknownEnumValue: ReportStatus.unknown)  ReportStatus status,  String? reporterId,  DateTime createdAt,  DateTime? resolvedAt,  ReviewAdmin review)  $default,) {final _that = this;
switch (_that) {
case _ReviewReportAdmin():
return $default(_that.id,_that.reason,_that.comment,_that.status,_that.reporterId,_that.createdAt,_that.resolvedAt,_that.review);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reason,  String? comment, @JsonKey(unknownEnumValue: ReportStatus.unknown)  ReportStatus status,  String? reporterId,  DateTime createdAt,  DateTime? resolvedAt,  ReviewAdmin review)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReportAdmin() when $default != null:
return $default(_that.id,_that.reason,_that.comment,_that.status,_that.reporterId,_that.createdAt,_that.resolvedAt,_that.review);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReviewReportAdmin extends ReviewReportAdmin {
  const _ReviewReportAdmin({required this.id, required this.reason, this.comment, @JsonKey(unknownEnumValue: ReportStatus.unknown) required this.status, this.reporterId, required this.createdAt, this.resolvedAt, required this.review}): super._();
  factory _ReviewReportAdmin.fromJson(Map<String, dynamic> json) => _$ReviewReportAdminFromJson(json);

@override final  String id;
/// Valeur brute (spam, offensive, fake, other) : voir `reportReason`.
@override final  String reason;
@override final  String? comment;
@override@JsonKey(unknownEnumValue: ReportStatus.unknown) final  ReportStatus status;
@override final  String? reporterId;
@override final  DateTime createdAt;
@override final  DateTime? resolvedAt;
@override final  ReviewAdmin review;

/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReportAdminCopyWith<_ReviewReportAdmin> get copyWith => __$ReviewReportAdminCopyWithImpl<_ReviewReportAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewReportAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReportAdmin&&(identical(other.id, id) || other.id == id)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.status, status) || other.status == status)&&(identical(other.reporterId, reporterId) || other.reporterId == reporterId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.review, review) || other.review == review));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reason,comment,status,reporterId,createdAt,resolvedAt,review);

@override
String toString() {
  return 'ReviewReportAdmin(id: $id, reason: $reason, comment: $comment, status: $status, reporterId: $reporterId, createdAt: $createdAt, resolvedAt: $resolvedAt, review: $review)';
}


}

/// @nodoc
abstract mixin class _$ReviewReportAdminCopyWith<$Res> implements $ReviewReportAdminCopyWith<$Res> {
  factory _$ReviewReportAdminCopyWith(_ReviewReportAdmin value, $Res Function(_ReviewReportAdmin) _then) = __$ReviewReportAdminCopyWithImpl;
@override @useResult
$Res call({
 String id, String reason, String? comment,@JsonKey(unknownEnumValue: ReportStatus.unknown) ReportStatus status, String? reporterId, DateTime createdAt, DateTime? resolvedAt, ReviewAdmin review
});


@override $ReviewAdminCopyWith<$Res> get review;

}
/// @nodoc
class __$ReviewReportAdminCopyWithImpl<$Res>
    implements _$ReviewReportAdminCopyWith<$Res> {
  __$ReviewReportAdminCopyWithImpl(this._self, this._then);

  final _ReviewReportAdmin _self;
  final $Res Function(_ReviewReportAdmin) _then;

/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reason = null,Object? comment = freezed,Object? status = null,Object? reporterId = freezed,Object? createdAt = null,Object? resolvedAt = freezed,Object? review = null,}) {
  return _then(_ReviewReportAdmin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReportStatus,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as ReviewAdmin,
  ));
}

/// Create a copy of ReviewReportAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewAdminCopyWith<$Res> get review {
  
  return $ReviewAdminCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// @nodoc
mixin _$UserAdmin {

@JsonKey(readValue: readSelf, includeToJson: false) User get user; DateTime? get lastLoginAt; DateTime get updatedAt; bool get hasPassword; bool get googleLinked;
/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserAdminCopyWith<UserAdmin> get copyWith => _$UserAdminCopyWithImpl<UserAdmin>(this as UserAdmin, _$identity);

  /// Serializes this UserAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserAdmin&&(identical(other.user, user) || other.user == user)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.hasPassword, hasPassword) || other.hasPassword == hasPassword)&&(identical(other.googleLinked, googleLinked) || other.googleLinked == googleLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,lastLoginAt,updatedAt,hasPassword,googleLinked);

@override
String toString() {
  return 'UserAdmin(user: $user, lastLoginAt: $lastLoginAt, updatedAt: $updatedAt, hasPassword: $hasPassword, googleLinked: $googleLinked)';
}


}

/// @nodoc
abstract mixin class $UserAdminCopyWith<$Res>  {
  factory $UserAdminCopyWith(UserAdmin value, $Res Function(UserAdmin) _then) = _$UserAdminCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) User user, DateTime? lastLoginAt, DateTime updatedAt, bool hasPassword, bool googleLinked
});


$UserCopyWith<$Res> get user;

}
/// @nodoc
class _$UserAdminCopyWithImpl<$Res>
    implements $UserAdminCopyWith<$Res> {
  _$UserAdminCopyWithImpl(this._self, this._then);

  final UserAdmin _self;
  final $Res Function(UserAdmin) _then;

/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? lastLoginAt = freezed,Object? updatedAt = null,Object? hasPassword = null,Object? googleLinked = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,hasPassword: null == hasPassword ? _self.hasPassword : hasPassword // ignore: cast_nullable_to_non_nullable
as bool,googleLinked: null == googleLinked ? _self.googleLinked : googleLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserAdmin].
extension UserAdminPatterns on UserAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserAdmin value)  $default,){
final _that = this;
switch (_that) {
case _UserAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _UserAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  User user,  DateTime? lastLoginAt,  DateTime updatedAt,  bool hasPassword,  bool googleLinked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserAdmin() when $default != null:
return $default(_that.user,_that.lastLoginAt,_that.updatedAt,_that.hasPassword,_that.googleLinked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: readSelf, includeToJson: false)  User user,  DateTime? lastLoginAt,  DateTime updatedAt,  bool hasPassword,  bool googleLinked)  $default,) {final _that = this;
switch (_that) {
case _UserAdmin():
return $default(_that.user,_that.lastLoginAt,_that.updatedAt,_that.hasPassword,_that.googleLinked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: readSelf, includeToJson: false)  User user,  DateTime? lastLoginAt,  DateTime updatedAt,  bool hasPassword,  bool googleLinked)?  $default,) {final _that = this;
switch (_that) {
case _UserAdmin() when $default != null:
return $default(_that.user,_that.lastLoginAt,_that.updatedAt,_that.hasPassword,_that.googleLinked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserAdmin extends UserAdmin {
  const _UserAdmin({@JsonKey(readValue: readSelf, includeToJson: false) required this.user, this.lastLoginAt, required this.updatedAt, this.hasPassword = false, this.googleLinked = false}): super._();
  factory _UserAdmin.fromJson(Map<String, dynamic> json) => _$UserAdminFromJson(json);

@override@JsonKey(readValue: readSelf, includeToJson: false) final  User user;
@override final  DateTime? lastLoginAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool hasPassword;
@override@JsonKey() final  bool googleLinked;

/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserAdminCopyWith<_UserAdmin> get copyWith => __$UserAdminCopyWithImpl<_UserAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserAdminToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserAdmin&&(identical(other.user, user) || other.user == user)&&(identical(other.lastLoginAt, lastLoginAt) || other.lastLoginAt == lastLoginAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.hasPassword, hasPassword) || other.hasPassword == hasPassword)&&(identical(other.googleLinked, googleLinked) || other.googleLinked == googleLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,lastLoginAt,updatedAt,hasPassword,googleLinked);

@override
String toString() {
  return 'UserAdmin(user: $user, lastLoginAt: $lastLoginAt, updatedAt: $updatedAt, hasPassword: $hasPassword, googleLinked: $googleLinked)';
}


}

/// @nodoc
abstract mixin class _$UserAdminCopyWith<$Res> implements $UserAdminCopyWith<$Res> {
  factory _$UserAdminCopyWith(_UserAdmin value, $Res Function(_UserAdmin) _then) = __$UserAdminCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: readSelf, includeToJson: false) User user, DateTime? lastLoginAt, DateTime updatedAt, bool hasPassword, bool googleLinked
});


@override $UserCopyWith<$Res> get user;

}
/// @nodoc
class __$UserAdminCopyWithImpl<$Res>
    implements _$UserAdminCopyWith<$Res> {
  __$UserAdminCopyWithImpl(this._self, this._then);

  final _UserAdmin _self;
  final $Res Function(_UserAdmin) _then;

/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? lastLoginAt = freezed,Object? updatedAt = null,Object? hasPassword = null,Object? googleLinked = null,}) {
  return _then(_UserAdmin(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,lastLoginAt: freezed == lastLoginAt ? _self.lastLoginAt : lastLoginAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,hasPassword: null == hasPassword ? _self.hasPassword : hasPassword // ignore: cast_nullable_to_non_nullable
as bool,googleLinked: null == googleLinked ? _self.googleLinked : googleLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of UserAdmin
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
