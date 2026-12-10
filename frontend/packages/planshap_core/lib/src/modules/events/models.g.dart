// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventVenue _$EventVenueFromJson(Map<String, dynamic> json) => _EventVenue(
  name: json['name'] as String,
  spaceId: json['space_id'] as String?,
  spaceSlug: json['space_slug'] as String?,
  cityName: json['city_name'] as String,
  communeName: json['commune_name'] as String?,
);

Map<String, dynamic> _$EventVenueToJson(_EventVenue instance) =>
    <String, dynamic>{
      'name': instance.name,
      'space_id': instance.spaceId,
      'space_slug': instance.spaceSlug,
      'city_name': instance.cityName,
      'commune_name': instance.communeName,
    };

_EventOrganizer _$EventOrganizerFromJson(Map<String, dynamic> json) =>
    _EventOrganizer(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
    );

Map<String, dynamic> _$EventOrganizerToJson(_EventOrganizer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'logo_url': instance.logoUrl,
      'is_verified': instance.isVerified,
    };

_EventSummary _$EventSummaryFromJson(Map<String, dynamic> json) =>
    _EventSummary(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      coverUrl: json['cover_url'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      isFree: json['is_free'] as bool? ?? false,
      priceFrom: (json['price_from'] as num?)?.toInt(),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => EventCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EventCategory>[],
      venue: EventVenue.fromJson(json['venue'] as Map<String, dynamic>),
      organizer: EventOrganizer.fromJson(
        json['organizer'] as Map<String, dynamic>,
      ),
      distanceM: (json['distance_m'] as num?)?.toInt(),
      isFeatured: json['is_featured'] as bool? ?? false,
      isPast: json['is_past'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );

Map<String, dynamic> _$EventSummaryToJson(_EventSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'title': instance.title,
      'cover_url': instance.coverUrl,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'is_free': instance.isFree,
      'price_from': instance.priceFrom,
      'categories': instance.categories.map((e) => e.toJson()).toList(),
      'venue': instance.venue.toJson(),
      'organizer': instance.organizer.toJson(),
      'distance_m': instance.distanceM,
      'is_featured': instance.isFeatured,
      'is_past': instance.isPast,
      'is_favorite': instance.isFavorite,
    };

_EventDetail _$EventDetailFromJson(Map<String, dynamic> json) => _EventDetail(
  summary: EventSummary.fromJson(
    readSelf(json, 'summary') as Map<String, dynamic>,
  ),
  description: json['description'] as String?,
  address: json['address'] as String?,
  neighborhoodName: json['neighborhood_name'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
  minAge: (json['min_age'] as num?)?.toInt(),
  contactPhone: json['contact_phone'] as String?,
  contactWhatsapp: json['contact_whatsapp'] as String?,
  shareUrl: json['share_url'] as String,
);

Map<String, dynamic> _$EventDetailToJson(_EventDetail instance) =>
    <String, dynamic>{
      'description': instance.description,
      'address': instance.address,
      'neighborhood_name': instance.neighborhoodName,
      'coordinates': instance.coordinates?.toJson(),
      'min_age': instance.minAge,
      'contact_phone': instance.contactPhone,
      'contact_whatsapp': instance.contactWhatsapp,
      'share_url': instance.shareUrl,
    };
