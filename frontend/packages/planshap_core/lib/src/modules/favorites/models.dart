import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Types de favoris : segment d'URL sous /me/favorites/.
/// Les villes existent côté backend ; l'app les ajoutera plus tard.
enum FavoriteKind {
  space('spaces', 'Lieux'),
  event('events', 'Événements'),
  announcement('announcements', 'Annonces'),
  city('cities', 'Villes');

  const FavoriteKind(this.path, this.label);

  final String path;
  final String label;
}

// FavoritesSummaryOut — compteurs du profil et des onglets Favoris.
@freezed
abstract class FavoritesSummary with _$FavoritesSummary {
  const FavoritesSummary._();

  const factory FavoritesSummary({
    @Default(0) int spaces,
    @Default(0) int cities,
    @Default(0) int events,
    @Default(0) int announcements,
    @Default(0) int total,
  }) = _FavoritesSummary;

  factory FavoritesSummary.fromJson(Map<String, dynamic> json) =>
      _$FavoritesSummaryFromJson(json);

  int countFor(FavoriteKind kind) => switch (kind) {
    FavoriteKind.space => spaces,
    FavoriteKind.event => events,
    FavoriteKind.announcement => announcements,
    FavoriteKind.city => cities,
  };
}
