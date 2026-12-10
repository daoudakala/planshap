import 'package:freezed_annotation/freezed_annotation.dart';

import '../../filters/search_filters.dart';
import '../../json_helpers.dart';
import '../catalog/models.dart';
import '../geo/models.dart';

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
  }) = _SpaceDetail;

  factory SpaceDetail.fromJson(Map<String, dynamic> json) =>
      _$SpaceDetailFromJson(json);

  List<SpaceMedia> get sortedGallery =>
      [...gallery]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// Créneaux d'un jour (0 = lundi), triés par ouverture.
  List<OpeningSlot> slotsFor(int dayOfWeek) =>
      openingHours.where((s) => s.dayOfWeek == dayOfWeek).toList()
        ..sort((a, b) => a.opensMinutes.compareTo(b.opensMinutes));

  bool get hasContact => phone != null || whatsapp != null || website != null;
}
