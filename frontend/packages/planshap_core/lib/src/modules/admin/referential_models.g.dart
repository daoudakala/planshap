// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referential_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegionAdmin _$RegionAdminFromJson(Map<String, dynamic> json) => _RegionAdmin(
  id: json['id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$RegionAdminToJson(_RegionAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_CityAdmin _$CityAdminFromJson(Map<String, dynamic> json) => _CityAdmin(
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
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$CityAdminToJson(_CityAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'region_id': instance.regionId,
      'name': instance.name,
      'slug': instance.slug,
      'coordinates': instance.coordinates?.toJson(),
      'description': instance.description,
      'cover_image_url': instance.coverImageUrl,
      'is_featured': instance.isFeatured,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_CommuneAdmin _$CommuneAdminFromJson(Map<String, dynamic> json) =>
    _CommuneAdmin(
      id: json['id'] as String,
      cityId: json['city_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      coordinates: json['coordinates'] == null
          ? null
          : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$CommuneAdminToJson(_CommuneAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city_id': instance.cityId,
      'name': instance.name,
      'slug': instance.slug,
      'coordinates': instance.coordinates?.toJson(),
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_NeighborhoodAdmin _$NeighborhoodAdminFromJson(Map<String, dynamic> json) =>
    _NeighborhoodAdmin(
      id: json['id'] as String,
      communeId: json['commune_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      coordinates: json['coordinates'] == null
          ? null
          : Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$NeighborhoodAdminToJson(_NeighborhoodAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'commune_id': instance.communeId,
      'name': instance.name,
      'slug': instance.slug,
      'coordinates': instance.coordinates?.toJson(),
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_CategoryAdmin _$CategoryAdminFromJson(Map<String, dynamic> json) =>
    _CategoryAdmin(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String,
      color: json['color'] as String,
      showOnHome: json['show_on_home'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$CategoryAdminToJson(_CategoryAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'description': instance.description,
      'icon': instance.icon,
      'color': instance.color,
      'show_on_home': instance.showOnHome,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_SpaceTypeAdmin _$SpaceTypeAdminFromJson(Map<String, dynamic> json) =>
    _SpaceTypeAdmin(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$SpaceTypeAdminToJson(_SpaceTypeAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category_id': instance.categoryId,
      'name': instance.name,
      'slug': instance.slug,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_ServiceAdmin _$ServiceAdminFromJson(Map<String, dynamic> json) =>
    _ServiceAdmin(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$ServiceAdminToJson(_ServiceAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'icon': instance.icon,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_EventCategoryAdmin _$EventCategoryAdminFromJson(Map<String, dynamic> json) =>
    _EventCategoryAdmin(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$EventCategoryAdminToJson(_EventCategoryAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'icon': instance.icon,
      'color': instance.color,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };

_InterestAdmin _$InterestAdminFromJson(Map<String, dynamic> json) =>
    _InterestAdmin(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String?,
      categoryId: json['category_id'] as String?,
      eventCategoryId: json['event_category_id'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$InterestAdminToJson(_InterestAdmin instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'icon': instance.icon,
      'category_id': instance.categoryId,
      'event_category_id': instance.eventCategoryId,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };
