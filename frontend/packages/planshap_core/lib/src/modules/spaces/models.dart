import 'package:freezed_annotation/freezed_annotation.dart';

import '../../filters/search_filters.dart';
import '../../json_helpers.dart';
import '../catalog/models.dart';
import '../geo/models.dart';
import '../media/video.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Catégorie résumée portée par une carte de lieu.
@freezed
abstract class SpaceCategory with _$SpaceCategory {
  const factory SpaceCategory({
    required String id,
    required String name,
    required String slug,
    @Default('') String icon,
    @Default('') String color,
  }) = _SpaceCategory;

  factory SpaceCategory.fromJson(Map<String, dynamic> json) =>
      _$SpaceCategoryFromJson(json);
}

/// SpaceCardOut : carte de liste (Explorer, Près de vous, Favoris).
@freezed
abstract class SpaceSummary with _$SpaceSummary {
  const factory SpaceSummary({
    required String id,
    required String slug,
    required String name,
    required SpaceCategory category,
    String? typeName,
    String? coverUrl,
    required String cityName,
    String? communeName,

    /// Toujours arrondi à 1 décimale par le backend.
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    PriceLevel? priceLevel,
    int? priceIndicative,

    /// null = horaires non renseignés.
    bool? isOpenNow,

    /// Renseigné si la position de l'utilisateur est fournie.
    int? distanceM,
    @Default(false) bool isFeatured,
    @Default(false) bool isFavorite,
  }) = _SpaceSummary;

  factory SpaceSummary.fromJson(Map<String, dynamic> json) =>
      _$SpaceSummaryFromJson(json);
}

// SpaceMediaOut
@freezed
abstract class SpaceMedia with _$SpaceMedia {
  const factory SpaceMedia({
    required String id,
    required String url,
    String? caption,
    @Default(0) int sortOrder,
  }) = _SpaceMedia;

  factory SpaceMedia.fromJson(Map<String, dynamic> json) =>
      _$SpaceMediaFromJson(json);
}

// OpeningSlot — heures locales d'Abidjan au format « HH:MM[:SS] ».
// closes_at <= opens_at : fermeture le lendemain ; opens_at == closes_at : 24h/24.
@freezed
abstract class OpeningSlot with _$OpeningSlot {
  const OpeningSlot._();

  const factory OpeningSlot({
    /// 0 = lundi … 6 = dimanche
    required int dayOfWeek,
    required String opensAt,
    required String closesAt,
  }) = _OpeningSlot;

  factory OpeningSlot.fromJson(Map<String, dynamic> json) =>
      _$OpeningSlotFromJson(json);

  int get opensMinutes => _minutes(opensAt);
  int get closesMinutes => _minutes(closesAt);

  bool get isAllDay => opensAt == closesAt;

  /// Ferme après minuit (le lendemain).
  bool get endsNextDay => !isAllDay && closesMinutes <= opensMinutes;

  static int _minutes(String value) {
    final parts = value.split(':');
    final hours = int.tryParse(parts.first) ?? 0;
    final minutes = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return hours * 60 + minutes;
  }
}

// SpaceDetailOut (hérite de SpaceCardOut → summary)
@freezed
abstract class SpaceDetail with _$SpaceDetail {
  const SpaceDetail._();

  const factory SpaceDetail({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required SpaceSummary summary,
    String? description,
    String? logoUrl,
    @Default(<SpaceMedia>[]) List<SpaceMedia> gallery,
    String? address,
    String? neighborhoodName,
    Coordinates? coordinates,
    String? phone,
    String? whatsapp,
    String? website,
    @Default(<OpeningSlot>[]) List<OpeningSlot> openingHours,
    String? openingSummary,
    @Default(<CatalogService>[]) List<CatalogService> services,
    required String shareUrl,
    String? videoUrl,
    int? videoDurationSeconds,
  }) = _SpaceDetail;

  factory SpaceDetail.fromJson(Map<String, dynamic> json) =>
      _$SpaceDetailFromJson(json);

  /// Vidéo de présentation (null si absente).
  PresentationVideo? get video => PresentationVideo.fromFields(videoUrl, videoDurationSeconds);

  List<SpaceMedia> get sortedGallery =>
      [...gallery]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// Créneaux d'un jour (0 = lundi), triés par ouverture.
  List<OpeningSlot> slotsFor(int dayOfWeek) =>
      openingHours.where((s) => s.dayOfWeek == dayOfWeek).toList()
        ..sort((a, b) => a.opensMinutes.compareTo(b.opensMinutes));

  bool get hasContact => phone != null || whatsapp != null || website != null;
}

// ---------------------------------------------------------------------------
// Espace Business (gestionnaire de lieu) — /business/spaces
// ---------------------------------------------------------------------------

/// core/enums.SpaceStatus.
@JsonEnum(valueField: 'wire')
enum SpaceStatus {
  draft('draft', 'Brouillon', 'Complétez la fiche, puis soumettez-la à la validation de l’équipe PLAN SHAP.'),
  pendingReview(
    'pending_review',
    'En attente de validation',
    'L’équipe PLAN SHAP vérifie votre fiche. Vous serez notifié dès sa publication.',
  ),
  published('published', 'Publié', 'Votre lieu est visible dans l’application. Vos modifications sont publiées aussitôt.'),
  rejected('rejected', 'Refusé', 'Corrigez les points signalés, puis soumettez de nouveau la fiche.'),
  suspended('suspended', 'Suspendu', 'Votre lieu est masqué par l’équipe PLAN SHAP. Contactez le support.'),
  archived('archived', 'Archivé', 'Ce lieu est archivé et ne peut plus être modifié.'),
  unknown('unknown', 'Inconnu', '');

  const SpaceStatus(this.wire, this.label, this.description);
  final String wire;
  final String label;
  final String description;

  /// Affichage du bouton « Soumettre à validation » (le backend reste juge : invalid_status).
  bool get canSubmit => this == draft || this == rejected;
}

/// core/enums.SpaceManagerRole.
@JsonEnum(valueField: 'wire')
enum SpaceManagerRole {
  owner('owner', 'Propriétaire'),
  editor('editor', 'Éditeur'),
  unknown('unknown', 'Inconnu');

  const SpaceManagerRole(this.wire, this.label);
  final String wire;
  final String label;
}

/// SpaceBusinessOut (hérite de SpaceDetailOut → detail) : fiche vue par son gestionnaire.
@freezed
abstract class SpaceBusiness with _$SpaceBusiness {
  const SpaceBusiness._();

  const factory SpaceBusiness({
    @JsonKey(readValue: readSelf, includeToJson: false)
    required SpaceDetail detail,

    /// Identifiants des listes du formulaire (les noms sont dans `detail.summary`).
    String? spaceTypeId,
    required String cityId,
    String? communeId,
    String? neighborhoodId,
    @JsonKey(unknownEnumValue: SpaceStatus.unknown)
    required SpaceStatus status,
    String? rejectionReason,
    @Default(0) int viewCount,
    @JsonKey(unknownEnumValue: SpaceManagerRole.unknown)
    SpaceManagerRole? myRole,
    DateTime? submittedAt,
    DateTime? publishedAt,
    DateTime? featuredUntil,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _SpaceBusiness;

  factory SpaceBusiness.fromJson(Map<String, dynamic> json) =>
      _$SpaceBusinessFromJson(json);

  SpaceSummary get summary => detail.summary;
  String get id => summary.id;
  String get name => summary.name;
}

/// Corps de POST /business/spaces (SpaceCreate) et PATCH /business/spaces/{id} (SpaceUpdate).
///
/// Le formulaire envoie toujours la fiche complète : une valeur vide est envoyée à null
/// (champ effacé), services et horaires remplacent l'existant.
class SpaceInput {
  const SpaceInput({
    required this.name,
    required this.categoryId,
    required this.cityId,
    this.spaceTypeId,
    this.description,
    this.logoUrl,
    this.coverUrl,
    this.video,
    this.address,
    this.communeId,
    this.neighborhoodId,
    this.coordinates,
    this.phone,
    this.whatsapp,
    this.website,
    this.priceLevel,
    this.priceIndicative,
    this.serviceIds = const [],
    this.openingHours = const [],
  });

  /// Formulaire pré-rempli depuis la fiche existante.
  factory SpaceInput.fromBusiness(SpaceBusiness space) {
    final detail = space.detail;
    return SpaceInput(
      name: space.name,
      categoryId: space.summary.category.id,
      cityId: space.cityId,
      spaceTypeId: space.spaceTypeId,
      description: detail.description,
      logoUrl: detail.logoUrl,
      coverUrl: space.summary.coverUrl,
      video: detail.video,
      address: detail.address,
      communeId: space.communeId,
      neighborhoodId: space.neighborhoodId,
      coordinates: detail.coordinates,
      phone: detail.phone,
      whatsapp: detail.whatsapp,
      website: detail.website,
      priceLevel: space.summary.priceLevel,
      priceIndicative: space.summary.priceIndicative,
      serviceIds: [for (final service in detail.services) service.id],
      openingHours: detail.openingHours,
    );
  }

  final String name;
  final String categoryId;
  final String cityId;
  final String? spaceTypeId;
  final String? description;
  final String? logoUrl;
  final String? coverUrl;

  /// Vidéo de présentation ; null = aucune (retirée si la fiche en avait une).
  final PresentationVideo? video;
  final String? address;
  final String? communeId;
  final String? neighborhoodId;
  final Coordinates? coordinates;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final PriceLevel? priceLevel;
  final int? priceIndicative;
  final List<String> serviceIds;
  final List<OpeningSlot> openingHours;

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Les clés à null sont conservées : en PATCH, elles effacent le champ.
  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'category_id': categoryId,
    'space_type_id': spaceTypeId,
    'description': _text(description),
    'logo_url': _text(logoUrl),
    'cover_url': _text(coverUrl),
    ...PresentationVideo.toFields(video),
    'address': _text(address),
    'city_id': cityId,
    'commune_id': communeId,
    'neighborhood_id': neighborhoodId,
    'coordinates': coordinates == null
        ? null
        : {'latitude': coordinates!.latitude, 'longitude': coordinates!.longitude},
    'phone': _text(phone),
    'whatsapp': _text(whatsapp),
    'website': _text(website),
    'price_level': priceLevel?.wire,
    'price_indicative': priceIndicative,
    'service_ids': serviceIds,
    'opening_hours': [
      for (final slot in openingHours)
        {'day_of_week': slot.dayOfWeek, 'opens_at': slot.opensAt, 'closes_at': slot.closesAt},
    ],
  };
}