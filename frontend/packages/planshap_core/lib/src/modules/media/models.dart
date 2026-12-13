import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// media/schemas.MediaPurpose : usage du fichier (dossier, format et taille maximale côté backend).
@JsonEnum(valueField: 'wire')
enum MediaPurpose {
  avatar('avatar'),
  spaceLogo('space_logo'),
  spaceCover('space_cover'),
  spaceGallery('space_gallery'),
  eventCover('event_cover'),
  announcementImage('announcement_image'),
  organizerLogo('organizer_logo'),
  destinationCover('destination_cover'),

  // Vidéos de présentation (MP4, 1 min 30, 60 Mo)
  spaceVideo('space_video'),
  eventVideo('event_video'),
  announcementVideo('announcement_video');

  const MediaPurpose(this.wire);
  final String wire;
}

/// media/schemas.ImageType : formats acceptés.
@JsonEnum(valueField: 'wire')
enum ImageType {
  jpeg('image/jpeg', ['jpg', 'jpeg']),
  png('image/png', ['png']),
  webp('image/webp', ['webp']);

  const ImageType(this.wire, this.extensions);

  /// Content-Type exact (signé dans l'URL d'envoi : doit être identique au PUT).
  final String wire;
  final List<String> extensions;

  /// Extensions proposées par le sélecteur de fichiers.
  static List<String> get allExtensions => [for (final type in values) ...type.extensions];

  /// Format d'après le nom de fichier ; null si non pris en charge (gif, heic…).
  static ImageType? fromFileName(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return null;
    final extension = name.substring(dot + 1).toLowerCase();
    for (final type in values) {
      if (type.extensions.contains(extension)) return type;
    }
    return null;
  }
}

/// UploadTicketOut : autorisation d'envoi direct vers le stockage.
@freezed
abstract class UploadTicket with _$UploadTicket {
  const factory UploadTicket({
    required String key,
    required String uploadUrl,
    @Default('PUT') String method,
    @Default(<String, String>{}) Map<String, String> headers,
    required String publicUrl,
    required int expiresIn,
    required int maxSizeBytes,
  }) = _UploadTicket;

  factory UploadTicket.fromJson(Map<String, dynamic> json) => _$UploadTicketFromJson(json);
}

/// UploadConfirmedOut : image vérifiée par le backend, URL à enregistrer dans la fiche.
@freezed
abstract class UploadedMedia with _$UploadedMedia {
  const factory UploadedMedia({
    required String key,
    required String publicUrl,
    required int sizeBytes,
    required String contentType,
  }) = _UploadedMedia;

  factory UploadedMedia.fromJson(Map<String, dynamic> json) => _$UploadedMediaFromJson(json);
}

/// Taille lisible : 1 572 864 → « 1,5 Mo ».
String formatFileSize(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} Ko';
  final mo = bytes / (1024 * 1024);
  final text = mo >= 10 ? mo.round().toString() : mo.toStringAsFixed(1).replaceAll('.', ',');
  return '$text Mo';
}