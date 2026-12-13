// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SpaceCategory _$SpaceCategoryFromJson(Map<String, dynamic> json) =>
    _SpaceCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String? ?? '',
      color: json['color'] as String? ?? '',
    );

Map<String, dynamic> _$SpaceCategoryToJson(_SpaceCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'icon': instance.icon,
      'color': instance.color,
    };

_SpaceSummary _$SpaceSummaryFromJson(Map<String, dynamic> json) =>
    _SpaceSummary(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      category: SpaceCategory.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      typeName: json['type_name'] as String?,
      coverUrl: json['cover_url'] as String?,
      cityName: json['city_name'] as String,
      communeName: json['commune_name'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0,
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      priceLevel: $enumDecodeNullable(
        _$PriceLevelEnumMap,
        json['price_level'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      priceIndicative: (json['price_indicative'] as num?)?.toInt(),
      isOpenNow: json['is_open_now'] as bool?,
      distanceM: (json['distance_m'] as num?)?.toInt(),
      isFeatured: json['is_featured'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );

Map<String, dynamic> _$SpaceSummaryToJson(_SpaceSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'category': instance.category.toJson(),
      'type_name': instance.typeName,
      'cover_url': instance.coverUrl,
      'city_name': instance.cityName,
      'commune_name': instance.communeName,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'price_level': _$PriceLevelEnumMap[instance.priceLevel],
      'price_indicative': instance.priceIndicative,
      'is_open_now': instance.isOpenNow,
      'distance_m': instance.distanceM,
      'is_featured': instance.isFeatured,
      'is_favorite': instance.isFavorite,
    };

const _$PriceLevelEnumMap = {
  PriceLevel.free: 'free',
  PriceLevel.budget: 'budget',
  PriceLevel.moderate: 'moderate',
  PriceLevel.premium: 'premium',
};

_SpaceMedia _$SpaceMediaFromJson(Map<String, dynamic> json) => _SpaceMedia(
  id: json['id'] as String,
  url: json['url'] as String,
  caption: json['caption'] as String?,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SpaceMediaToJson(_SpaceMedia instance) =>
    <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'caption': instance.caption,
      'sort_order': instance.sortOrder,
    };

_OpeningSlot _$OpeningSlotFromJson(Map<String, dynamic> json) => _OpeningSlot(
  dayOfWeek: (json['day_of_week'] as num).toInt(),
  opensAt: json['opens_at'] as String,
  closesAt: json['closes_at'] as String,
);

Map<String, dynamic> _$OpeningSlotToJson(_OpeningSlot instance) =>
    <String, dynamic>{
      'day_of_week': instance.dayOfWeek,
      'opens_at': instance.opensAt,
      'closes_at': instance.closesAt,
    };

_SpaceDetail _$SpaceDetailFromJson(Map<String, dynamic> json) => _SpaceDetail(
  summary: SpaceSummary.fromJson(
    readSelf(json, 'summary') as Map<String, dynamic>,
  ),
  description: json['description'] as String?,
  logoUrl: json['logo_url'] as String?,
  gallery:
      (json['gallery'] as List<dynamic>?)
          ?.map((e) => SpaceMedia.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SpaceMedia>[],
  address: json['address'] as String?,
  neighborhoodName: json['neighborhood_name'] as String?,
  coordinates: json['coordinates'] == null
      ? null
      : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
  phone: json['phone'] as String?,
  whatsapp: json['whatsapp'] as String?,
  website: json['website'] as String?,
  openingHours:
      (json['opening_hours'] as List<dynamic>?)
          ?.map((e) => OpeningSlot.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OpeningSlot>[],
  openingSummary: json['opening_summary'] as String?,
  services:
      (json['services'] as List<dynamic>?)
          ?.map((e) => CatalogService.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CatalogService>[],
  shareUrl: json['share_url'] as String,
  videoUrl: json['video_url'] as String?,
  videoDurationSeconds: (json['video_duration_seconds'] as num?)?.toInt(),
);

Map<String, dynamic> _$SpaceDetailToJson(_SpaceDetail instance) =>
    <String, dynamic>{
      'description': instance.description,
      'logo_url': instance.logoUrl,
      'gallery': instance.gallery.map((e) => e.toJson()).toList(),
      'address': instance.address,
      'neighborhood_name': instance.neighborhoodName,
      'coordinates': instance.coordinates?.toJson(),
      'phone': instance.phone,
      'whatsapp': instance.whatsapp,
      'website': instance.website,
      'opening_hours': instance.openingHours.map((e) => e.toJson()).toList(),
      'opening_summary': instance.openingSummary,
      'services': instance.services.map((e) => e.toJson()).toList(),
      'share_url': instance.shareUrl,
      'video_url': instance.videoUrl,
      'video_duration_seconds': instance.videoDurationSeconds,
    };

_SpaceBusiness _$SpaceBusinessFromJson(Map<String, dynamic> json) =>
    _SpaceBusiness(
      detail: SpaceDetail.fromJson(
        readSelf(json, 'detail') as Map<String, dynamic>,
      ),
      spaceTypeId: json['space_type_id'] as String?,
      cityId: json['city_id'] as String,
      communeId: json['commune_id'] as String?,
      neighborhoodId: json['neighborhood_id'] as String?,
      status: $enumDecode(
        _$SpaceStatusEnumMap,
        json['status'],
        unknownValue: SpaceStatus.unknown,
      ),
      rejectionReason: json['rejection_reason'] as String?,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      myRole: $enumDecodeNullable(
        _$SpaceManagerRoleEnumMap,
        json['my_role'],
        unknownValue: SpaceManagerRole.unknown,
      ),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      featuredUntil: json['featured_until'] == null
          ? null
          : DateTime.parse(json['featured_until'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$SpaceBusinessToJson(_SpaceBusiness instance) =>
    <String, dynamic>{
      'space_type_id': instance.spaceTypeId,
      'city_id': instance.cityId,
      'commune_id': instance.communeId,
      'neighborhood_id': instance.neighborhoodId,
      'status': _$SpaceStatusEnumMap[instance.status]!,
      'rejection_reason': instance.rejectionReason,
      'view_count': instance.viewCount,
      'my_role': _$SpaceManagerRoleEnumMap[instance.myRole],
      'submitted_at': instance.submittedAt?.toIso8601String(),
      'published_at': instance.publishedAt?.toIso8601String(),
      'featured_until': instance.featuredUntil?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$SpaceStatusEnumMap = {
  SpaceStatus.draft: 'draft',
  SpaceStatus.pendingReview: 'pending_review',
  SpaceStatus.published: 'published',
  SpaceStatus.rejected: 'rejected',
  SpaceStatus.suspended: 'suspended',
  SpaceStatus.archived: 'archived',
  SpaceStatus.unknown: 'unknown',
};

const _$SpaceManagerRoleEnumMap = {
  SpaceManagerRole.owner: 'owner',
  SpaceManagerRole.editor: 'editor',
  SpaceManagerRole.unknown: 'unknown',
};
