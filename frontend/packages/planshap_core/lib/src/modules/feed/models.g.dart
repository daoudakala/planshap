// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedCategory _$FeedCategoryFromJson(Map<String, dynamic> json) =>
    _FeedCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String? ?? '',
      color: json['color'] as String? ?? '',
    );

Map<String, dynamic> _$FeedCategoryToJson(_FeedCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'icon': instance.icon,
      'color': instance.color,
    };

_FeedCard _$FeedCardFromJson(Map<String, dynamic> json) => _FeedCard(
  kind: $enumDecode(
    _$FeedCardKindEnumMap,
    json['kind'],
    unknownValue: FeedCardKind.unknown,
  ),
  id: json['id'] as String,
  slug: json['slug'] as String,
  title: json['title'] as String,
  imageUrl: json['image_url'] as String?,
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: json['ends_at'] == null
      ? null
      : DateTime.parse(json['ends_at'] as String),
  isFree: json['is_free'] as bool? ?? false,
  priceFrom: (json['price_from'] as num?)?.toInt(),
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => FeedCategory.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <FeedCategory>[],
  placeName: json['place_name'] as String,
  placeSlug: json['place_slug'] as String?,
  communeName: json['commune_name'] as String?,
  cityName: json['city_name'] as String,
  organizerName: json['organizer_name'] as String?,
  hasTicketing: json['has_ticketing'] as bool? ?? false,
  distanceM: (json['distance_m'] as num?)?.toInt(),
  isFeatured: json['is_featured'] as bool? ?? false,
  isPast: json['is_past'] as bool? ?? false,
  isFavorite: json['is_favorite'] as bool? ?? false,
);

Map<String, dynamic> _$FeedCardToJson(_FeedCard instance) => <String, dynamic>{
  'kind': _$FeedCardKindEnumMap[instance.kind]!,
  'id': instance.id,
  'slug': instance.slug,
  'title': instance.title,
  'image_url': instance.imageUrl,
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt?.toIso8601String(),
  'is_free': instance.isFree,
  'price_from': instance.priceFrom,
  'categories': instance.categories.map((e) => e.toJson()).toList(),
  'place_name': instance.placeName,
  'place_slug': instance.placeSlug,
  'commune_name': instance.communeName,
  'city_name': instance.cityName,
  'organizer_name': instance.organizerName,
  'has_ticketing': instance.hasTicketing,
  'distance_m': instance.distanceM,
  'is_featured': instance.isFeatured,
  'is_past': instance.isPast,
  'is_favorite': instance.isFavorite,
};

const _$FeedCardKindEnumMap = {
  FeedCardKind.event: 'event',
  FeedCardKind.announcement: 'announcement',
  FeedCardKind.unknown: 'unknown',
};

_HomeData _$HomeDataFromJson(Map<String, dynamic> json) => _HomeData(
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => CatalogCategory.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CatalogCategory>[],
  eventCategories:
      (json['event_categories'] as List<dynamic>?)
          ?.map((e) => EventCategory.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EventCategory>[],
  nearbySpaces:
      (json['nearby_spaces'] as List<dynamic>?)
          ?.map((e) => SpaceSummary.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SpaceSummary>[],
  featured:
      (json['featured'] as List<dynamic>?)
          ?.map((e) => FeedCard.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <FeedCard>[],
  destinations:
      (json['destinations'] as List<dynamic>?)
          ?.map((e) => City.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <City>[],
);

Map<String, dynamic> _$HomeDataToJson(_HomeData instance) => <String, dynamic>{
  'categories': instance.categories.map((e) => e.toJson()).toList(),
  'event_categories': instance.eventCategories.map((e) => e.toJson()).toList(),
  'nearby_spaces': instance.nearbySpaces.map((e) => e.toJson()).toList(),
  'featured': instance.featured.map((e) => e.toJson()).toList(),
  'destinations': instance.destinations.map((e) => e.toJson()).toList(),
};
