import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic> _review({String status = 'published', int reports = 0}) => {
  'id': 'rv-1',
  'rating': 1,
  'comment': 'Arnaque',
  'author': {'id': 'u-1', 'display_name': 'Koffi K.', 'initials': 'KK'},
  'is_mine': false,
  'created_at': '2026-12-10T10:00:00Z',
  'updated_at': '2026-12-10T10:00:00Z',
  'space_id': 'sp-1',
  'space_name': 'Chez Ambroise',
  'space_slug': 'chez-ambroise-cocody',
  'status': status,
  'open_report_count': reports,
  'hidden_reason': status == 'hidden' ? 'Masquage automatique' : null,
  'hidden_at': null,
};

void main() {
  test('ReviewAdmin : avis, lieu, statut de modération', () {
    final review = ReviewAdmin.fromJson(_review(status: 'hidden', reports: 3));
    expect(review.id, 'rv-1');
    expect(review.review.rating, 1);
    expect((review.spaceName, review.status, review.openReportCount), (
      'Chez Ambroise',
      ReviewModerationStatus.hidden,
      3,
    ));
    expect(ReviewAdmin.fromJson({..._review(), 'status': 'archived'}).status, ReviewModerationStatus.unknown);
  });

  test('ReviewReportAdmin : motif connu ou inconnu, avis imbriqué', () {
    final report = ReviewReportAdmin.fromJson({
      'id': 'rp-1',
      'reason': 'offensive',
      'comment': 'Insultes',
      'status': 'open',
      'reporter_id': 'u-2',
      'created_at': '2026-12-11T10:00:00Z',
      'resolved_at': null,
      'review': _review(reports: 2),
    });
    expect(report.reportReason, ReportReason.offensive);
    expect(report.status, ReportStatus.open);
    expect(report.review.openReportCount, 2);
    expect(ReviewReportAdmin.fromJson({...report.toJson(), 'reason': 'scam', 'review': _review()}).reportReason, isNull);
  });

  test('décisions envoyées au backend', () {
    expect(ReportDecision.hideReview.wire, 'hide_review');
    expect(ReportDecision.dismiss.wire, 'dismiss');
  });
}