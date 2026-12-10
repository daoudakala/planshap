// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FavoritesSummary _$FavoritesSummaryFromJson(Map<String, dynamic> json) =>
    _FavoritesSummary(
      spaces: (json['spaces'] as num?)?.toInt() ?? 0,
      cities: (json['cities'] as num?)?.toInt() ?? 0,
      events: (json['events'] as num?)?.toInt() ?? 0,
      announcements: (json['announcements'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$FavoritesSummaryToJson(_FavoritesSummary instance) =>
    <String, dynamic>{
      'spaces': instance.spaces,
      'cities': instance.cities,
      'events': instance.events,
      'announcements': instance.announcements,
      'total': instance.total,
    };
