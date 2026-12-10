import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// CategoryOut : catégorie de lieux (Restaurants, Hôtels, Plages…).
/// Nommée CatalogCategory côté Dart : `Category` existe déjà dans Flutter (foundation).
@freezed
abstract class CatalogCategory with _$CatalogCategory {
  const factory CatalogCategory({
    required String id,
    required String name,
    required String slug,
    String? description,

    /// Nom d'icône (correspondance Flutter dans l'app, icône de repli si inconnu).
    @Default('') String icon,

    /// Couleur « #RRGGBB » (AppColors.fromHex).
    @Default('') String color,
    @Default(false) bool showOnHome,
  }) = _CatalogCategory;

  factory CatalogCategory.fromJson(Map<String, dynamic> json) =>
      _$CatalogCategoryFromJson(json);
}

/// EventCategoryOut : chips Concerts, Soirées, Brunch…
@freezed
abstract class EventCategory with _$EventCategory {
  const factory EventCategory({
    required String id,
    required String name,
    required String slug,
    @Default('') String icon,
    @Default('') String color,
  }) = _EventCategory;

  factory EventCategory.fromJson(Map<String, dynamic> json) =>
      _$EventCategoryFromJson(json);
}

/// SpaceTypeOut : type de lieu propre à une catégorie (Maquis, Rooftop, Resort…).
@freezed
abstract class SpaceType with _$SpaceType {
  const factory SpaceType({
    required String id,
    required String categoryId,
    required String name,
    required String slug,
  }) = _SpaceType;

  factory SpaceType.fromJson(Map<String, dynamic> json) =>
      _$SpaceTypeFromJson(json);
}

/// ServiceOut : équipement d'un lieu (Wi-Fi, Parking, Piscine…).
/// Nommé CatalogService côté Dart (nom générique, et `SpaceService` est la liaison backend).
@freezed
abstract class CatalogService with _$CatalogService {
  const factory CatalogService({
    required String id,
    required String name,
    required String slug,
    @Default('') String icon,
  }) = _CatalogService;

  factory CatalogService.fromJson(Map<String, dynamic> json) =>
      _$CatalogServiceFromJson(json);
}
