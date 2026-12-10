import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic> _review({String id = 'r1', int rating = 5, bool mine = false}) => {
      'id': id,
      'rating': rating,
      'comment': 'Très bon accueil',
      'author': {'id': 'u1', 'display_name': 'Awa M.', 'initials': 'AM', 'avatar_url': null},
      'is_mine': mine,
      'created_at': '2026-12-01T10:00:00Z',
      'updated_at': '2026-12-01T10:00:00Z',
    };

void main() {
  test('lit SpaceReviewsOut (résumé, mon avis, page imbriquée)', () {
    final data = SpaceReviews.fromJson({
      'summary': {
        'average': 4,
        'count': 4,
        'distribution': [
          {'stars': 5, 'count': 2},
          {'stars': 4, 'count': 1},
          {'stars': 3, 'count': 0},
          {'stars': 2, 'count': 0},
          {'stars': 1, 'count': 1},
        ],
      },
      'my_review': _review(id: 'mine', rating: 4, mine: true),
      'reviews': {
        'items': [_review(), _review(id: 'r2', rating: 1)],
        'total': 3,
        'limit': 2,
        'offset': 0,
        'has_more': true,
      },
    });

    expect(data.summary.average, 4.0);
    expect(data.myReview?.isMine, isTrue);
    expect(data.reviews.items, hasLength(2));
    expect(data.reviews.hasMore, isTrue);
    expect(data.reviews.items.first.author.initials, 'AM');
    expect(data.reviews.items.first.createdAt, DateTime.utc(2026, 12, 1, 10));
  });

  test('sans compte : my_review absent', () {
    final data = SpaceReviews.fromJson({
      'summary': {'average': 0, 'count': 0, 'distribution': []},
      'reviews': {'items': [], 'total': 0, 'limit': 20, 'offset': 0, 'has_more': false},
    });
    expect(data.myReview, isNull);
    expect(data.reviews.items, isEmpty);
  });

  test('bars : toujours 5 → 1, parts', () {
    const summary = RatingSummary(
      average: 4.5,
      count: 4,
      distribution: [RatingBucket(stars: 5, count: 3), RatingBucket(stars: 4, count: 1)],
    );
    expect(summary.bars.map((b) => b.stars), [5, 4, 3, 2, 1]);
    expect(summary.bars.map((b) => b.count), [3, 1, 0, 0, 0]);
    expect(summary.shareOf(summary.bars.first), 0.75);
    expect(const RatingSummary().shareOf(const RatingBucket(stars: 5, count: 0)), 0);
  });

  test('motifs de signalement alignés sur le backend', () {
    expect(ReportReason.values.map((r) => r.wire), ['spam', 'offensive', 'fake', 'other']);
  });
}