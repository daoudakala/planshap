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
mixin _$DailyPoint {

 DateTime get day; int get views; int get visitors; int get ticketsSold;/// Ventes brutes (FCFA).
 int get revenue;
/// Create a copy of DailyPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyPointCopyWith<DailyPoint> get copyWith => _$DailyPointCopyWithImpl<DailyPoint>(this as DailyPoint, _$identity);

  /// Serializes this DailyPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyPoint&&(identical(other.day, day) || other.day == day)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,views,visitors,ticketsSold,revenue);

@override
String toString() {
  return 'DailyPoint(day: $day, views: $views, visitors: $visitors, ticketsSold: $ticketsSold, revenue: $revenue)';
}


}

/// @nodoc
abstract mixin class $DailyPointCopyWith<$Res>  {
  factory $DailyPointCopyWith(DailyPoint value, $Res Function(DailyPoint) _then) = _$DailyPointCopyWithImpl;
@useResult
$Res call({
 DateTime day, int views, int visitors, int ticketsSold, int revenue
});




}
/// @nodoc
class _$DailyPointCopyWithImpl<$Res>
    implements $DailyPointCopyWith<$Res> {
  _$DailyPointCopyWithImpl(this._self, this._then);

  final DailyPoint _self;
  final $Res Function(DailyPoint) _then;

/// Create a copy of DailyPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? views = null,Object? visitors = null,Object? ticketsSold = null,Object? revenue = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyPoint].
extension DailyPointPatterns on DailyPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyPoint value)  $default,){
final _that = this;
switch (_that) {
case _DailyPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyPoint value)?  $default,){
final _that = this;
switch (_that) {
case _DailyPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  int views,  int visitors,  int ticketsSold,  int revenue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyPoint() when $default != null:
return $default(_that.day,_that.views,_that.visitors,_that.ticketsSold,_that.revenue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  int views,  int visitors,  int ticketsSold,  int revenue)  $default,) {final _that = this;
switch (_that) {
case _DailyPoint():
return $default(_that.day,_that.views,_that.visitors,_that.ticketsSold,_that.revenue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  int views,  int visitors,  int ticketsSold,  int revenue)?  $default,) {final _that = this;
switch (_that) {
case _DailyPoint() when $default != null:
return $default(_that.day,_that.views,_that.visitors,_that.ticketsSold,_that.revenue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyPoint implements DailyPoint {
  const _DailyPoint({required this.day, this.views = 0, this.visitors = 0, this.ticketsSold = 0, this.revenue = 0});
  factory _DailyPoint.fromJson(Map<String, dynamic> json) => _$DailyPointFromJson(json);

@override final  DateTime day;
@override@JsonKey() final  int views;
@override@JsonKey() final  int visitors;
@override@JsonKey() final  int ticketsSold;
/// Ventes brutes (FCFA).
@override@JsonKey() final  int revenue;

/// Create a copy of DailyPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyPointCopyWith<_DailyPoint> get copyWith => __$DailyPointCopyWithImpl<_DailyPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyPointToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyPoint&&(identical(other.day, day) || other.day == day)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,views,visitors,ticketsSold,revenue);

@override
String toString() {
  return 'DailyPoint(day: $day, views: $views, visitors: $visitors, ticketsSold: $ticketsSold, revenue: $revenue)';
}


}

/// @nodoc
abstract mixin class _$DailyPointCopyWith<$Res> implements $DailyPointCopyWith<$Res> {
  factory _$DailyPointCopyWith(_DailyPoint value, $Res Function(_DailyPoint) _then) = __$DailyPointCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, int views, int visitors, int ticketsSold, int revenue
});




}
/// @nodoc
class __$DailyPointCopyWithImpl<$Res>
    implements _$DailyPointCopyWith<$Res> {
  __$DailyPointCopyWithImpl(this._self, this._then);

  final _DailyPoint _self;
  final $Res Function(_DailyPoint) _then;

/// Create a copy of DailyPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? views = null,Object? visitors = null,Object? ticketsSold = null,Object? revenue = null,}) {
  return _then(_DailyPoint(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TicketTypeSales {

 String get ticketTypeId; String get name; int get price; int get quantity; int get sold; int get revenue;/// % de la quantité de la catégorie.
 double get fillRate;
/// Create a copy of TicketTypeSales
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketTypeSalesCopyWith<TicketTypeSales> get copyWith => _$TicketTypeSalesCopyWithImpl<TicketTypeSales>(this as TicketTypeSales, _$identity);

  /// Serializes this TicketTypeSales to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketTypeSales&&(identical(other.ticketTypeId, ticketTypeId) || other.ticketTypeId == ticketTypeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.fillRate, fillRate) || other.fillRate == fillRate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeId,name,price,quantity,sold,revenue,fillRate);

@override
String toString() {
  return 'TicketTypeSales(ticketTypeId: $ticketTypeId, name: $name, price: $price, quantity: $quantity, sold: $sold, revenue: $revenue, fillRate: $fillRate)';
}


}

/// @nodoc
abstract mixin class $TicketTypeSalesCopyWith<$Res>  {
  factory $TicketTypeSalesCopyWith(TicketTypeSales value, $Res Function(TicketTypeSales) _then) = _$TicketTypeSalesCopyWithImpl;
@useResult
$Res call({
 String ticketTypeId, String name, int price, int quantity, int sold, int revenue, double fillRate
});




}
/// @nodoc
class _$TicketTypeSalesCopyWithImpl<$Res>
    implements $TicketTypeSalesCopyWith<$Res> {
  _$TicketTypeSalesCopyWithImpl(this._self, this._then);

  final TicketTypeSales _self;
  final $Res Function(TicketTypeSales) _then;

/// Create a copy of TicketTypeSales
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ticketTypeId = null,Object? name = null,Object? price = null,Object? quantity = null,Object? sold = null,Object? revenue = null,Object? fillRate = null,}) {
  return _then(_self.copyWith(
ticketTypeId: null == ticketTypeId ? _self.ticketTypeId : ticketTypeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,fillRate: null == fillRate ? _self.fillRate : fillRate // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketTypeSales].
extension TicketTypeSalesPatterns on TicketTypeSales {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketTypeSales value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketTypeSales() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketTypeSales value)  $default,){
final _that = this;
switch (_that) {
case _TicketTypeSales():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketTypeSales value)?  $default,){
final _that = this;
switch (_that) {
case _TicketTypeSales() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ticketTypeId,  String name,  int price,  int quantity,  int sold,  int revenue,  double fillRate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketTypeSales() when $default != null:
return $default(_that.ticketTypeId,_that.name,_that.price,_that.quantity,_that.sold,_that.revenue,_that.fillRate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ticketTypeId,  String name,  int price,  int quantity,  int sold,  int revenue,  double fillRate)  $default,) {final _that = this;
switch (_that) {
case _TicketTypeSales():
return $default(_that.ticketTypeId,_that.name,_that.price,_that.quantity,_that.sold,_that.revenue,_that.fillRate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ticketTypeId,  String name,  int price,  int quantity,  int sold,  int revenue,  double fillRate)?  $default,) {final _that = this;
switch (_that) {
case _TicketTypeSales() when $default != null:
return $default(_that.ticketTypeId,_that.name,_that.price,_that.quantity,_that.sold,_that.revenue,_that.fillRate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TicketTypeSales implements TicketTypeSales {
  const _TicketTypeSales({required this.ticketTypeId, required this.name, required this.price, required this.quantity, this.sold = 0, this.revenue = 0, this.fillRate = 0});
  factory _TicketTypeSales.fromJson(Map<String, dynamic> json) => _$TicketTypeSalesFromJson(json);

@override final  String ticketTypeId;
@override final  String name;
@override final  int price;
@override final  int quantity;
@override@JsonKey() final  int sold;
@override@JsonKey() final  int revenue;
/// % de la quantité de la catégorie.
@override@JsonKey() final  double fillRate;

/// Create a copy of TicketTypeSales
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketTypeSalesCopyWith<_TicketTypeSales> get copyWith => __$TicketTypeSalesCopyWithImpl<_TicketTypeSales>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketTypeSalesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketTypeSales&&(identical(other.ticketTypeId, ticketTypeId) || other.ticketTypeId == ticketTypeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.sold, sold) || other.sold == sold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.fillRate, fillRate) || other.fillRate == fillRate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ticketTypeId,name,price,quantity,sold,revenue,fillRate);

@override
String toString() {
  return 'TicketTypeSales(ticketTypeId: $ticketTypeId, name: $name, price: $price, quantity: $quantity, sold: $sold, revenue: $revenue, fillRate: $fillRate)';
}


}

/// @nodoc
abstract mixin class _$TicketTypeSalesCopyWith<$Res> implements $TicketTypeSalesCopyWith<$Res> {
  factory _$TicketTypeSalesCopyWith(_TicketTypeSales value, $Res Function(_TicketTypeSales) _then) = __$TicketTypeSalesCopyWithImpl;
@override @useResult
$Res call({
 String ticketTypeId, String name, int price, int quantity, int sold, int revenue, double fillRate
});




}
/// @nodoc
class __$TicketTypeSalesCopyWithImpl<$Res>
    implements _$TicketTypeSalesCopyWith<$Res> {
  __$TicketTypeSalesCopyWithImpl(this._self, this._then);

  final _TicketTypeSales _self;
  final $Res Function(_TicketTypeSales) _then;

/// Create a copy of TicketTypeSales
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ticketTypeId = null,Object? name = null,Object? price = null,Object? quantity = null,Object? sold = null,Object? revenue = null,Object? fillRate = null,}) {
  return _then(_TicketTypeSales(
ticketTypeId: null == ticketTypeId ? _self.ticketTypeId : ticketTypeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,fillRate: null == fillRate ? _self.fillRate : fillRate // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$EventStats {

 String get eventId; String get title;@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus get status; int get periodDays;// Sur la période
 int get views; int get visitors; int get paidOrders; int get ticketsSold; int get revenue;/// Commandes payées / visiteurs, en % (null sans visiteur).
 double? get conversionRate;// Depuis le début
 int get totalTicketsSold; int get totalRevenue; int? get capacity; List<TicketTypeSales> get byTicketType; List<DailyPoint> get daily;
/// Create a copy of EventStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventStatsCopyWith<EventStats> get copyWith => _$EventStatsCopyWithImpl<EventStats>(this as EventStats, _$identity);

  /// Serializes this EventStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventStats&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.paidOrders, paidOrders) || other.paidOrders == paidOrders)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.conversionRate, conversionRate) || other.conversionRate == conversionRate)&&(identical(other.totalTicketsSold, totalTicketsSold) || other.totalTicketsSold == totalTicketsSold)&&(identical(other.totalRevenue, totalRevenue) || other.totalRevenue == totalRevenue)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&const DeepCollectionEquality().equals(other.byTicketType, byTicketType)&&const DeepCollectionEquality().equals(other.daily, daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,title,status,periodDays,views,visitors,paidOrders,ticketsSold,revenue,conversionRate,totalTicketsSold,totalRevenue,capacity,const DeepCollectionEquality().hash(byTicketType),const DeepCollectionEquality().hash(daily));

@override
String toString() {
  return 'EventStats(eventId: $eventId, title: $title, status: $status, periodDays: $periodDays, views: $views, visitors: $visitors, paidOrders: $paidOrders, ticketsSold: $ticketsSold, revenue: $revenue, conversionRate: $conversionRate, totalTicketsSold: $totalTicketsSold, totalRevenue: $totalRevenue, capacity: $capacity, byTicketType: $byTicketType, daily: $daily)';
}


}

/// @nodoc
abstract mixin class $EventStatsCopyWith<$Res>  {
  factory $EventStatsCopyWith(EventStats value, $Res Function(EventStats) _then) = _$EventStatsCopyWithImpl;
@useResult
$Res call({
 String eventId, String title,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int periodDays, int views, int visitors, int paidOrders, int ticketsSold, int revenue, double? conversionRate, int totalTicketsSold, int totalRevenue, int? capacity, List<TicketTypeSales> byTicketType, List<DailyPoint> daily
});




}
/// @nodoc
class _$EventStatsCopyWithImpl<$Res>
    implements $EventStatsCopyWith<$Res> {
  _$EventStatsCopyWithImpl(this._self, this._then);

  final EventStats _self;
  final $Res Function(EventStats) _then;

/// Create a copy of EventStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? title = null,Object? status = null,Object? periodDays = null,Object? views = null,Object? visitors = null,Object? paidOrders = null,Object? ticketsSold = null,Object? revenue = null,Object? conversionRate = freezed,Object? totalTicketsSold = null,Object? totalRevenue = null,Object? capacity = freezed,Object? byTicketType = null,Object? daily = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,paidOrders: null == paidOrders ? _self.paidOrders : paidOrders // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,totalTicketsSold: null == totalTicketsSold ? _self.totalTicketsSold : totalTicketsSold // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as int,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,byTicketType: null == byTicketType ? _self.byTicketType : byTicketType // ignore: cast_nullable_to_non_nullable
as List<TicketTypeSales>,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [EventStats].
extension EventStatsPatterns on EventStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventStats value)  $default,){
final _that = this;
switch (_that) {
case _EventStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventStats value)?  $default,){
final _that = this;
switch (_that) {
case _EventStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String title, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int periodDays,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  int totalTicketsSold,  int totalRevenue,  int? capacity,  List<TicketTypeSales> byTicketType,  List<DailyPoint> daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventStats() when $default != null:
return $default(_that.eventId,_that.title,_that.status,_that.periodDays,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.totalTicketsSold,_that.totalRevenue,_that.capacity,_that.byTicketType,_that.daily);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String title, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int periodDays,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  int totalTicketsSold,  int totalRevenue,  int? capacity,  List<TicketTypeSales> byTicketType,  List<DailyPoint> daily)  $default,) {final _that = this;
switch (_that) {
case _EventStats():
return $default(_that.eventId,_that.title,_that.status,_that.periodDays,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.totalTicketsSold,_that.totalRevenue,_that.capacity,_that.byTicketType,_that.daily);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String title, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int periodDays,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  int totalTicketsSold,  int totalRevenue,  int? capacity,  List<TicketTypeSales> byTicketType,  List<DailyPoint> daily)?  $default,) {final _that = this;
switch (_that) {
case _EventStats() when $default != null:
return $default(_that.eventId,_that.title,_that.status,_that.periodDays,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.totalTicketsSold,_that.totalRevenue,_that.capacity,_that.byTicketType,_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventStats implements EventStats {
  const _EventStats({required this.eventId, required this.title, @JsonKey(unknownEnumValue: EventStatus.unknown) required this.status, required this.periodDays, this.views = 0, this.visitors = 0, this.paidOrders = 0, this.ticketsSold = 0, this.revenue = 0, this.conversionRate, this.totalTicketsSold = 0, this.totalRevenue = 0, this.capacity, final  List<TicketTypeSales> byTicketType = const <TicketTypeSales>[], final  List<DailyPoint> daily = const <DailyPoint>[]}): _byTicketType = byTicketType,_daily = daily;
  factory _EventStats.fromJson(Map<String, dynamic> json) => _$EventStatsFromJson(json);

@override final  String eventId;
@override final  String title;
@override@JsonKey(unknownEnumValue: EventStatus.unknown) final  EventStatus status;
@override final  int periodDays;
// Sur la période
@override@JsonKey() final  int views;
@override@JsonKey() final  int visitors;
@override@JsonKey() final  int paidOrders;
@override@JsonKey() final  int ticketsSold;
@override@JsonKey() final  int revenue;
/// Commandes payées / visiteurs, en % (null sans visiteur).
@override final  double? conversionRate;
// Depuis le début
@override@JsonKey() final  int totalTicketsSold;
@override@JsonKey() final  int totalRevenue;
@override final  int? capacity;
 final  List<TicketTypeSales> _byTicketType;
@override@JsonKey() List<TicketTypeSales> get byTicketType {
  if (_byTicketType is EqualUnmodifiableListView) return _byTicketType;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byTicketType);
}

 final  List<DailyPoint> _daily;
@override@JsonKey() List<DailyPoint> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}


/// Create a copy of EventStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventStatsCopyWith<_EventStats> get copyWith => __$EventStatsCopyWithImpl<_EventStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventStats&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.paidOrders, paidOrders) || other.paidOrders == paidOrders)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.conversionRate, conversionRate) || other.conversionRate == conversionRate)&&(identical(other.totalTicketsSold, totalTicketsSold) || other.totalTicketsSold == totalTicketsSold)&&(identical(other.totalRevenue, totalRevenue) || other.totalRevenue == totalRevenue)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&const DeepCollectionEquality().equals(other._byTicketType, _byTicketType)&&const DeepCollectionEquality().equals(other._daily, _daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,title,status,periodDays,views,visitors,paidOrders,ticketsSold,revenue,conversionRate,totalTicketsSold,totalRevenue,capacity,const DeepCollectionEquality().hash(_byTicketType),const DeepCollectionEquality().hash(_daily));

@override
String toString() {
  return 'EventStats(eventId: $eventId, title: $title, status: $status, periodDays: $periodDays, views: $views, visitors: $visitors, paidOrders: $paidOrders, ticketsSold: $ticketsSold, revenue: $revenue, conversionRate: $conversionRate, totalTicketsSold: $totalTicketsSold, totalRevenue: $totalRevenue, capacity: $capacity, byTicketType: $byTicketType, daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$EventStatsCopyWith<$Res> implements $EventStatsCopyWith<$Res> {
  factory _$EventStatsCopyWith(_EventStats value, $Res Function(_EventStats) _then) = __$EventStatsCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String title,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int periodDays, int views, int visitors, int paidOrders, int ticketsSold, int revenue, double? conversionRate, int totalTicketsSold, int totalRevenue, int? capacity, List<TicketTypeSales> byTicketType, List<DailyPoint> daily
});




}
/// @nodoc
class __$EventStatsCopyWithImpl<$Res>
    implements _$EventStatsCopyWith<$Res> {
  __$EventStatsCopyWithImpl(this._self, this._then);

  final _EventStats _self;
  final $Res Function(_EventStats) _then;

/// Create a copy of EventStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? title = null,Object? status = null,Object? periodDays = null,Object? views = null,Object? visitors = null,Object? paidOrders = null,Object? ticketsSold = null,Object? revenue = null,Object? conversionRate = freezed,Object? totalTicketsSold = null,Object? totalRevenue = null,Object? capacity = freezed,Object? byTicketType = null,Object? daily = null,}) {
  return _then(_EventStats(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,paidOrders: null == paidOrders ? _self.paidOrders : paidOrders // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,totalTicketsSold: null == totalTicketsSold ? _self.totalTicketsSold : totalTicketsSold // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as int,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,byTicketType: null == byTicketType ? _self._byTicketType : byTicketType // ignore: cast_nullable_to_non_nullable
as List<TicketTypeSales>,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}


}


/// @nodoc
mixin _$SpaceStats {

 String get spaceId; String get name; int get periodDays; int get views; int get visitors;/// Total actuel.
 int get favorites; double get ratingAvg; int get ratingCount;/// Sur la période.
 int get newReviews; int get announcementViews; List<DailyPoint> get daily;
/// Create a copy of SpaceStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceStatsCopyWith<SpaceStats> get copyWith => _$SpaceStatsCopyWithImpl<SpaceStats>(this as SpaceStats, _$identity);

  /// Serializes this SpaceStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceStats&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.favorites, favorites) || other.favorites == favorites)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.newReviews, newReviews) || other.newReviews == newReviews)&&(identical(other.announcementViews, announcementViews) || other.announcementViews == announcementViews)&&const DeepCollectionEquality().equals(other.daily, daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,spaceId,name,periodDays,views,visitors,favorites,ratingAvg,ratingCount,newReviews,announcementViews,const DeepCollectionEquality().hash(daily));

@override
String toString() {
  return 'SpaceStats(spaceId: $spaceId, name: $name, periodDays: $periodDays, views: $views, visitors: $visitors, favorites: $favorites, ratingAvg: $ratingAvg, ratingCount: $ratingCount, newReviews: $newReviews, announcementViews: $announcementViews, daily: $daily)';
}


}

/// @nodoc
abstract mixin class $SpaceStatsCopyWith<$Res>  {
  factory $SpaceStatsCopyWith(SpaceStats value, $Res Function(SpaceStats) _then) = _$SpaceStatsCopyWithImpl;
@useResult
$Res call({
 String spaceId, String name, int periodDays, int views, int visitors, int favorites, double ratingAvg, int ratingCount, int newReviews, int announcementViews, List<DailyPoint> daily
});




}
/// @nodoc
class _$SpaceStatsCopyWithImpl<$Res>
    implements $SpaceStatsCopyWith<$Res> {
  _$SpaceStatsCopyWithImpl(this._self, this._then);

  final SpaceStats _self;
  final $Res Function(SpaceStats) _then;

/// Create a copy of SpaceStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spaceId = null,Object? name = null,Object? periodDays = null,Object? views = null,Object? visitors = null,Object? favorites = null,Object? ratingAvg = null,Object? ratingCount = null,Object? newReviews = null,Object? announcementViews = null,Object? daily = null,}) {
  return _then(_self.copyWith(
spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as int,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,newReviews: null == newReviews ? _self.newReviews : newReviews // ignore: cast_nullable_to_non_nullable
as int,announcementViews: null == announcementViews ? _self.announcementViews : announcementViews // ignore: cast_nullable_to_non_nullable
as int,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceStats].
extension SpaceStatsPatterns on SpaceStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceStats value)  $default,){
final _that = this;
switch (_that) {
case _SpaceStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceStats value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String spaceId,  String name,  int periodDays,  int views,  int visitors,  int favorites,  double ratingAvg,  int ratingCount,  int newReviews,  int announcementViews,  List<DailyPoint> daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceStats() when $default != null:
return $default(_that.spaceId,_that.name,_that.periodDays,_that.views,_that.visitors,_that.favorites,_that.ratingAvg,_that.ratingCount,_that.newReviews,_that.announcementViews,_that.daily);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String spaceId,  String name,  int periodDays,  int views,  int visitors,  int favorites,  double ratingAvg,  int ratingCount,  int newReviews,  int announcementViews,  List<DailyPoint> daily)  $default,) {final _that = this;
switch (_that) {
case _SpaceStats():
return $default(_that.spaceId,_that.name,_that.periodDays,_that.views,_that.visitors,_that.favorites,_that.ratingAvg,_that.ratingCount,_that.newReviews,_that.announcementViews,_that.daily);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String spaceId,  String name,  int periodDays,  int views,  int visitors,  int favorites,  double ratingAvg,  int ratingCount,  int newReviews,  int announcementViews,  List<DailyPoint> daily)?  $default,) {final _that = this;
switch (_that) {
case _SpaceStats() when $default != null:
return $default(_that.spaceId,_that.name,_that.periodDays,_that.views,_that.visitors,_that.favorites,_that.ratingAvg,_that.ratingCount,_that.newReviews,_that.announcementViews,_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpaceStats implements SpaceStats {
  const _SpaceStats({required this.spaceId, required this.name, required this.periodDays, this.views = 0, this.visitors = 0, this.favorites = 0, this.ratingAvg = 0, this.ratingCount = 0, this.newReviews = 0, this.announcementViews = 0, final  List<DailyPoint> daily = const <DailyPoint>[]}): _daily = daily;
  factory _SpaceStats.fromJson(Map<String, dynamic> json) => _$SpaceStatsFromJson(json);

@override final  String spaceId;
@override final  String name;
@override final  int periodDays;
@override@JsonKey() final  int views;
@override@JsonKey() final  int visitors;
/// Total actuel.
@override@JsonKey() final  int favorites;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
/// Sur la période.
@override@JsonKey() final  int newReviews;
@override@JsonKey() final  int announcementViews;
 final  List<DailyPoint> _daily;
@override@JsonKey() List<DailyPoint> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}


/// Create a copy of SpaceStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceStatsCopyWith<_SpaceStats> get copyWith => __$SpaceStatsCopyWithImpl<_SpaceStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpaceStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceStats&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.favorites, favorites) || other.favorites == favorites)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.newReviews, newReviews) || other.newReviews == newReviews)&&(identical(other.announcementViews, announcementViews) || other.announcementViews == announcementViews)&&const DeepCollectionEquality().equals(other._daily, _daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,spaceId,name,periodDays,views,visitors,favorites,ratingAvg,ratingCount,newReviews,announcementViews,const DeepCollectionEquality().hash(_daily));

@override
String toString() {
  return 'SpaceStats(spaceId: $spaceId, name: $name, periodDays: $periodDays, views: $views, visitors: $visitors, favorites: $favorites, ratingAvg: $ratingAvg, ratingCount: $ratingCount, newReviews: $newReviews, announcementViews: $announcementViews, daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$SpaceStatsCopyWith<$Res> implements $SpaceStatsCopyWith<$Res> {
  factory _$SpaceStatsCopyWith(_SpaceStats value, $Res Function(_SpaceStats) _then) = __$SpaceStatsCopyWithImpl;
@override @useResult
$Res call({
 String spaceId, String name, int periodDays, int views, int visitors, int favorites, double ratingAvg, int ratingCount, int newReviews, int announcementViews, List<DailyPoint> daily
});




}
/// @nodoc
class __$SpaceStatsCopyWithImpl<$Res>
    implements _$SpaceStatsCopyWith<$Res> {
  __$SpaceStatsCopyWithImpl(this._self, this._then);

  final _SpaceStats _self;
  final $Res Function(_SpaceStats) _then;

/// Create a copy of SpaceStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spaceId = null,Object? name = null,Object? periodDays = null,Object? views = null,Object? visitors = null,Object? favorites = null,Object? ratingAvg = null,Object? ratingCount = null,Object? newReviews = null,Object? announcementViews = null,Object? daily = null,}) {
  return _then(_SpaceStats(
spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as int,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,newReviews: null == newReviews ? _self.newReviews : newReviews // ignore: cast_nullable_to_non_nullable
as int,announcementViews: null == announcementViews ? _self.announcementViews : announcementViews // ignore: cast_nullable_to_non_nullable
as int,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}


}


/// @nodoc
mixin _$UpcomingEventStat {

 String get id; String get title; DateTime get startsAt;@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus get status; int get ticketsSold; int? get capacity;
/// Create a copy of UpcomingEventStat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingEventStatCopyWith<UpcomingEventStat> get copyWith => _$UpcomingEventStatCopyWithImpl<UpcomingEventStat>(this as UpcomingEventStat, _$identity);

  /// Serializes this UpcomingEventStat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingEventStat&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,startsAt,status,ticketsSold,capacity);

@override
String toString() {
  return 'UpcomingEventStat(id: $id, title: $title, startsAt: $startsAt, status: $status, ticketsSold: $ticketsSold, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class $UpcomingEventStatCopyWith<$Res>  {
  factory $UpcomingEventStatCopyWith(UpcomingEventStat value, $Res Function(UpcomingEventStat) _then) = _$UpcomingEventStatCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime startsAt,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int ticketsSold, int? capacity
});




}
/// @nodoc
class _$UpcomingEventStatCopyWithImpl<$Res>
    implements $UpcomingEventStatCopyWith<$Res> {
  _$UpcomingEventStatCopyWithImpl(this._self, this._then);

  final UpcomingEventStat _self;
  final $Res Function(UpcomingEventStat) _then;

/// Create a copy of UpcomingEventStat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? status = null,Object? ticketsSold = null,Object? capacity = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingEventStat].
extension UpcomingEventStatPatterns on UpcomingEventStat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingEventStat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingEventStat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingEventStat value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingEventStat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingEventStat value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingEventStat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int ticketsSold,  int? capacity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingEventStat() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.status,_that.ticketsSold,_that.capacity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int ticketsSold,  int? capacity)  $default,) {final _that = this;
switch (_that) {
case _UpcomingEventStat():
return $default(_that.id,_that.title,_that.startsAt,_that.status,_that.ticketsSold,_that.capacity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime startsAt, @JsonKey(unknownEnumValue: EventStatus.unknown)  EventStatus status,  int ticketsSold,  int? capacity)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingEventStat() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.status,_that.ticketsSold,_that.capacity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingEventStat extends UpcomingEventStat {
  const _UpcomingEventStat({required this.id, required this.title, required this.startsAt, @JsonKey(unknownEnumValue: EventStatus.unknown) required this.status, this.ticketsSold = 0, this.capacity}): super._();
  factory _UpcomingEventStat.fromJson(Map<String, dynamic> json) => _$UpcomingEventStatFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime startsAt;
@override@JsonKey(unknownEnumValue: EventStatus.unknown) final  EventStatus status;
@override@JsonKey() final  int ticketsSold;
@override final  int? capacity;

/// Create a copy of UpcomingEventStat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingEventStatCopyWith<_UpcomingEventStat> get copyWith => __$UpcomingEventStatCopyWithImpl<_UpcomingEventStat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingEventStatToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingEventStat&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,startsAt,status,ticketsSold,capacity);

@override
String toString() {
  return 'UpcomingEventStat(id: $id, title: $title, startsAt: $startsAt, status: $status, ticketsSold: $ticketsSold, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class _$UpcomingEventStatCopyWith<$Res> implements $UpcomingEventStatCopyWith<$Res> {
  factory _$UpcomingEventStatCopyWith(_UpcomingEventStat value, $Res Function(_UpcomingEventStat) _then) = __$UpcomingEventStatCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime startsAt,@JsonKey(unknownEnumValue: EventStatus.unknown) EventStatus status, int ticketsSold, int? capacity
});




}
/// @nodoc
class __$UpcomingEventStatCopyWithImpl<$Res>
    implements _$UpcomingEventStatCopyWith<$Res> {
  __$UpcomingEventStatCopyWithImpl(this._self, this._then);

  final _UpcomingEventStat _self;
  final $Res Function(_UpcomingEventStat) _then;

/// Create a copy of UpcomingEventStat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? status = null,Object? ticketsSold = null,Object? capacity = freezed,}) {
  return _then(_UpcomingEventStat(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,capacity: freezed == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$OrganizerDashboard {

 String get organizerId; int get periodDays; int get activeEvents; List<UpcomingEventStat> get upcomingEvents;/// Depuis le début.
 int get totalTicketsSold;// Sur la période
 int get views; int get visitors; int get paidOrders; int get ticketsSold; int get revenue; double? get conversionRate; FinanceBalance get balance; List<DailyPoint> get daily;
/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrganizerDashboardCopyWith<OrganizerDashboard> get copyWith => _$OrganizerDashboardCopyWithImpl<OrganizerDashboard>(this as OrganizerDashboard, _$identity);

  /// Serializes this OrganizerDashboard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrganizerDashboard&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.activeEvents, activeEvents) || other.activeEvents == activeEvents)&&const DeepCollectionEquality().equals(other.upcomingEvents, upcomingEvents)&&(identical(other.totalTicketsSold, totalTicketsSold) || other.totalTicketsSold == totalTicketsSold)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.paidOrders, paidOrders) || other.paidOrders == paidOrders)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.conversionRate, conversionRate) || other.conversionRate == conversionRate)&&(identical(other.balance, balance) || other.balance == balance)&&const DeepCollectionEquality().equals(other.daily, daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,organizerId,periodDays,activeEvents,const DeepCollectionEquality().hash(upcomingEvents),totalTicketsSold,views,visitors,paidOrders,ticketsSold,revenue,conversionRate,balance,const DeepCollectionEquality().hash(daily));

@override
String toString() {
  return 'OrganizerDashboard(organizerId: $organizerId, periodDays: $periodDays, activeEvents: $activeEvents, upcomingEvents: $upcomingEvents, totalTicketsSold: $totalTicketsSold, views: $views, visitors: $visitors, paidOrders: $paidOrders, ticketsSold: $ticketsSold, revenue: $revenue, conversionRate: $conversionRate, balance: $balance, daily: $daily)';
}


}

/// @nodoc
abstract mixin class $OrganizerDashboardCopyWith<$Res>  {
  factory $OrganizerDashboardCopyWith(OrganizerDashboard value, $Res Function(OrganizerDashboard) _then) = _$OrganizerDashboardCopyWithImpl;
@useResult
$Res call({
 String organizerId, int periodDays, int activeEvents, List<UpcomingEventStat> upcomingEvents, int totalTicketsSold, int views, int visitors, int paidOrders, int ticketsSold, int revenue, double? conversionRate, FinanceBalance balance, List<DailyPoint> daily
});


$FinanceBalanceCopyWith<$Res> get balance;

}
/// @nodoc
class _$OrganizerDashboardCopyWithImpl<$Res>
    implements $OrganizerDashboardCopyWith<$Res> {
  _$OrganizerDashboardCopyWithImpl(this._self, this._then);

  final OrganizerDashboard _self;
  final $Res Function(OrganizerDashboard) _then;

/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? organizerId = null,Object? periodDays = null,Object? activeEvents = null,Object? upcomingEvents = null,Object? totalTicketsSold = null,Object? views = null,Object? visitors = null,Object? paidOrders = null,Object? ticketsSold = null,Object? revenue = null,Object? conversionRate = freezed,Object? balance = null,Object? daily = null,}) {
  return _then(_self.copyWith(
organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,activeEvents: null == activeEvents ? _self.activeEvents : activeEvents // ignore: cast_nullable_to_non_nullable
as int,upcomingEvents: null == upcomingEvents ? _self.upcomingEvents : upcomingEvents // ignore: cast_nullable_to_non_nullable
as List<UpcomingEventStat>,totalTicketsSold: null == totalTicketsSold ? _self.totalTicketsSold : totalTicketsSold // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,paidOrders: null == paidOrders ? _self.paidOrders : paidOrders // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as FinanceBalance,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}
/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FinanceBalanceCopyWith<$Res> get balance {
  
  return $FinanceBalanceCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrganizerDashboard].
extension OrganizerDashboardPatterns on OrganizerDashboard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrganizerDashboard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrganizerDashboard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrganizerDashboard value)  $default,){
final _that = this;
switch (_that) {
case _OrganizerDashboard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrganizerDashboard value)?  $default,){
final _that = this;
switch (_that) {
case _OrganizerDashboard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String organizerId,  int periodDays,  int activeEvents,  List<UpcomingEventStat> upcomingEvents,  int totalTicketsSold,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  FinanceBalance balance,  List<DailyPoint> daily)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrganizerDashboard() when $default != null:
return $default(_that.organizerId,_that.periodDays,_that.activeEvents,_that.upcomingEvents,_that.totalTicketsSold,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.balance,_that.daily);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String organizerId,  int periodDays,  int activeEvents,  List<UpcomingEventStat> upcomingEvents,  int totalTicketsSold,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  FinanceBalance balance,  List<DailyPoint> daily)  $default,) {final _that = this;
switch (_that) {
case _OrganizerDashboard():
return $default(_that.organizerId,_that.periodDays,_that.activeEvents,_that.upcomingEvents,_that.totalTicketsSold,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.balance,_that.daily);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String organizerId,  int periodDays,  int activeEvents,  List<UpcomingEventStat> upcomingEvents,  int totalTicketsSold,  int views,  int visitors,  int paidOrders,  int ticketsSold,  int revenue,  double? conversionRate,  FinanceBalance balance,  List<DailyPoint> daily)?  $default,) {final _that = this;
switch (_that) {
case _OrganizerDashboard() when $default != null:
return $default(_that.organizerId,_that.periodDays,_that.activeEvents,_that.upcomingEvents,_that.totalTicketsSold,_that.views,_that.visitors,_that.paidOrders,_that.ticketsSold,_that.revenue,_that.conversionRate,_that.balance,_that.daily);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrganizerDashboard implements OrganizerDashboard {
  const _OrganizerDashboard({required this.organizerId, required this.periodDays, this.activeEvents = 0, final  List<UpcomingEventStat> upcomingEvents = const <UpcomingEventStat>[], this.totalTicketsSold = 0, this.views = 0, this.visitors = 0, this.paidOrders = 0, this.ticketsSold = 0, this.revenue = 0, this.conversionRate, required this.balance, final  List<DailyPoint> daily = const <DailyPoint>[]}): _upcomingEvents = upcomingEvents,_daily = daily;
  factory _OrganizerDashboard.fromJson(Map<String, dynamic> json) => _$OrganizerDashboardFromJson(json);

@override final  String organizerId;
@override final  int periodDays;
@override@JsonKey() final  int activeEvents;
 final  List<UpcomingEventStat> _upcomingEvents;
@override@JsonKey() List<UpcomingEventStat> get upcomingEvents {
  if (_upcomingEvents is EqualUnmodifiableListView) return _upcomingEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upcomingEvents);
}

/// Depuis le début.
@override@JsonKey() final  int totalTicketsSold;
// Sur la période
@override@JsonKey() final  int views;
@override@JsonKey() final  int visitors;
@override@JsonKey() final  int paidOrders;
@override@JsonKey() final  int ticketsSold;
@override@JsonKey() final  int revenue;
@override final  double? conversionRate;
@override final  FinanceBalance balance;
 final  List<DailyPoint> _daily;
@override@JsonKey() List<DailyPoint> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}


/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrganizerDashboardCopyWith<_OrganizerDashboard> get copyWith => __$OrganizerDashboardCopyWithImpl<_OrganizerDashboard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrganizerDashboardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrganizerDashboard&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.periodDays, periodDays) || other.periodDays == periodDays)&&(identical(other.activeEvents, activeEvents) || other.activeEvents == activeEvents)&&const DeepCollectionEquality().equals(other._upcomingEvents, _upcomingEvents)&&(identical(other.totalTicketsSold, totalTicketsSold) || other.totalTicketsSold == totalTicketsSold)&&(identical(other.views, views) || other.views == views)&&(identical(other.visitors, visitors) || other.visitors == visitors)&&(identical(other.paidOrders, paidOrders) || other.paidOrders == paidOrders)&&(identical(other.ticketsSold, ticketsSold) || other.ticketsSold == ticketsSold)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.conversionRate, conversionRate) || other.conversionRate == conversionRate)&&(identical(other.balance, balance) || other.balance == balance)&&const DeepCollectionEquality().equals(other._daily, _daily));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,organizerId,periodDays,activeEvents,const DeepCollectionEquality().hash(_upcomingEvents),totalTicketsSold,views,visitors,paidOrders,ticketsSold,revenue,conversionRate,balance,const DeepCollectionEquality().hash(_daily));

@override
String toString() {
  return 'OrganizerDashboard(organizerId: $organizerId, periodDays: $periodDays, activeEvents: $activeEvents, upcomingEvents: $upcomingEvents, totalTicketsSold: $totalTicketsSold, views: $views, visitors: $visitors, paidOrders: $paidOrders, ticketsSold: $ticketsSold, revenue: $revenue, conversionRate: $conversionRate, balance: $balance, daily: $daily)';
}


}

/// @nodoc
abstract mixin class _$OrganizerDashboardCopyWith<$Res> implements $OrganizerDashboardCopyWith<$Res> {
  factory _$OrganizerDashboardCopyWith(_OrganizerDashboard value, $Res Function(_OrganizerDashboard) _then) = __$OrganizerDashboardCopyWithImpl;
@override @useResult
$Res call({
 String organizerId, int periodDays, int activeEvents, List<UpcomingEventStat> upcomingEvents, int totalTicketsSold, int views, int visitors, int paidOrders, int ticketsSold, int revenue, double? conversionRate, FinanceBalance balance, List<DailyPoint> daily
});


@override $FinanceBalanceCopyWith<$Res> get balance;

}
/// @nodoc
class __$OrganizerDashboardCopyWithImpl<$Res>
    implements _$OrganizerDashboardCopyWith<$Res> {
  __$OrganizerDashboardCopyWithImpl(this._self, this._then);

  final _OrganizerDashboard _self;
  final $Res Function(_OrganizerDashboard) _then;

/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? organizerId = null,Object? periodDays = null,Object? activeEvents = null,Object? upcomingEvents = null,Object? totalTicketsSold = null,Object? views = null,Object? visitors = null,Object? paidOrders = null,Object? ticketsSold = null,Object? revenue = null,Object? conversionRate = freezed,Object? balance = null,Object? daily = null,}) {
  return _then(_OrganizerDashboard(
organizerId: null == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String,periodDays: null == periodDays ? _self.periodDays : periodDays // ignore: cast_nullable_to_non_nullable
as int,activeEvents: null == activeEvents ? _self.activeEvents : activeEvents // ignore: cast_nullable_to_non_nullable
as int,upcomingEvents: null == upcomingEvents ? _self._upcomingEvents : upcomingEvents // ignore: cast_nullable_to_non_nullable
as List<UpcomingEventStat>,totalTicketsSold: null == totalTicketsSold ? _self.totalTicketsSold : totalTicketsSold // ignore: cast_nullable_to_non_nullable
as int,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,visitors: null == visitors ? _self.visitors : visitors // ignore: cast_nullable_to_non_nullable
as int,paidOrders: null == paidOrders ? _self.paidOrders : paidOrders // ignore: cast_nullable_to_non_nullable
as int,ticketsSold: null == ticketsSold ? _self.ticketsSold : ticketsSold // ignore: cast_nullable_to_non_nullable
as int,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as int,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as FinanceBalance,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DailyPoint>,
  ));
}

/// Create a copy of OrganizerDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FinanceBalanceCopyWith<$Res> get balance {
  
  return $FinanceBalanceCopyWith<$Res>(_self.balance, (value) {
    return _then(_self.copyWith(balance: value));
  });
}
}

// dart format on
