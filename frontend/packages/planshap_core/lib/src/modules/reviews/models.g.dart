// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReviewAuthor _$ReviewAuthorFromJson(Map<String, dynamic> json) =>
    _ReviewAuthor(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      initials: json['initials'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$ReviewAuthorToJson(_ReviewAuthor instance) =>
    <String, dynamic>{
      'id': instance.id,
      'display_name': instance.displayName,
      'initials': instance.initials,
      'avatar_url': instance.avatarUrl,
    };

_Review _$ReviewFromJson(Map<String, dynamic> json) => _Review(
  id: json['id'] as String,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String?,
  author: ReviewAuthor.fromJson(json['author'] as Map<String, dynamic>),
  isMine: json['is_mine'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ReviewToJson(_Review instance) => <String, dynamic>{
  'id': instance.id,
  'rating': instance.rating,
  'comment': instance.comment,
  'author': instance.author.toJson(),
  'is_mine': instance.isMine,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

_RatingBucket _$RatingBucketFromJson(Map<String, dynamic> json) =>
    _RatingBucket(
      stars: (json['stars'] as num).toInt(),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$RatingBucketToJson(_RatingBucket instance) =>
    <String, dynamic>{'stars': instance.stars, 'count': instance.count};

_RatingSummary _$RatingSummaryFromJson(Map<String, dynamic> json) =>
    _RatingSummary(
      average: (json['average'] as num?)?.toDouble() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      distribution:
          (json['distribution'] as List<dynamic>?)
              ?.map((e) => RatingBucket.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RatingBucket>[],
    );

Map<String, dynamic> _$RatingSummaryToJson(_RatingSummary instance) =>
    <String, dynamic>{
      'average': instance.average,
      'count': instance.count,
      'distribution': instance.distribution.map((e) => e.toJson()).toList(),
    };
