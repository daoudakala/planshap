import 'package:freezed_annotation/freezed_annotation.dart';

import '../geo/models.dart';

part 'referential_models.freezed.dart';
part 'referential_models.g.dart';

// Référentiels vus par l'administration (geo/router_admin, catalog/router_admin).
// Chaque élément porte `sortOrder` et `isActive` (_AdminFlags) ; les listes admin
// contiennent aussi les éléments désactivés.

/// RegionAdminOut.
@freezed
abstract class RegionAdmin with _$RegionAdmin {
  const factory RegionAdmin({
    required String id,
    required String name,
    required String slug,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _RegionAdmin;

  factory RegionAdmin.fromJson(Map<String, dynamic> json) => _$RegionAdminFromJson(json);
}

/// CityAdminOut.
@freezed
abstract class CityAdmin with _$CityAdmin {
  const factory CityAdmin({
    required String id,
    required String regionId,
    required String name,
    required String slug,
    Coordinates? coordinates,
    String? description,
    String? coverImageUrl,
    @Default(false) bool isFeatured,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _CityAdmin;

  factory CityAdmin.fromJson(Map<String, dynamic> json) => _$CityAdminFromJson(json);
}

/// CommuneAdminOut.
@freezed
abstract class CommuneAdmin with _$CommuneAdmin {
  const factory CommuneAdmin({
    required String id,
    required String cityId,
    required String name,
    required String slug,
    Coordinates? coordinates,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _CommuneAdmin;

  factory CommuneAdmin.fromJson(Map<String, dynamic> json) => _$CommuneAdminFromJson(json);
}

/// NeighborhoodAdminOut.
@freezed
abstract class NeighborhoodAdmin with _$NeighborhoodAdmin {
  const factory NeighborhoodAdmin({
    required String id,
    required String communeId,
    required String name,
    required String slug,
    Coordinates? coordinates,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _NeighborhoodAdmin;

  factory NeighborhoodAdmin.fromJson(Map<String, dynamic> json) => _$NeighborhoodAdminFromJson(json);
}

/// CategoryAdminOut : catégorie de lieux.
@freezed
abstract class CategoryAdmin with _$CategoryAdmin {
  const factory CategoryAdmin({
    required String id,
    required String name,
    required String slug,
    String? description,
    required String icon,
    required String color,
    @Default(true) bool showOnHome,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _CategoryAdmin;

  factory CategoryAdmin.fromJson(Map<String, dynamic> json) => _$CategoryAdminFromJson(json);
}

/// SpaceTypeAdminOut : type de lieu d'une catégorie.
@freezed
abstract class SpaceTypeAdmin with _$SpaceTypeAdmin {
  const factory SpaceTypeAdmin({
    required String id,
    required String categoryId,
    required String name,
    required String slug,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _SpaceTypeAdmin;

  factory SpaceTypeAdmin.fromJson(Map<String, dynamic> json) => _$SpaceTypeAdminFromJson(json);
}

/// ServiceAdminOut : équipement d'un lieu.
@freezed
abstract class ServiceAdmin with _$ServiceAdmin {
  const factory ServiceAdmin({
    required String id,
    required String name,
    required String slug,
    required String icon,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _ServiceAdmin;

  factory ServiceAdmin.fromJson(Map<String, dynamic> json) => _$ServiceAdminFromJson(json);
}

/// EventCategoryAdminOut.
@freezed
abstract class EventCategoryAdmin with _$EventCategoryAdmin {
  const factory EventCategoryAdmin({
    required String id,
    required String name,
    required String slug,
    required String icon,
    required String color,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _EventCategoryAdmin;

  factory EventCategoryAdmin.fromJson(Map<String, dynamic> json) => _$EventCategoryAdminFromJson(json);
}

/// InterestAdminOut : centre d'intérêt, lié au plus à une catégorie de lieux ou d'événements.
@freezed
abstract class InterestAdmin with _$InterestAdmin {
  const factory InterestAdmin({
    required String id,
    required String name,
    required String slug,
    String? icon,
    String? categoryId,
    String? eventCategoryId,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,
  }) = _InterestAdmin;

  factory InterestAdmin.fromJson(Map<String, dynamic> json) => _$InterestAdminFromJson(json);
}

// ---------------------------------------------------------------------------
// Saisies (création et modification : formulaire complet envoyé)
// ---------------------------------------------------------------------------

String? _clean(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Couleur #RRGGBB (règle HexColor du backend).
bool isHexColor(String value) => RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value.trim());

/// Région : nom, ordre.
class RegionInput {
  const RegionInput({required this.name, this.sortOrder = 0});

  final String name;
  final int sortOrder;

  Map<String, dynamic> toJson() => {'name': name.trim(), 'sort_order': sortOrder};
}

/// Ville (région modifiable ; à la création, le backend crée aussi une commune du même nom).
class CityInput {
  const CityInput({
    required this.regionId,
    required this.name,
    this.sortOrder = 0,
    this.coordinates,
    this.description,
    this.coverUrl,
    this.isFeatured = false,
  });

  factory CityInput.fromAdmin(CityAdmin city) => CityInput(
    regionId: city.regionId,
    name: city.name,
    sortOrder: city.sortOrder,
    coordinates: city.coordinates,
    description: city.description,
    coverUrl: city.coverImageUrl,
    isFeatured: city.isFeatured,
  );

  final String regionId;
  final String name;
  final int sortOrder;
  final Coordinates? coordinates;
  final String? description;
  final String? coverUrl;
  final bool isFeatured;

  Map<String, dynamic> toJson() => {
    'region_id': regionId,
    'name': name.trim(),
    'sort_order': sortOrder,
    'coordinates': coordinates?.toJson(),
    'description': _clean(description),
    'cover_url': _clean(coverUrl),
    'is_featured': isFeatured,
  };
}

/// Commune ou quartier : nom, ordre, GPS (le parent est donné à la création).
class PlaceInput {
  const PlaceInput({required this.name, this.sortOrder = 0, this.coordinates});

  final String name;
  final int sortOrder;
  final Coordinates? coordinates;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'sort_order': sortOrder,
    'coordinates': coordinates?.toJson(),
  };
}

/// Catégorie de lieux.
class CategoryInput {
  const CategoryInput({
    required this.name,
    required this.icon,
    required this.color,
    this.description,
    this.showOnHome = true,
    this.sortOrder = 0,
  });

  factory CategoryInput.fromAdmin(CategoryAdmin category) => CategoryInput(
    name: category.name,
    icon: category.icon,
    color: category.color,
    description: category.description,
    showOnHome: category.showOnHome,
    sortOrder: category.sortOrder,
  );

  final String name;
  final String icon;
  final String color;
  final String? description;
  final bool showOnHome;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'icon': icon.trim(),
    'color': color.trim().toUpperCase(),
    'description': _clean(description),
    'show_on_home': showOnHome,
    'sort_order': sortOrder,
  };
}

/// Type de lieu (la catégorie est donnée à la création).
class SpaceTypeInput {
  const SpaceTypeInput({required this.name, this.sortOrder = 0});

  final String name;
  final int sortOrder;

  Map<String, dynamic> toJson() => {'name': name.trim(), 'sort_order': sortOrder};
}

/// Service (équipement).
class ServiceInput {
  const ServiceInput({required this.name, required this.icon, this.sortOrder = 0});

  final String name;
  final String icon;
  final int sortOrder;

  Map<String, dynamic> toJson() => {'name': name.trim(), 'icon': icon.trim(), 'sort_order': sortOrder};
}

/// Catégorie d'événements.
class EventCategoryInput {
  const EventCategoryInput({required this.name, required this.icon, required this.color, this.sortOrder = 0});

  final String name;
  final String icon;
  final String color;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'icon': icon.trim(),
    'color': color.trim().toUpperCase(),
    'sort_order': sortOrder,
  };
}

/// Centre d'intérêt : icône facultative, lien vers une catégorie de lieux OU d'événements (ou aucun).
class InterestInput {
  const InterestInput({required this.name, this.icon, this.categoryId, this.eventCategoryId, this.sortOrder = 0});

  final String name;
  final String? icon;
  final String? categoryId;
  final String? eventCategoryId;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'icon': _clean(icon),
    'category_id': categoryId,
    'event_category_id': categoryId == null ? eventCategoryId : null,
    'sort_order': sortOrder,
  };
}