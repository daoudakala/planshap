// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UploadTicket _$UploadTicketFromJson(Map<String, dynamic> json) =>
    _UploadTicket(
      key: json['key'] as String,
      uploadUrl: json['upload_url'] as String,
      method: json['method'] as String? ?? 'PUT',
      headers:
          (json['headers'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const <String, String>{},
      publicUrl: json['public_url'] as String,
      expiresIn: (json['expires_in'] as num).toInt(),
      maxSizeBytes: (json['max_size_bytes'] as num).toInt(),
    );

Map<String, dynamic> _$UploadTicketToJson(_UploadTicket instance) =>
    <String, dynamic>{
      'key': instance.key,
      'upload_url': instance.uploadUrl,
      'method': instance.method,
      'headers': instance.headers,
      'public_url': instance.publicUrl,
      'expires_in': instance.expiresIn,
      'max_size_bytes': instance.maxSizeBytes,
    };

_UploadedMedia _$UploadedMediaFromJson(Map<String, dynamic> json) =>
    _UploadedMedia(
      key: json['key'] as String,
      publicUrl: json['public_url'] as String,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      contentType: json['content_type'] as String,
    );

Map<String, dynamic> _$UploadedMediaToJson(_UploadedMedia instance) =>
    <String, dynamic>{
      'key': instance.key,
      'public_url': instance.publicUrl,
      'size_bytes': instance.sizeBytes,
      'content_type': instance.contentType,
    };
