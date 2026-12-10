import 'package:freezed_annotation/freezed_annotation.dart';

import '../catalog/models.dart';
import '../geo/models.dart';
import '../spaces/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Fiche à ouvrir depuis une carte du flux.
@JsonEnum()
enum FeedCardKind { event, announcement, unknown }

/// FeedCategoryOut.
@freezed
abstract class FeedCategory with _$FeedCategory {
  const factory FeedCategory({
    required String id,
    required String name,
    required String slug,
    @Default('') String icon,
    @Default('') String color,
  }) = _FeedCategory;

  factory FeedCategory.fromJson(Map<String, dynamic> json) =>
      _$FeedCategoryFromJson(json);
}

/// FeedCardOut : carte commune aux événements et aux annonces.
@freezed
abstract class FeedCard with _$FeedCard {
  const FeedCard._();

  const factory FeedCard({
    @JsonKey(unknownEnumValue: FeedCardKind.unknown) required FeedCardKind kind,
    required String id,
    required String slug,
    required String title,
    String? imageUrl,
    required DateTime startsAt,
    DateTime? endsAt,
    @Default(false) bool isFree,

    /// « À partir de 3 000 FCFA ».
    int? priceFrom,
    @Default(<FeedCategory>[]) List<FeedCategory> categories,

    /// « Espace Ficgayo ».
    required String placeName,

    /// Fiche du lieu PLAN SHAP, si le lieu est référencé.
    String? placeSlug,
    String? communeName,
    required String cityName,

    /// Événements : « Organisé par … ».
    String? organizerName,

    /// Bouton « Acheter un billet ».
    @Default(false) bool hasTicketing,
    int? distanceM,
    @Default(false) bool isFeatured,
    @Default(false) bool isPast,
    @Default(false) bool isFavorite,
  }) = _FeedCard;

  factory FeedCard.fromJson(Map<String, dynamic> json) =>
      _$FeedCardFromJson(json);

  bool get isEvent => kind == FeedCardKind.event;

  /// Montant pour PriceText : 0 = gratuit, null = pas de prix connu.
  int? get displayPrice => isFree ? 0 : priceFrom;

  /// « Cocody, Abidjan » (ou la ville seule).
  String get locationLabel =>
      communeName == null ? cityName : '$communeName, $cityName';
}

/// HomeOut : l'écran d'accueil en une seule requête.
@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    /// Pastilles Restaurants, Hôtels, Plages…
    @Default(<CatalogCategory>[]) List<CatalogCategory> categories,

    /// Chips Concerts, Soirées, Brunch…
    @Default(<EventCategory>[]) List<EventCategory> eventCategories,

    /// « Près de vous » (vide sans zone).
    @Default(<SpaceSummary>[]) List<SpaceSummary> nearbySpaces,

    /// « À la une » (événements et annonces).
    @Default(<FeedCard>[]) List<FeedCard> featured,

    /// « Découvrez la Côte d'Ivoire ».
    @Default(<City>[]) List<City> destinations,
  }) = _HomeData;

  factory HomeData.fromJson(Map<String, dynamic> json) =>
      _$HomeDataFromJson(json);
}
