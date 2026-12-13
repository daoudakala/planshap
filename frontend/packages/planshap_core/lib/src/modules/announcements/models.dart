import 'package:freezed_annotation/freezed_annotation.dart';

import '../../filters/search_filters.dart';
import '../catalog/models.dart';
import '../../json_helpers.dart';
import '../geo/models.dart';
import '../media/video.dart';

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
    String? videoUrl,
    int? videoDurationSeconds,
  }) = _AnnouncementDetail;

  factory AnnouncementDetail.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementDetailFromJson(json);

  /// Vidéo de présentation (null si absente).
  PresentationVideo? get video => PresentationVideo.fromFields(videoUrl, videoDurationSeconds);

  bool get hasContact => phone != null || whatsapp != null;
}

// ---------------------------------------------------------------------------
// Espace Business (gestionnaire du lieu) — /business/announcements
// ---------------------------------------------------------------------------

/// core/enums.AnnouncementStatus.
@JsonEnum(valueField: 'wire')
enum AnnouncementStatus {
  draft('draft', 'Brouillon', 'Visible seulement par vous. Publiez-la quand elle est prête.'),
  published('published', 'Publiée', 'Visible dans l’application jusqu’à sa date de fin.'),
  withdrawn('withdrawn', 'Retirée', 'Retirée des listes par vous. Vous pouvez la republier.'),
  removed(
    'removed',
    'Retirée par la modération',
    'L’équipe PLAN SHAP a retiré cette annonce. Elle ne peut plus être modifiée.',
  ),
  unknown('unknown', 'Inconnu', '');

  const AnnouncementStatus(this.wire, this.label, this.description);
  final String wire;
  final String label;
  final String description;

  /// Indices d'affichage des boutons (le backend reste juge : invalid_status).
  bool get canPublish => this == draft || this == withdrawn;
  bool get canWithdraw => this == published;
  bool get isEditable => this != removed && this != unknown;
}

/// AnnouncementBusinessOut (hérite d'AnnouncementDetailOut → detail) : annonce vue par le gestionnaire.
@freezed
abstract class AnnouncementBusiness with _$AnnouncementBusiness {
  const AnnouncementBusiness._();

  const factory AnnouncementBusiness({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required AnnouncementDetail detail,
    @JsonKey(unknownEnumValue: AnnouncementStatus.unknown)
    required AnnouncementStatus status,

    /// Motif d'un retrait par la modération.
    String? removedReason,
    @Default(0) int viewCount,
    DateTime? publishedAt,
    DateTime? featuredUntil,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AnnouncementBusiness;

  factory AnnouncementBusiness.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementBusinessFromJson(json);

  AnnouncementSummary get summary => detail.summary;
  String get id => summary.id;
  String get title => summary.title;
}

/// Corps de POST /business/announcements (AnnouncementCreate) et PATCH /{id} (AnnouncementUpdate).
///
/// Le lieu ne change pas après création (absent du PATCH). Une annonce gratuite part sans prix.
/// Dates envoyées en UTC (heure d'Abidjan).
class AnnouncementInput {
  const AnnouncementInput({
    required this.spaceId,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.endsAt,
    this.description,
    this.imageUrl,
    this.video,
    this.isFree = false,
    this.priceFrom,
    this.eventCategoryIds = const [],
  });

  factory AnnouncementInput.fromBusiness(AnnouncementBusiness announcement) {
    final summary = announcement.summary;
    return AnnouncementInput(
      spaceId: summary.space.id,
      title: summary.title,
      type: summary.type,
      startsAt: summary.startsAt,
      // Toujours renseignée pour une annonce (date de fin obligatoire)
      endsAt: summary.endsAt ?? summary.startsAt,
      description: announcement.detail.description,
      imageUrl: summary.imageUrl,
      video: announcement.detail.video,
      isFree: summary.isFree,
      priceFrom: summary.priceFrom,
      eventCategoryIds: [for (final category in summary.categories) category.id],
    );
  }

  final String spaceId;
  final String title;
  final AnnouncementType type;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? description;
  final String? imageUrl;

  /// Vidéo de présentation ; null = aucune (retirée si l'annonce en avait une).
  final PresentationVideo? video;
  final bool isFree;
  final int? priceFrom;
  final List<String> eventCategoryIds;

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Map<String, Object?> _common() => {
    'title': title.trim(),
    'type': type.wire,
    'description': _text(description),
    'image_url': _text(imageUrl),
    ...PresentationVideo.toFields(video),
    'starts_at': startsAt.toUtc().toIso8601String(),
    'ends_at': endsAt.toUtc().toIso8601String(),
    'is_free': isFree,
    'price_from': isFree ? null : priceFrom,
    'event_category_ids': eventCategoryIds,
  };

  /// Création ; `publish: true` publie immédiatement (refus possible : announcement_incomplete).
  Map<String, Object?> toCreateJson({bool publish = false}) => {'space_id': spaceId, ..._common(), 'publish': publish};

  /// Modification (sans le lieu).
  Map<String, Object?> toUpdateJson() => _common();
}