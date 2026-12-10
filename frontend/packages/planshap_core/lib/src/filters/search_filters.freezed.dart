// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchFilters {

/// Recherche texte (sans accents, tolérante aux fautes côté backend).
 String? get q;// --- Catégories ---
/// Chips d'événements (concerts, soirees…) : combinées en OU.
 Set<String> get categorySlugs;/// Lieux : une seule catégorie (restaurants, hotels…).
 String? get spaceCategorySlug; String? get spaceTypeId;// --- Portée (page d'un organisateur, d'un lieu) ---
 String? get organizerId; String? get spaceId;// --- Localisation ---
 String? get cityId; String? get communeId; String? get neighborhoodId; double? get lat; double? get lng; double? get radiusKm;// --- Prix (événements, annonces, flux) ---
 PriceFilter? get price; int? get priceMin; int? get priceMax;// --- Dates (événements, annonces, flux) ---
 DatePreset? get datePreset; DateTime? get dateFrom; DateTime? get dateTo;// --- Lieux ---
 Set<PriceLevel> get priceLevels; double? get minRating; bool get openNow;/// Services requis : TOUS doivent être présents.
 Set<String> get serviceIds;// --- Annonces ---
 Set<AnnouncementType> get announcementTypes;// --- Flux ---
 FeedKind get feedKind;// --- Commun ---
 bool get featuredOnly; SearchSort? get sort;
/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<SearchFilters> get copyWith => _$SearchFiltersCopyWithImpl<SearchFilters>(this as SearchFilters, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchFilters&&(identical(other.q, q) || other.q == q)&&const DeepCollectionEquality().equals(other.categorySlugs, categorySlugs)&&(identical(other.spaceCategorySlug, spaceCategorySlug) || other.spaceCategorySlug == spaceCategorySlug)&&(identical(other.spaceTypeId, spaceTypeId) || other.spaceTypeId == spaceTypeId)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.price, price) || other.price == price)&&(identical(other.priceMin, priceMin) || other.priceMin == priceMin)&&(identical(other.priceMax, priceMax) || other.priceMax == priceMax)&&(identical(other.datePreset, datePreset) || other.datePreset == datePreset)&&(identical(other.dateFrom, dateFrom) || other.dateFrom == dateFrom)&&(identical(other.dateTo, dateTo) || other.dateTo == dateTo)&&const DeepCollectionEquality().equals(other.priceLevels, priceLevels)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&const DeepCollectionEquality().equals(other.serviceIds, serviceIds)&&const DeepCollectionEquality().equals(other.announcementTypes, announcementTypes)&&(identical(other.feedKind, feedKind) || other.feedKind == feedKind)&&(identical(other.featuredOnly, featuredOnly) || other.featuredOnly == featuredOnly)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hashAll([runtimeType,q,const DeepCollectionEquality().hash(categorySlugs),spaceCategorySlug,spaceTypeId,organizerId,spaceId,cityId,communeId,neighborhoodId,lat,lng,radiusKm,price,priceMin,priceMax,datePreset,dateFrom,dateTo,const DeepCollectionEquality().hash(priceLevels),minRating,openNow,const DeepCollectionEquality().hash(serviceIds),const DeepCollectionEquality().hash(announcementTypes),feedKind,featuredOnly,sort]);

@override
String toString() {
  return 'SearchFilters(q: $q, categorySlugs: $categorySlugs, spaceCategorySlug: $spaceCategorySlug, spaceTypeId: $spaceTypeId, organizerId: $organizerId, spaceId: $spaceId, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, lat: $lat, lng: $lng, radiusKm: $radiusKm, price: $price, priceMin: $priceMin, priceMax: $priceMax, datePreset: $datePreset, dateFrom: $dateFrom, dateTo: $dateTo, priceLevels: $priceLevels, minRating: $minRating, openNow: $openNow, serviceIds: $serviceIds, announcementTypes: $announcementTypes, feedKind: $feedKind, featuredOnly: $featuredOnly, sort: $sort)';
}


}

/// @nodoc
abstract mixin class $SearchFiltersCopyWith<$Res>  {
  factory $SearchFiltersCopyWith(SearchFilters value, $Res Function(SearchFilters) _then) = _$SearchFiltersCopyWithImpl;
@useResult
$Res call({
 String? q, Set<String> categorySlugs, String? spaceCategorySlug, String? spaceTypeId, String? organizerId, String? spaceId, String? cityId, String? communeId, String? neighborhoodId, double? lat, double? lng, double? radiusKm, PriceFilter? price, int? priceMin, int? priceMax, DatePreset? datePreset, DateTime? dateFrom, DateTime? dateTo, Set<PriceLevel> priceLevels, double? minRating, bool openNow, Set<String> serviceIds, Set<AnnouncementType> announcementTypes, FeedKind feedKind, bool featuredOnly, SearchSort? sort
});




}
/// @nodoc
class _$SearchFiltersCopyWithImpl<$Res>
    implements $SearchFiltersCopyWith<$Res> {
  _$SearchFiltersCopyWithImpl(this._self, this._then);

  final SearchFilters _self;
  final $Res Function(SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? q = freezed,Object? categorySlugs = null,Object? spaceCategorySlug = freezed,Object? spaceTypeId = freezed,Object? organizerId = freezed,Object? spaceId = freezed,Object? cityId = freezed,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? lat = freezed,Object? lng = freezed,Object? radiusKm = freezed,Object? price = freezed,Object? priceMin = freezed,Object? priceMax = freezed,Object? datePreset = freezed,Object? dateFrom = freezed,Object? dateTo = freezed,Object? priceLevels = null,Object? minRating = freezed,Object? openNow = null,Object? serviceIds = null,Object? announcementTypes = null,Object? feedKind = null,Object? featuredOnly = null,Object? sort = freezed,}) {
  return _then(_self.copyWith(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,categorySlugs: null == categorySlugs ? _self.categorySlugs : categorySlugs // ignore: cast_nullable_to_non_nullable
as Set<String>,spaceCategorySlug: freezed == spaceCategorySlug ? _self.spaceCategorySlug : spaceCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,spaceTypeId: freezed == spaceTypeId ? _self.spaceTypeId : spaceTypeId // ignore: cast_nullable_to_non_nullable
as String?,organizerId: freezed == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusKm: freezed == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceFilter?,priceMin: freezed == priceMin ? _self.priceMin : priceMin // ignore: cast_nullable_to_non_nullable
as int?,priceMax: freezed == priceMax ? _self.priceMax : priceMax // ignore: cast_nullable_to_non_nullable
as int?,datePreset: freezed == datePreset ? _self.datePreset : datePreset // ignore: cast_nullable_to_non_nullable
as DatePreset?,dateFrom: freezed == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,dateTo: freezed == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime?,priceLevels: null == priceLevels ? _self.priceLevels : priceLevels // ignore: cast_nullable_to_non_nullable
as Set<PriceLevel>,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,announcementTypes: null == announcementTypes ? _self.announcementTypes : announcementTypes // ignore: cast_nullable_to_non_nullable
as Set<AnnouncementType>,feedKind: null == feedKind ? _self.feedKind : feedKind // ignore: cast_nullable_to_non_nullable
as FeedKind,featuredOnly: null == featuredOnly ? _self.featuredOnly : featuredOnly // ignore: cast_nullable_to_non_nullable
as bool,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SearchSort?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchFilters].
extension SearchFiltersPatterns on SearchFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchFilters value)  $default,){
final _that = this;
switch (_that) {
case _SearchFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchFilters value)?  $default,){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? q,  Set<String> categorySlugs,  String? spaceCategorySlug,  String? spaceTypeId,  String? organizerId,  String? spaceId,  String? cityId,  String? communeId,  String? neighborhoodId,  double? lat,  double? lng,  double? radiusKm,  PriceFilter? price,  int? priceMin,  int? priceMax,  DatePreset? datePreset,  DateTime? dateFrom,  DateTime? dateTo,  Set<PriceLevel> priceLevels,  double? minRating,  bool openNow,  Set<String> serviceIds,  Set<AnnouncementType> announcementTypes,  FeedKind feedKind,  bool featuredOnly,  SearchSort? sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.q,_that.categorySlugs,_that.spaceCategorySlug,_that.spaceTypeId,_that.organizerId,_that.spaceId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.lat,_that.lng,_that.radiusKm,_that.price,_that.priceMin,_that.priceMax,_that.datePreset,_that.dateFrom,_that.dateTo,_that.priceLevels,_that.minRating,_that.openNow,_that.serviceIds,_that.announcementTypes,_that.feedKind,_that.featuredOnly,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? q,  Set<String> categorySlugs,  String? spaceCategorySlug,  String? spaceTypeId,  String? organizerId,  String? spaceId,  String? cityId,  String? communeId,  String? neighborhoodId,  double? lat,  double? lng,  double? radiusKm,  PriceFilter? price,  int? priceMin,  int? priceMax,  DatePreset? datePreset,  DateTime? dateFrom,  DateTime? dateTo,  Set<PriceLevel> priceLevels,  double? minRating,  bool openNow,  Set<String> serviceIds,  Set<AnnouncementType> announcementTypes,  FeedKind feedKind,  bool featuredOnly,  SearchSort? sort)  $default,) {final _that = this;
switch (_that) {
case _SearchFilters():
return $default(_that.q,_that.categorySlugs,_that.spaceCategorySlug,_that.spaceTypeId,_that.organizerId,_that.spaceId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.lat,_that.lng,_that.radiusKm,_that.price,_that.priceMin,_that.priceMax,_that.datePreset,_that.dateFrom,_that.dateTo,_that.priceLevels,_that.minRating,_that.openNow,_that.serviceIds,_that.announcementTypes,_that.feedKind,_that.featuredOnly,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? q,  Set<String> categorySlugs,  String? spaceCategorySlug,  String? spaceTypeId,  String? organizerId,  String? spaceId,  String? cityId,  String? communeId,  String? neighborhoodId,  double? lat,  double? lng,  double? radiusKm,  PriceFilter? price,  int? priceMin,  int? priceMax,  DatePreset? datePreset,  DateTime? dateFrom,  DateTime? dateTo,  Set<PriceLevel> priceLevels,  double? minRating,  bool openNow,  Set<String> serviceIds,  Set<AnnouncementType> announcementTypes,  FeedKind feedKind,  bool featuredOnly,  SearchSort? sort)?  $default,) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.q,_that.categorySlugs,_that.spaceCategorySlug,_that.spaceTypeId,_that.organizerId,_that.spaceId,_that.cityId,_that.communeId,_that.neighborhoodId,_that.lat,_that.lng,_that.radiusKm,_that.price,_that.priceMin,_that.priceMax,_that.datePreset,_that.dateFrom,_that.dateTo,_that.priceLevels,_that.minRating,_that.openNow,_that.serviceIds,_that.announcementTypes,_that.feedKind,_that.featuredOnly,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _SearchFilters extends SearchFilters {
  const _SearchFilters({this.q, final  Set<String> categorySlugs = const <String>{}, this.spaceCategorySlug, this.spaceTypeId, this.organizerId, this.spaceId, this.cityId, this.communeId, this.neighborhoodId, this.lat, this.lng, this.radiusKm, this.price, this.priceMin, this.priceMax, this.datePreset, this.dateFrom, this.dateTo, final  Set<PriceLevel> priceLevels = const <PriceLevel>{}, this.minRating, this.openNow = false, final  Set<String> serviceIds = const <String>{}, final  Set<AnnouncementType> announcementTypes = const <AnnouncementType>{}, this.feedKind = FeedKind.all, this.featuredOnly = false, this.sort}): _categorySlugs = categorySlugs,_priceLevels = priceLevels,_serviceIds = serviceIds,_announcementTypes = announcementTypes,super._();
  

/// Recherche texte (sans accents, tolérante aux fautes côté backend).
@override final  String? q;
// --- Catégories ---
/// Chips d'événements (concerts, soirees…) : combinées en OU.
 final  Set<String> _categorySlugs;
// --- Catégories ---
/// Chips d'événements (concerts, soirees…) : combinées en OU.
@override@JsonKey() Set<String> get categorySlugs {
  if (_categorySlugs is EqualUnmodifiableSetView) return _categorySlugs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_categorySlugs);
}

/// Lieux : une seule catégorie (restaurants, hotels…).
@override final  String? spaceCategorySlug;
@override final  String? spaceTypeId;
// --- Portée (page d'un organisateur, d'un lieu) ---
@override final  String? organizerId;
@override final  String? spaceId;
// --- Localisation ---
@override final  String? cityId;
@override final  String? communeId;
@override final  String? neighborhoodId;
@override final  double? lat;
@override final  double? lng;
@override final  double? radiusKm;
// --- Prix (événements, annonces, flux) ---
@override final  PriceFilter? price;
@override final  int? priceMin;
@override final  int? priceMax;
// --- Dates (événements, annonces, flux) ---
@override final  DatePreset? datePreset;
@override final  DateTime? dateFrom;
@override final  DateTime? dateTo;
// --- Lieux ---
 final  Set<PriceLevel> _priceLevels;
// --- Lieux ---
@override@JsonKey() Set<PriceLevel> get priceLevels {
  if (_priceLevels is EqualUnmodifiableSetView) return _priceLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_priceLevels);
}

@override final  double? minRating;
@override@JsonKey() final  bool openNow;
/// Services requis : TOUS doivent être présents.
 final  Set<String> _serviceIds;
/// Services requis : TOUS doivent être présents.
@override@JsonKey() Set<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableSetView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_serviceIds);
}

// --- Annonces ---
 final  Set<AnnouncementType> _announcementTypes;
// --- Annonces ---
@override@JsonKey() Set<AnnouncementType> get announcementTypes {
  if (_announcementTypes is EqualUnmodifiableSetView) return _announcementTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_announcementTypes);
}

// --- Flux ---
@override@JsonKey() final  FeedKind feedKind;
// --- Commun ---
@override@JsonKey() final  bool featuredOnly;
@override final  SearchSort? sort;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchFiltersCopyWith<_SearchFilters> get copyWith => __$SearchFiltersCopyWithImpl<_SearchFilters>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchFilters&&(identical(other.q, q) || other.q == q)&&const DeepCollectionEquality().equals(other._categorySlugs, _categorySlugs)&&(identical(other.spaceCategorySlug, spaceCategorySlug) || other.spaceCategorySlug == spaceCategorySlug)&&(identical(other.spaceTypeId, spaceTypeId) || other.spaceTypeId == spaceTypeId)&&(identical(other.organizerId, organizerId) || other.organizerId == organizerId)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.neighborhoodId, neighborhoodId) || other.neighborhoodId == neighborhoodId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.price, price) || other.price == price)&&(identical(other.priceMin, priceMin) || other.priceMin == priceMin)&&(identical(other.priceMax, priceMax) || other.priceMax == priceMax)&&(identical(other.datePreset, datePreset) || other.datePreset == datePreset)&&(identical(other.dateFrom, dateFrom) || other.dateFrom == dateFrom)&&(identical(other.dateTo, dateTo) || other.dateTo == dateTo)&&const DeepCollectionEquality().equals(other._priceLevels, _priceLevels)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&const DeepCollectionEquality().equals(other._serviceIds, _serviceIds)&&const DeepCollectionEquality().equals(other._announcementTypes, _announcementTypes)&&(identical(other.feedKind, feedKind) || other.feedKind == feedKind)&&(identical(other.featuredOnly, featuredOnly) || other.featuredOnly == featuredOnly)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hashAll([runtimeType,q,const DeepCollectionEquality().hash(_categorySlugs),spaceCategorySlug,spaceTypeId,organizerId,spaceId,cityId,communeId,neighborhoodId,lat,lng,radiusKm,price,priceMin,priceMax,datePreset,dateFrom,dateTo,const DeepCollectionEquality().hash(_priceLevels),minRating,openNow,const DeepCollectionEquality().hash(_serviceIds),const DeepCollectionEquality().hash(_announcementTypes),feedKind,featuredOnly,sort]);

@override
String toString() {
  return 'SearchFilters(q: $q, categorySlugs: $categorySlugs, spaceCategorySlug: $spaceCategorySlug, spaceTypeId: $spaceTypeId, organizerId: $organizerId, spaceId: $spaceId, cityId: $cityId, communeId: $communeId, neighborhoodId: $neighborhoodId, lat: $lat, lng: $lng, radiusKm: $radiusKm, price: $price, priceMin: $priceMin, priceMax: $priceMax, datePreset: $datePreset, dateFrom: $dateFrom, dateTo: $dateTo, priceLevels: $priceLevels, minRating: $minRating, openNow: $openNow, serviceIds: $serviceIds, announcementTypes: $announcementTypes, feedKind: $feedKind, featuredOnly: $featuredOnly, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$SearchFiltersCopyWith<$Res> implements $SearchFiltersCopyWith<$Res> {
  factory _$SearchFiltersCopyWith(_SearchFilters value, $Res Function(_SearchFilters) _then) = __$SearchFiltersCopyWithImpl;
@override @useResult
$Res call({
 String? q, Set<String> categorySlugs, String? spaceCategorySlug, String? spaceTypeId, String? organizerId, String? spaceId, String? cityId, String? communeId, String? neighborhoodId, double? lat, double? lng, double? radiusKm, PriceFilter? price, int? priceMin, int? priceMax, DatePreset? datePreset, DateTime? dateFrom, DateTime? dateTo, Set<PriceLevel> priceLevels, double? minRating, bool openNow, Set<String> serviceIds, Set<AnnouncementType> announcementTypes, FeedKind feedKind, bool featuredOnly, SearchSort? sort
});




}
/// @nodoc
class __$SearchFiltersCopyWithImpl<$Res>
    implements _$SearchFiltersCopyWith<$Res> {
  __$SearchFiltersCopyWithImpl(this._self, this._then);

  final _SearchFilters _self;
  final $Res Function(_SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? q = freezed,Object? categorySlugs = null,Object? spaceCategorySlug = freezed,Object? spaceTypeId = freezed,Object? organizerId = freezed,Object? spaceId = freezed,Object? cityId = freezed,Object? communeId = freezed,Object? neighborhoodId = freezed,Object? lat = freezed,Object? lng = freezed,Object? radiusKm = freezed,Object? price = freezed,Object? priceMin = freezed,Object? priceMax = freezed,Object? datePreset = freezed,Object? dateFrom = freezed,Object? dateTo = freezed,Object? priceLevels = null,Object? minRating = freezed,Object? openNow = null,Object? serviceIds = null,Object? announcementTypes = null,Object? feedKind = null,Object? featuredOnly = null,Object? sort = freezed,}) {
  return _then(_SearchFilters(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,categorySlugs: null == categorySlugs ? _self._categorySlugs : categorySlugs // ignore: cast_nullable_to_non_nullable
as Set<String>,spaceCategorySlug: freezed == spaceCategorySlug ? _self.spaceCategorySlug : spaceCategorySlug // ignore: cast_nullable_to_non_nullable
as String?,spaceTypeId: freezed == spaceTypeId ? _self.spaceTypeId : spaceTypeId // ignore: cast_nullable_to_non_nullable
as String?,organizerId: freezed == organizerId ? _self.organizerId : organizerId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,communeId: freezed == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as String?,neighborhoodId: freezed == neighborhoodId ? _self.neighborhoodId : neighborhoodId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusKm: freezed == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceFilter?,priceMin: freezed == priceMin ? _self.priceMin : priceMin // ignore: cast_nullable_to_non_nullable
as int?,priceMax: freezed == priceMax ? _self.priceMax : priceMax // ignore: cast_nullable_to_non_nullable
as int?,datePreset: freezed == datePreset ? _self.datePreset : datePreset // ignore: cast_nullable_to_non_nullable
as DatePreset?,dateFrom: freezed == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,dateTo: freezed == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime?,priceLevels: null == priceLevels ? _self._priceLevels : priceLevels // ignore: cast_nullable_to_non_nullable
as Set<PriceLevel>,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,announcementTypes: null == announcementTypes ? _self._announcementTypes : announcementTypes // ignore: cast_nullable_to_non_nullable
as Set<AnnouncementType>,feedKind: null == feedKind ? _self.feedKind : feedKind // ignore: cast_nullable_to_non_nullable
as FeedKind,featuredOnly: null == featuredOnly ? _self.featuredOnly : featuredOnly // ignore: cast_nullable_to_non_nullable
as bool,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SearchSort?,
  ));
}


}

// dart format on
