import 'package:freezed_annotation/freezed_annotation.dart';

import '../../pagination/paginated.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ReportReason (core/enums.py) — motifs de signalement d'un avis.
enum ReportReason {
  spam(
    'spam',
    'Spam ou publicité',
    'Contenu publicitaire ou sans rapport avec le lieu',
  ),
  offensive(
    'offensive',
    'Propos insultants',
    'Insultes, propos haineux ou discriminatoires',
  ),
  fake('fake', 'Faux avis', "L'auteur n'est vraisemblablement pas venu"),
  other('other', 'Autre', 'Précisez dans le commentaire');

  const ReportReason(this.wire, this.label, this.description);

  final String wire;
  final String label;
  final String description;
}

// ReviewAuthorOut
@freezed
abstract class ReviewAuthor with _$ReviewAuthor {
  const factory ReviewAuthor({
    required String id,
    required String displayName,

    /// Pastille « AM » quand il n'y a pas de photo.
    @Default('') String initials,
    String? avatarUrl,
  }) = _ReviewAuthor;

  factory ReviewAuthor.fromJson(Map<String, dynamic> json) =>
      _$ReviewAuthorFromJson(json);
}

// ReviewOut
@freezed
abstract class Review with _$Review {
  const Review._();

  const factory Review({
    required String id,
    required int rating,
    String? comment,
    required ReviewAuthor author,
    @Default(false) bool isMine,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);

  bool get wasEdited =>
      updatedAt.isAfter(createdAt.add(const Duration(minutes: 1)));
}

// RatingBucket
@freezed
abstract class RatingBucket with _$RatingBucket {
  const factory RatingBucket({required int stars, required int count}) =
      _RatingBucket;

  factory RatingBucket.fromJson(Map<String, dynamic> json) =>
      _$RatingBucketFromJson(json);
}

// RatingSummaryOut — « Avis des visiteurs » : moyenne, nombre, barres 5 → 1.
@freezed
abstract class RatingSummary with _$RatingSummary {
  const RatingSummary._();

  const factory RatingSummary({
    @Default(0) double average,
    @Default(0) int count,
    @Default(<RatingBucket>[]) List<RatingBucket> distribution,
  }) = _RatingSummary;

  factory RatingSummary.fromJson(Map<String, dynamic> json) =>
      _$RatingSummaryFromJson(json);

  /// Toujours 5 barres, de 5 à 1 étoile (0 pour une valeur absente).
  List<RatingBucket> get bars => [
    for (var stars = 5; stars >= 1; stars--)
      distribution.firstWhere(
        (b) => b.stars == stars,
        orElse: () => RatingBucket(stars: stars, count: 0),
      ),
  ];

  /// Part d'une barre (0 → 1) pour l'affichage.
  double shareOf(RatingBucket bucket) => count == 0 ? 0 : bucket.count / count;
}

/// SpaceReviewsOut — résumé, mon avis (connecté) et page des autres avis.
class SpaceReviews {
  const SpaceReviews({
    required this.summary,
    this.myReview,
    required this.reviews,
  });

  factory SpaceReviews.fromJson(Map<String, dynamic> json) {
    final mine = json['my_review'];
    return SpaceReviews(
      summary: RatingSummary.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map),
      ),
      myReview: mine == null
          ? null
          : Review.fromJson(Map<String, dynamic>.from(mine as Map)),
      reviews: Paginated.fromJson(json['reviews'], Review.fromJson),
    );
  }

  final RatingSummary summary;
  final Review? myReview;
  final Paginated<Review> reviews;
}
