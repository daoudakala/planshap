import 'package:freezed_annotation/freezed_annotation.dart';

import '../catalog/models.dart';
import '../../json_helpers.dart';
import '../geo/models.dart';
import '../media/video.dart';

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
    String? videoUrl,
    int? videoDurationSeconds,
  }) = _EventDetail;

  factory EventDetail.fromJson(Map<String, dynamic> json) =>
      _$EventDetailFromJson(json);

  /// Vidéo de présentation (null si absente).
  PresentationVideo? get video => PresentationVideo.fromFields(videoUrl, videoDurationSeconds);

  bool get hasContact => contactPhone != null || contactWhatsapp != null;
}

// ----------------------------------------------------------------------
// Espace organisateur (/business/events)
// ----------------------------------------------------------------------

/// core/enums.EventStatus.
@JsonEnum(valueField: 'wire')
enum EventStatus {
  draft('draft', 'Brouillon', 'Visible seulement par votre équipe. Soumettez-le quand il est prêt.'),
  pendingReview(
    'pending_review',
    'En attente de validation',
    'L’équipe PLAN SHAP vérifie l’événement avant de le publier.',
  ),
  published('published', 'Publié', 'Visible dans l’application ; billets en vente s’ils sont configurés.'),
  rejected('rejected', 'Refusé', 'Corrigez selon le motif indiqué, puis soumettez-le de nouveau.'),
  suspended('suspended', 'Suspendu', 'Retiré des listes par l’équipe PLAN SHAP ; ventes arrêtées.'),
  closed('closed', 'Clôturé', 'Événement terminé et clôturé. Il n’est plus modifiable.'),
  cancelled('cancelled', 'Annulé', 'Événement annulé. Il n’est plus modifiable.'),
  unknown('unknown', 'Inconnu', '');

  const EventStatus(this.wire, this.label, this.description);
  final String wire;
  final String label;
  final String description;

  /// Indices d'affichage des boutons (le backend reste juge : invalid_status).
  bool get canSubmit => this == draft || this == rejected;
  bool get isEditable => this != cancelled && this != closed && this != unknown;

  /// Annulation : propriétaire seulement (vérifié par le backend).
  bool get canCancel => isEditable;

  /// Publié ou en attente : doit garder affiche, description, GPS et catégories.
  bool get mustStayComplete => this == published || this == pendingReview;
}

/// EventBusinessOut (hérite d'EventDetailOut → detail) : événement vu par l'équipe organisatrice.
@freezed
abstract class EventBusiness with _$EventBusiness {
  const EventBusiness._();

  const factory EventBusiness({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required EventDetail detail,

    /// Identifiants de la localisation (formulaire du lieu libre).
    required String cityId,
    String? communeId,
    String? neighborhoodId,
    @JsonKey(unknownEnumValue: EventStatus.unknown)
    required EventStatus status,
    int? capacity,
    String? rejectionReason,
    String? cancellationReason,
    DateTime? cancelledAt,
    @Default(0) int viewCount,
    DateTime? submittedAt,
    DateTime? publishedAt,
    DateTime? featuredUntil,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _EventBusiness;

  factory EventBusiness.fromJson(Map<String, dynamic> json) => _$EventBusinessFromJson(json);

  EventSummary get summary => detail.summary;
  String get id => summary.id;
  String get title => summary.title;

  /// Clôture possible : publié et terminé (`is_past` calculé par le backend).
  bool get canClose => status == EventStatus.published && summary.isPast;
}

/// Lieu d'un événement : un lieu PLAN SHAP publié, ou un lieu libre (nom + ville au minimum).
sealed class EventVenueInput {
  const EventVenueInput();

  Map<String, Object?> toJson();
}

/// Lieu PLAN SHAP : nom, adresse, localisation et GPS recopiés par le backend.
final class SpaceVenueInput extends EventVenueInput {
  const SpaceVenueInput(this.spaceId);

  final String spaceId;

  @override
  Map<String, Object?> toJson() => {'space_id': spaceId};

  @override
  bool operator ==(Object other) => other is SpaceVenueInput && other.spaceId == spaceId;

  @override
  int get hashCode => spaceId.hashCode;
}

/// Lieu libre : tous les champs sont envoyés (un champ vide efface la valeur).
final class FreeVenueInput extends EventVenueInput {
  const FreeVenueInput({
    required this.name,
    required this.cityId,
    this.address,
    this.communeId,
    this.neighborhoodId,
    this.coordinates,
  });

  final String name;
  final String cityId;
  final String? address;
  final String? communeId;
  final String? neighborhoodId;
  final Coordinates? coordinates;

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  Map<String, Object?> toJson() => {
    'space_id': null,
    'venue_name': name.trim(),
    'address': _text(address),
    'city_id': cityId,
    'commune_id': communeId,
    'neighborhood_id': neighborhoodId,
    'coordinates': coordinates?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is FreeVenueInput &&
      other.name.trim() == name.trim() &&
      _text(other.address) == _text(address) &&
      other.cityId == cityId &&
      other.communeId == communeId &&
      other.neighborhoodId == neighborhoodId &&
      other.coordinates == coordinates;

  @override
  int get hashCode =>
      Object.hash(name.trim(), _text(address), cityId, communeId, neighborhoodId, coordinates);
}

/// Corps de POST /business/events (EventCreate) et PATCH /{id} (EventUpdate).
///
/// Le lieu n'est envoyé en modification que s'il a changé : renvoyer `space_id` relirait le lieu
/// PLAN SHAP, refusé s'il n'est plus publié. Dates envoyées en UTC (heure d'Abidjan).
class EventInput {
  const EventInput({
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.venue,
    this.description,
    this.coverUrl,
    this.video,
    this.capacity,
    this.isFree = false,
    this.minAge,
    this.eventCategoryIds = const [],
  });

  factory EventInput.fromBusiness(EventBusiness event) {
    final summary = event.summary;
    final detail = event.detail;
    final spaceId = summary.venue.spaceId;
    return EventInput(
      title: summary.title,
      startsAt: summary.startsAt,
      endsAt: summary.endsAt,
      venue: spaceId != null
          ? SpaceVenueInput(spaceId)
          : FreeVenueInput(
              name: summary.venue.name,
              cityId: event.cityId,
              address: detail.address,
              communeId: event.communeId,
              neighborhoodId: event.neighborhoodId,
              coordinates: detail.coordinates,
            ),
      description: detail.description,
      coverUrl: summary.coverUrl,
      video: detail.video,
      capacity: event.capacity,
      isFree: summary.isFree,
      minAge: detail.minAge,
      eventCategoryIds: [for (final category in summary.categories) category.id],
    );
  }

  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final EventVenueInput venue;
  final String? description;
  final String? coverUrl;

  /// Vidéo de présentation ; null = aucune (retirée si l'événement en avait une).
  final PresentationVideo? video;
  final int? capacity;
  final bool isFree;
  final int? minAge;
  final List<String> eventCategoryIds;

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Map<String, Object?> _common() => {
    'title': title.trim(),
    'description': _text(description),
    'cover_url': _text(coverUrl),
    ...PresentationVideo.toFields(video),
    'starts_at': startsAt.toUtc().toIso8601String(),
    'ends_at': endsAt.toUtc().toIso8601String(),
    'capacity': capacity,
    'is_free': isFree,
    'min_age': minAge,
    'event_category_ids': eventCategoryIds,
  };

  /// Création d'un brouillon pour un de mes organisateurs.
  Map<String, Object?> toCreateJson(String organizerId) => {
    'organizer_id': organizerId,
    ..._common(),
    ...venue.toJson(),
  };

  /// Modification ; le lieu seulement s'il diffère de `original` (fiche chargée).
  Map<String, Object?> toUpdateJson(EventInput original) => {
    ..._common(),
    if (venue != original.venue) ...venue.toJson(),
  };
}