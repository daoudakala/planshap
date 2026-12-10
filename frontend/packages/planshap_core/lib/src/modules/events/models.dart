import 'package:freezed_annotation/freezed_annotation.dart';

import '../catalog/models.dart';
import '../../json_helpers.dart';
import '../geo/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// EventVenueOut : « Palais de la Culture · Plateau ».
@freezed
abstract class EventVenue with _$EventVenue {
  const factory EventVenue({
    required String name,
    String? spaceId,

    /// Lien vers la fiche du lieu PLAN SHAP (null pour un lieu libre).
    String? spaceSlug,
    required String cityName,
    String? communeName,
  }) = _EventVenue;

  factory EventVenue.fromJson(Map<String, dynamic> json) =>
      _$EventVenueFromJson(json);
}

/// EventOrganizerOut : « Organisé par … ».
@freezed
abstract class EventOrganizer with _$EventOrganizer {
  const factory EventOrganizer({
    required String id,
    required String slug,
    required String name,
    String? logoUrl,
    @Default(false) bool isVerified,
  }) = _EventOrganizer;

  factory EventOrganizer.fromJson(Map<String, dynamic> json) =>
      _$EventOrganizerFromJson(json);
}

/// EventCardOut : résumé d'un événement pour les listes (Explorer › Événements).
@freezed
abstract class EventSummary with _$EventSummary {
  const EventSummary._();

  const factory EventSummary({
    required String id,
    required String slug,
    required String title,
    String? coverUrl,
    required DateTime startsAt,
    required DateTime endsAt,
    @Default(false) bool isFree,

    /// « À partir de X FCFA ».
    int? priceFrom,
    @Default(<EventCategory>[]) List<EventCategory> categories,
    required EventVenue venue,
    required EventOrganizer organizer,
    int? distanceM,
    @Default(false) bool isFeatured,
    @Default(false) bool isPast,
    @Default(false) bool isFavorite,
  }) = _EventSummary;

  factory EventSummary.fromJson(Map<String, dynamic> json) =>
      _$EventSummaryFromJson(json);

  /// Montant pour PriceText : 0 = gratuit, null = pas de prix connu.
  int? get displayPrice => isFree ? 0 : priceFrom;

  /// « Marcory, Abidjan » (ou la ville seule).
  String get locationLabel => venue.communeName == null
      ? venue.cityName
      : '${venue.communeName}, ${venue.cityName}';
}

// EventDetailOut (hérite de EventCardOut → summary)
@freezed
abstract class EventDetail with _$EventDetail {
  const EventDetail._();

  const factory EventDetail({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required EventSummary summary,
    String? description,
    String? address,
    String? neighborhoodName,
    Coordinates? coordinates,
    int? minAge,
    String? contactPhone,
    String? contactWhatsapp,
    required String shareUrl,
  }) = _EventDetail;

  factory EventDetail.fromJson(Map<String, dynamic> json) =>
      _$EventDetailFromJson(json);

  bool get hasContact => contactPhone != null || contactWhatsapp != null;
}
