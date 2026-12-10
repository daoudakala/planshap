// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Coordinates _$CoordinatesFromJson(Map<String, dynamic> json) => _Coordinates(
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$CoordinatesToJson(_Coordinates instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

_City _$CityFromJson(Map<String, dynamic> json) => _City(
  id: json['id'] as String,
  regionId: json['region_id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
  coordinates: json['coordinates'] == null
      ? null
      : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
  description: json['description'] as String?,
  coverImageUrl: json['cover_image_url'] as String?,
  isFeatured: json['is_featured'] as bool? ?? false,
);

Map<String, dynamic> _$CityToJson(_City instance) => <String, dynamic>{
  'id': instance.id,
  'region_id': instance.regionId,
  'name': instance.name,
  'slug': instance.slug,
  'coordinates': instance.coordinates?.toJson(),
  'description': instance.description,
  'cover_image_url': instance.coverImageUrl,
  'is_featured': instance.isFeatured,
};

_LocationOption _$LocationOptionFromJson(Map<String, dynamic> json) =>
    _LocationOption(
      id: json['id'] as String,
      level: $enumDecode(
        _$LocationLevelEnumMap,
        json['level'],
        unknownValue: LocationLevel.unknown,
      ),
      name: json['name'] as String,
      label: json['label'] as String,
      cityId: json['city_id'] as String,
      coordinates: json['coordinates'] == null
          ? null
          : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LocationOptionToJson(_LocationOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'level': _$LocationLevelEnumMap[instance.level]!,
      'name': instance.name,
      'label': instance.label,
      'city_id': instance.cityId,
      'coordinates': instance.coordinates?.toJson(),
    };

const _$LocationLevelEnumMap = {
  LocationLevel.city: 'city',
  LocationLevel.commune: 'commune',
  LocationLevel.unknown: 'unknown',
};

_Commune _$CommuneFromJson(Map<String, dynamic> json) => _Commune(
  id: json['id'] as String,
  cityId: json['city_id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
  coordinates: json['coordinates'] == null
      ? null
      : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CommuneToJson(_Commune instance) => <String, dynamic>{
  'id': instance.id,
  'city_id': instance.cityId,
  'name': instance.name,
  'slug': instance.slug,
  'coordinates': instance.coordinates?.toJson(),
};

_Neighborhood _$NeighborhoodFromJson(Map<String, dynamic> json) =>
    _Neighborhood(
      id: json['id'] as String,
      communeId: json['commune_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      coordinates: json['coordinates'] == null
          ? null
          : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NeighborhoodToJson(_Neighborhood instance) =>
    <String, dynamic>{
      'id': instance.id,
      'commune_id': instance.communeId,
      'name': instance.name,
      'slug': instance.slug,
      'coordinates': instance.coordinates?.toJson(),
    };
