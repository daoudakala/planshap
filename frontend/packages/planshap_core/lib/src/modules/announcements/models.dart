import 'package:freezed_annotation/freezed_annotation.dart';

import '../../filters/search_filters.dart';
import '../catalog/models.dart';
import '../../json_helpers.dart';
import '../geo/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// AnnouncementSpaceOut : « Espace Ficgayo · Yopougon ».
@freezed
abstract class AnnouncementSpace with _$AnnouncementSpace {
  const factory AnnouncementSpace({
    required String id,
    required String slug,
    required String name,
    required String cityName,
    String? communeName,
  }) = _AnnouncementSpace;

  factory AnnouncementSpace.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementSpaceFromJson(json);
}

/// AnnouncementCardOut : résumé d'une annonce pour les listes (Explorer › Annonces).
/// Les catégories ont la forme d'EventCategoryOut : même modèle Dart (EventCategory).
@freezed
abstract class AnnouncementSummary with _$AnnouncementSummary {
  const AnnouncementSummary._();

  const factory AnnouncementSummary({
    required String id,
    required String slug,
    required String title,
    @JsonKey(unknownEnumValue: AnnouncementType.unknown)
    required AnnouncementType type,
    String? imageUrl,
    required DateTime startsAt,
    DateTime? endsAt,
    @Default(false) bool isFree,
    int? priceFrom,
    @Default(<EventCategory>[]) List<EventCategory> categories,
    required AnnouncementSpace space,
    int? distanceM,
    @Default(false) bool isFeatured,

    /// Terminée (consultable via un lien partagé).
    @Default(false) bool isPast,
    @Default(false) bool isFavorite,
  }) = _AnnouncementSummary;

  factory AnnouncementSummary.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementSummaryFromJson(json);

  int? get displayPrice => isFree ? 0 : priceFrom;

  String get locationLabel => space.communeName == null
      ? space.cityName
      : '${space.communeName}, ${space.cityName}';
}

// AnnouncementDetailOut (hérite de AnnouncementCardOut → summary)
@freezed
abstract class AnnouncementDetail with _$AnnouncementDetail {
  const AnnouncementDetail._();

  const factory AnnouncementDetail({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required AnnouncementSummary summary,
    String? description,
    String? address,
    Coordinates? coordinates,
    String? phone,
    String? whatsapp,
    required String shareUrl,
  }) = _AnnouncementDetail;

  factory AnnouncementDetail.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementDetailFromJson(json);

  bool get hasContact => phone != null || whatsapp != null;
}
