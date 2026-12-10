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
