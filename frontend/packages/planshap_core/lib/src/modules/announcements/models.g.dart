// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AnnouncementSpace _$AnnouncementSpaceFromJson(Map<String, dynamic> json) =>
    _AnnouncementSpace(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      cityName: json['city_name'] as String,
      communeName: json['commune_name'] as String?,
    );

Map<String, dynamic> _$AnnouncementSpaceToJson(_AnnouncementSpace instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'city_name': instance.cityName,
      'commune_name': instance.communeName,
    };

_AnnouncementSummary _$AnnouncementSummaryFromJson(Map<String, dynamic> json) =>
    _AnnouncementSummary(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      type: $enumDecode(
        _$AnnouncementTypeEnumMap,
        json['type'],
        unknownValue: AnnouncementType.unknown,
      ),
      imageUrl: json['image_url'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] == null
          ? null
          : DateTime.parse(json['ends_at'] as String),
      isFree: json['is_free'] as bool? ?? false,
      priceFrom: (json['price_from'] as num?)?.toInt(),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => EventCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EventCategory>[],
      space: AnnouncementSpace.fromJson(json['space'] as Map<String, dynamic>),
      distanceM: (json['distance_m'] as num?)?.toInt(),
      isFeatured: json['is_featured'] as bool? ?? false,
      isPast: json['is_past'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );

Map<String, dynamic> _$AnnouncementSummaryToJson(
  _AnnouncementSummary instance,
) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'title': instance.title,
  'type': _$AnnouncementTypeEnumMap[instance.type]!,
  'image_url': instance.imageUrl,
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt?.toIso8601String(),
  'is_free': instance.isFree,
  'price_from': instance.priceFrom,
  'categories': instance.categories.map((e) => e.toJson()).toList(),
  'space': instance.space.toJson(),
  'distance_m': instance.distanceM,
  'is_featured': instance.isFeatured,
  'is_past': instance.isPast,
  'is_favorite': instance.isFavorite,
};

const _$AnnouncementTypeEnumMap = {
  AnnouncementType.promotion: 'promotion',
  AnnouncementType.happyHour: 'happy_hour',
  AnnouncementType.party: 'party',
  AnnouncementType.information: 'information',
  AnnouncementType.novelty: 'new',
  AnnouncementType.specialOffer: 'special_offer',
  AnnouncementType.entertainment: 'entertainment',
  AnnouncementType.unknown: 'unknown',
};

_AnnouncementDetail _$AnnouncementDetailFromJson(Map<String, dynamic> json) =>
    _AnnouncementDetail(
      summary: AnnouncementSummary.fromJson(
        readSelf(json, 'summary') as Map<String, dynamic>,
      ),
      description: json['description'] as String?,
      address: json['address'] as String?,
      coordinates: json['coordinates'] == null
          ? null
          : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      shareUrl: json['share_url'] as String,
    );

Map<String, dynamic> _$AnnouncementDetailToJson(_AnnouncementDetail instance) =>
    <String, dynamic>{
      'description': instance.description,
      'address': instance.address,
      'coordinates': instance.coordinates?.toJson(),
      'phone': instance.phone,
      'whatsapp': instance.whatsapp,
      'share_url': instance.shareUrl,
    };
