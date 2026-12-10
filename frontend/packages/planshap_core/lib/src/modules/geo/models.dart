import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Coordinates : {latitude, longitude}.
@freezed
abstract class Coordinates with _$Coordinates {
  const factory Coordinates({
    required double latitude,
    required double longitude,
  }) = _Coordinates;

  factory Coordinates.fromJson(Map<String, dynamic> json) =>
      _$CoordinatesFromJson(json);
}

/// CityOut : destinations de l'accueil, villes du sélecteur.
@freezed
abstract class City with _$City {
  const factory City({
    required String id,
    required String regionId,
    required String name,
    required String slug,
    Coordinates? coordinates,
    String? description,
    String? coverImageUrl,
    @Default(false) bool isFeatured,
  }) = _City;

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json);
}

@JsonEnum()
enum LocationLevel { city, commune, unknown }

/// LocationOption : sélecteur unifié « Choisir une ville / commune » (Abidjan, Cocody, Assinie…).
@freezed
abstract class LocationOption with _$LocationOption {
  const LocationOption._();

  const factory LocationOption({
    required String id,
    @JsonKey(unknownEnumValue: LocationLevel.unknown)
    required LocationLevel level,
    required String name,

    /// « Cocody, Abidjan ».
    required String label,
    required String cityId,
    Coordinates? coordinates,
  }) = _LocationOption;

  factory LocationOption.fromJson(Map<String, dynamic> json) =>
      _$LocationOptionFromJson(json);

  bool get isCommune => level == LocationLevel.commune;
}

/// CommuneOut : commune d'une ville (Cocody, Plateau…), liste liée du formulaire de lieu.
@freezed
abstract class Commune with _$Commune {
  const factory Commune({
    required String id,
    required String cityId,
    required String name,
    required String slug,
    Coordinates? coordinates,
  }) = _Commune;

  factory Commune.fromJson(Map<String, dynamic> json) =>
      _$CommuneFromJson(json);
}

/// NeighborhoodOut : quartier d'une commune (Riviera 2, Angré…).
@freezed
abstract class Neighborhood with _$Neighborhood {
  const factory Neighborhood({
    required String id,
    required String communeId,
    required String name,
    required String slug,
    Coordinates? coordinates,
  }) = _Neighborhood;

  factory Neighborhood.fromJson(Map<String, dynamic> json) =>
      _$NeighborhoodFromJson(json);
}