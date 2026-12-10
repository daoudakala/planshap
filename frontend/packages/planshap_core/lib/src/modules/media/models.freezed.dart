// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadTicket {

 String get key; String get uploadUrl; String get method; Map<String, String> get headers; String get publicUrl; int get expiresIn; int get maxSizeBytes;
/// Create a copy of UploadTicket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadTicketCopyWith<UploadTicket> get copyWith => _$UploadTicketCopyWithImpl<UploadTicket>(this as UploadTicket, _$identity);

  /// Serializes this UploadTicket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadTicket&&(identical(other.key, key) || other.key == key)&&(identical(other.uploadUrl, uploadUrl) || other.uploadUrl == uploadUrl)&&(identical(other.method, method) || other.method == method)&&const DeepCollectionEquality().equals(other.headers, headers)&&(identical(other.publicUrl, publicUrl) || other.publicUrl == publicUrl)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn)&&(identical(other.maxSizeBytes, maxSizeBytes) || other.maxSizeBytes == maxSizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,uploadUrl,method,const DeepCollectionEquality().hash(headers),publicUrl,expiresIn,maxSizeBytes);

@override
String toString() {
  return 'UploadTicket(key: $key, uploadUrl: $uploadUrl, method: $method, headers: $headers, publicUrl: $publicUrl, expiresIn: $expiresIn, maxSizeBytes: $maxSizeBytes)';
}


}

/// @nodoc
abstract mixin class $UploadTicketCopyWith<$Res>  {
  factory $UploadTicketCopyWith(UploadTicket value, $Res Function(UploadTicket) _then) = _$UploadTicketCopyWithImpl;
@useResult
$Res call({
 String key, String uploadUrl, String method, Map<String, String> headers, String publicUrl, int expiresIn, int maxSizeBytes
});




}
/// @nodoc
class _$UploadTicketCopyWithImpl<$Res>
    implements $UploadTicketCopyWith<$Res> {
  _$UploadTicketCopyWithImpl(this._self, this._then);

  final UploadTicket _self;
  final $Res Function(UploadTicket) _then;

/// Create a copy of UploadTicket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? uploadUrl = null,Object? method = null,Object? headers = null,Object? publicUrl = null,Object? expiresIn = null,Object? maxSizeBytes = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,uploadUrl: null == uploadUrl ? _self.uploadUrl : uploadUrl // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,publicUrl: null == publicUrl ? _self.publicUrl : publicUrl // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,maxSizeBytes: null == maxSizeBytes ? _self.maxSizeBytes : maxSizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadTicket].
extension UploadTicketPatterns on UploadTicket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadTicket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadTicket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadTicket value)  $default,){
final _that = this;
switch (_that) {
case _UploadTicket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadTicket value)?  $default,){
final _that = this;
switch (_that) {
case _UploadTicket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String uploadUrl,  String method,  Map<String, String> headers,  String publicUrl,  int expiresIn,  int maxSizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadTicket() when $default != null:
return $default(_that.key,_that.uploadUrl,_that.method,_that.headers,_that.publicUrl,_that.expiresIn,_that.maxSizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String uploadUrl,  String method,  Map<String, String> headers,  String publicUrl,  int expiresIn,  int maxSizeBytes)  $default,) {final _that = this;
switch (_that) {
case _UploadTicket():
return $default(_that.key,_that.uploadUrl,_that.method,_that.headers,_that.publicUrl,_that.expiresIn,_that.maxSizeBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String uploadUrl,  String method,  Map<String, String> headers,  String publicUrl,  int expiresIn,  int maxSizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _UploadTicket() when $default != null:
return $default(_that.key,_that.uploadUrl,_that.method,_that.headers,_that.publicUrl,_that.expiresIn,_that.maxSizeBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadTicket implements UploadTicket {
  const _UploadTicket({required this.key, required this.uploadUrl, this.method = 'PUT', final  Map<String, String> headers = const <String, String>{}, required this.publicUrl, required this.expiresIn, required this.maxSizeBytes}): _headers = headers;
  factory _UploadTicket.fromJson(Map<String, dynamic> json) => _$UploadTicketFromJson(json);

@override final  String key;
@override final  String uploadUrl;
@override@JsonKey() final  String method;
 final  Map<String, String> _headers;
@override@JsonKey() Map<String, String> get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}

@override final  String publicUrl;
@override final  int expiresIn;
@override final  int maxSizeBytes;

/// Create a copy of UploadTicket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadTicketCopyWith<_UploadTicket> get copyWith => __$UploadTicketCopyWithImpl<_UploadTicket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadTicketToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadTicket&&(identical(other.key, key) || other.key == key)&&(identical(other.uploadUrl, uploadUrl) || other.uploadUrl == uploadUrl)&&(identical(other.method, method) || other.method == method)&&const DeepCollectionEquality().equals(other._headers, _headers)&&(identical(other.publicUrl, publicUrl) || other.publicUrl == publicUrl)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn)&&(identical(other.maxSizeBytes, maxSizeBytes) || other.maxSizeBytes == maxSizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,uploadUrl,method,const DeepCollectionEquality().hash(_headers),publicUrl,expiresIn,maxSizeBytes);

@override
String toString() {
  return 'UploadTicket(key: $key, uploadUrl: $uploadUrl, method: $method, headers: $headers, publicUrl: $publicUrl, expiresIn: $expiresIn, maxSizeBytes: $maxSizeBytes)';
}


}

/// @nodoc
abstract mixin class _$UploadTicketCopyWith<$Res> implements $UploadTicketCopyWith<$Res> {
  factory _$UploadTicketCopyWith(_UploadTicket value, $Res Function(_UploadTicket) _then) = __$UploadTicketCopyWithImpl;
@override @useResult
$Res call({
 String key, String uploadUrl, String method, Map<String, String> headers, String publicUrl, int expiresIn, int maxSizeBytes
});




}
/// @nodoc
class __$UploadTicketCopyWithImpl<$Res>
    implements _$UploadTicketCopyWith<$Res> {
  __$UploadTicketCopyWithImpl(this._self, this._then);

  final _UploadTicket _self;
  final $Res Function(_UploadTicket) _then;

/// Create a copy of UploadTicket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? uploadUrl = null,Object? method = null,Object? headers = null,Object? publicUrl = null,Object? expiresIn = null,Object? maxSizeBytes = null,}) {
  return _then(_UploadTicket(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,uploadUrl: null == uploadUrl ? _self.uploadUrl : uploadUrl // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,publicUrl: null == publicUrl ? _self.publicUrl : publicUrl // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,maxSizeBytes: null == maxSizeBytes ? _self.maxSizeBytes : maxSizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$UploadedMedia {

 String get key; String get publicUrl; int get sizeBytes; String get contentType;
/// Create a copy of UploadedMedia
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadedMediaCopyWith<UploadedMedia> get copyWith => _$UploadedMediaCopyWithImpl<UploadedMedia>(this as UploadedMedia, _$identity);

  /// Serializes this UploadedMedia to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadedMedia&&(identical(other.key, key) || other.key == key)&&(identical(other.publicUrl, publicUrl) || other.publicUrl == publicUrl)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.contentType, contentType) || other.contentType == contentType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,publicUrl,sizeBytes,contentType);

@override
String toString() {
  return 'UploadedMedia(key: $key, publicUrl: $publicUrl, sizeBytes: $sizeBytes, contentType: $contentType)';
}


}

/// @nodoc
abstract mixin class $UploadedMediaCopyWith<$Res>  {
  factory $UploadedMediaCopyWith(UploadedMedia value, $Res Function(UploadedMedia) _then) = _$UploadedMediaCopyWithImpl;
@useResult
$Res call({
 String key, String publicUrl, int sizeBytes, String contentType
});




}
/// @nodoc
class _$UploadedMediaCopyWithImpl<$Res>
    implements $UploadedMediaCopyWith<$Res> {
  _$UploadedMediaCopyWithImpl(this._self, this._then);

  final UploadedMedia _self;
  final $Res Function(UploadedMedia) _then;

/// Create a copy of UploadedMedia
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? publicUrl = null,Object? sizeBytes = null,Object? contentType = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,publicUrl: null == publicUrl ? _self.publicUrl : publicUrl // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadedMedia].
extension UploadedMediaPatterns on UploadedMedia {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadedMedia value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadedMedia() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadedMedia value)  $default,){
final _that = this;
switch (_that) {
case _UploadedMedia():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadedMedia value)?  $default,){
final _that = this;
switch (_that) {
case _UploadedMedia() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String publicUrl,  int sizeBytes,  String contentType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadedMedia() when $default != null:
return $default(_that.key,_that.publicUrl,_that.sizeBytes,_that.contentType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String publicUrl,  int sizeBytes,  String contentType)  $default,) {final _that = this;
switch (_that) {
case _UploadedMedia():
return $default(_that.key,_that.publicUrl,_that.sizeBytes,_that.contentType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String publicUrl,  int sizeBytes,  String contentType)?  $default,) {final _that = this;
switch (_that) {
case _UploadedMedia() when $default != null:
return $default(_that.key,_that.publicUrl,_that.sizeBytes,_that.contentType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadedMedia implements UploadedMedia {
  const _UploadedMedia({required this.key, required this.publicUrl, required this.sizeBytes, required this.contentType});
  factory _UploadedMedia.fromJson(Map<String, dynamic> json) => _$UploadedMediaFromJson(json);

@override final  String key;
@override final  String publicUrl;
@override final  int sizeBytes;
@override final  String contentType;

/// Create a copy of UploadedMedia
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadedMediaCopyWith<_UploadedMedia> get copyWith => __$UploadedMediaCopyWithImpl<_UploadedMedia>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadedMediaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadedMedia&&(identical(other.key, key) || other.key == key)&&(identical(other.publicUrl, publicUrl) || other.publicUrl == publicUrl)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.contentType, contentType) || other.contentType == contentType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,publicUrl,sizeBytes,contentType);

@override
String toString() {
  return 'UploadedMedia(key: $key, publicUrl: $publicUrl, sizeBytes: $sizeBytes, contentType: $contentType)';
}


}

/// @nodoc
abstract mixin class _$UploadedMediaCopyWith<$Res> implements $UploadedMediaCopyWith<$Res> {
  factory _$UploadedMediaCopyWith(_UploadedMedia value, $Res Function(_UploadedMedia) _then) = __$UploadedMediaCopyWithImpl;
@override @useResult
$Res call({
 String key, String publicUrl, int sizeBytes, String contentType
});




}
/// @nodoc
class __$UploadedMediaCopyWithImpl<$Res>
    implements _$UploadedMediaCopyWith<$Res> {
  __$UploadedMediaCopyWithImpl(this._self, this._then);

  final _UploadedMedia _self;
  final $Res Function(_UploadedMedia) _then;

/// Create a copy of UploadedMedia
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? publicUrl = null,Object? sizeBytes = null,Object? contentType = null,}) {
  return _then(_UploadedMedia(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,publicUrl: null == publicUrl ? _self.publicUrl : publicUrl // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
