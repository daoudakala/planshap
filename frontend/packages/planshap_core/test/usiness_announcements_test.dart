import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

/// AnnouncementBusinessOut tel que renvoyé par GET /business/announcements/{id}.
Map<String, dynamic> announcementJson({String status = 'published', bool isFree = false}) => {
  'id': 'ann-1',
  'slug': 'happy-hour-du-jeudi-maquis-du-port',
  'title': 'Happy hour du jeudi',
  'type': 'happy_hour',
  'image_url': 'https://cdn.example/ann.jpg',
  'starts_at': '2026-12-11T17:00:00Z',
  'ends_at': '2026-12-11T21:00:00Z',
  'is_free': isFree,
  'price_from': isFree ? null : 2000,
  'categories': [
    {'id': 'ec-1', 'name': 'Soirées', 'slug': 'soirees', 'icon': 'party', 'color': '#123456'},
  ],
  'space': {'id': 'space-1', 'slug': 'maquis-du-port', 'name': 'Maquis du Port', 'city_name': 'Abidjan', 'commune_name': null},
  'distance_m': null,
  'is_featured': false,
  'is_past': false,
  'is_favorite': false,
  'description': 'Cocktails à moitié prix.',
  'address': 'Boulevard de la Lagune',
  'coordinates': null,
  'phone': '+2250700001111',
  'whatsapp': null,
  'share_url': 'https://planshap.ci/annonces/happy-hour-du-jeudi-maquis-du-port',
  'status': status,
  'removed_reason': status == 'removed' ? 'Contenu trompeur' : null,
  'view_count': 7,
  'published_at': '2026-12-10T12:00:00Z',
  'featured_until': null,
  'created_at': '2026-12-10T11:00:00Z',
  'updated_at': '2026-12-10T12:00:00Z',
};

void main() {
  group('AnnouncementBusiness', () {
    test('lit l’annonce gestionnaire, détail et résumé compris', () {
      final announcement = AnnouncementBusiness.fromJson(announcementJson());
      expect(announcement.id, 'ann-1');
      expect(announcement.title, 'Happy hour du jeudi');
      expect(announcement.summary.type, AnnouncementType.happyHour);
      expect(announcement.summary.space.id, 'space-1');
      expect(announcement.detail.description, 'Cocktails à moitié prix.');
      expect(announcement.status, AnnouncementStatus.published);
      expect(announcement.viewCount, 7);
    });

    test('retrait par la modération : motif lu, annonce non modifiable', () {
      final announcement = AnnouncementBusiness.fromJson(announcementJson(status: 'removed'));
      expect(announcement.status, AnnouncementStatus.removed);
      expect(announcement.removedReason, 'Contenu trompeur');
      expect(announcement.status.isEditable, isFalse);
    });

    test('statut inconnu : valeur de repli', () {
      expect(AnnouncementBusiness.fromJson(announcementJson(status: 'archived')).status, AnnouncementStatus.unknown);
    });

    test('boutons proposés selon le statut', () {
      expect(AnnouncementStatus.values.where((s) => s.canPublish), [
        AnnouncementStatus.draft,
        AnnouncementStatus.withdrawn,
      ]);
      expect(AnnouncementStatus.values.where((s) => s.canWithdraw), [AnnouncementStatus.published]);
    });
  });

  group('AnnouncementInput', () {
    test('pré-rempli depuis l’annonce, renvoyé à l’identique (sans le lieu en modification)', () {
      final input = AnnouncementInput.fromBusiness(AnnouncementBusiness.fromJson(announcementJson()));
      final update = input.toUpdateJson();

      expect(update.containsKey('space_id'), isFalse);
      expect(update['title'], 'Happy hour du jeudi');
      expect(update['type'], 'happy_hour');
      expect(update['starts_at'], '2026-12-11T17:00:00.000Z');
      expect(update['ends_at'], '2026-12-11T21:00:00.000Z');
      expect(update['price_from'], 2000);
      expect(update['event_category_ids'], ['ec-1']);
    });

    test('création : lieu et publication immédiate', () {
      final input = AnnouncementInput.fromBusiness(AnnouncementBusiness.fromJson(announcementJson()));
      final create = input.toCreateJson(publish: true);
      expect(create['space_id'], 'space-1');
      expect(create['publish'], isTrue);
      expect(input.toCreateJson()['publish'], isFalse);
    });

    test('gratuite : jamais de prix envoyé ; textes nettoyés', () {
      final json = AnnouncementInput(
        spaceId: 'space-1',
        title: '  Soirée gratuite ',
        type: AnnouncementType.novelty,
        startsAt: DateTime.utc(2026, 12, 20, 20),
        endsAt: DateTime.utc(2026, 12, 21, 2),
        description: '  ',
        isFree: true,
        priceFrom: 5000,
      ).toUpdateJson();

      expect(json['title'], 'Soirée gratuite');
      expect(json['type'], 'new');
      expect(json['is_free'], isTrue);
      expect(json['price_from'], isNull);
      expect(json['description'], isNull);
      expect(json.containsKey('image_url'), isTrue);
    });
  });
}