import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

/// SpaceBusinessOut tel que renvoyé par GET /business/spaces/{id}.
Map<String, dynamic> spaceBusinessJson({String status = 'published', String? role = 'owner'}) => {
  'id': 'space-1',
  'slug': 'maquis-du-port-abidjan',
  'name': 'Maquis du Port',
  'category': {'id': 'cat-1', 'name': 'Restaurants', 'slug': 'restaurants', 'icon': 'restaurant', 'color': '#D75639'},
  'type_name': 'Maquis',
  'cover_url': 'https://cdn.example/cover.jpg',
  'city_name': 'Abidjan',
  'commune_name': 'Cocody',
  'rating_avg': 4.5,
  'rating_count': 12,
  'price_level': 'moderate',
  'price_indicative': 7000,
  'is_open_now': true,
  'distance_m': null,
  'is_featured': false,
  'is_favorite': false,
  'description': 'Poisson braisé.',
  'logo_url': null,
  'gallery': [
    {'id': 'm2', 'url': 'https://cdn.example/2.jpg', 'caption': null, 'sort_order': 1},
    {'id': 'm1', 'url': 'https://cdn.example/1.jpg', 'caption': 'Terrasse', 'sort_order': 0},
  ],
  'address': 'Boulevard de la Lagune',
  'neighborhood_name': 'Riviera 2',
  'coordinates': {'latitude': 5.3364, 'longitude': -4.0267},
  'phone': '+2250700001111',
  'whatsapp': null,
  'website': null,
  'opening_hours': [
    {'day_of_week': 0, 'opens_at': '08:00:00', 'closes_at': '22:00:00'},
  ],
  'opening_summary': 'Ouvert le lundi',
  'services': [
    {'id': 'svc-wifi', 'name': 'Wi-Fi', 'slug': 'wifi', 'icon': 'wifi'},
  ],
  'share_url': 'https://planshap.ci/lieux/maquis-du-port-abidjan',
  'space_type_id': 'type-1',
  'city_id': 'city-1',
  'commune_id': 'commune-1',
  'neighborhood_id': 'nb-1',
  'status': status,
  'rejection_reason': null,
  'view_count': 42,
  'my_role': role,
  'submitted_at': '2026-12-01T10:00:00Z',
  'published_at': '2026-12-02T10:00:00Z',
  'featured_until': null,
  'created_at': '2026-11-30T10:00:00Z',
  'updated_at': '2026-12-02T10:00:00Z',
};

void main() {
  group('SpaceBusiness', () {
    test('lit la fiche gestionnaire, détail et résumé compris', () {
      final space = SpaceBusiness.fromJson(spaceBusinessJson());

      expect(space.id, 'space-1');
      expect(space.name, 'Maquis du Port');
      expect(space.summary.category.id, 'cat-1');
      expect(space.detail.services.single.id, 'svc-wifi');
      expect(space.detail.sortedGallery.map((m) => m.id), ['m1', 'm2']);
      expect(space.cityId, 'city-1');
      expect(space.spaceTypeId, 'type-1');
      expect(space.status, SpaceStatus.published);
      expect(space.myRole, SpaceManagerRole.owner);
      expect(space.viewCount, 42);
      expect(space.publishedAt, DateTime.utc(2026, 12, 2, 10));
    });

    test('statut ou rôle inconnus : valeur de repli', () {
      final space = SpaceBusiness.fromJson(spaceBusinessJson(status: 'on_hold', role: 'janitor'));
      expect(space.status, SpaceStatus.unknown);
      expect(space.myRole, SpaceManagerRole.unknown);
    });

    test('rôle absent (admin) : null', () {
      expect(SpaceBusiness.fromJson(spaceBusinessJson(role: null)).myRole, isNull);
    });

    test('soumission proposée seulement en brouillon ou après refus', () {
      expect(SpaceStatus.values.where((s) => s.canSubmit), [SpaceStatus.draft, SpaceStatus.rejected]);
    });
  });

  group('SpaceInput', () {
    test('pré-rempli depuis la fiche, puis renvoyé à l’identique', () {
      final json = SpaceInput.fromBusiness(SpaceBusiness.fromJson(spaceBusinessJson())).toJson();

      expect(json['name'], 'Maquis du Port');
      expect(json['category_id'], 'cat-1');
      expect(json['space_type_id'], 'type-1');
      expect(json['city_id'], 'city-1');
      expect(json['commune_id'], 'commune-1');
      expect(json['neighborhood_id'], 'nb-1');
      expect(json['cover_url'], 'https://cdn.example/cover.jpg');
      expect(json['coordinates'], {'latitude': 5.3364, 'longitude': -4.0267});
      expect(json['price_level'], 'moderate');
      expect(json['price_indicative'], 7000);
      expect(json['service_ids'], ['svc-wifi']);
      expect(json['opening_hours'], [
        {'day_of_week': 0, 'opens_at': '08:00:00', 'closes_at': '22:00:00'},
      ]);
    });

    test('textes nettoyés ; champ vide envoyé à null (effacement en PATCH)', () {
      final json = const SpaceInput(
        name: '  Chez Awa ',
        categoryId: 'cat-1',
        cityId: 'city-1',
        description: '   ',
        phone: ' +2250700001111 ',
        website: '',
      ).toJson();

      expect(json['name'], 'Chez Awa');
      expect(json['phone'], '+2250700001111');
      expect(json.containsKey('description'), isTrue);
      expect(json['description'], isNull);
      expect(json['website'], isNull);
      expect(json['coordinates'], isNull);
      expect(json['service_ids'], isEmpty);
    });
  });

  group('Géographie', () {
    test('commune et quartier', () {
      final commune = Commune.fromJson({'id': 'c1', 'city_id': 'city-1', 'name': 'Cocody', 'slug': 'cocody'});
      final neighborhood = Neighborhood.fromJson({
        'id': 'n1',
        'commune_id': 'c1',
        'name': 'Riviera 2',
        'slug': 'riviera-2',
        'coordinates': {'latitude': 5.36, 'longitude': -3.97},
      });
      expect(commune.cityId, 'city-1');
      expect(commune.coordinates, isNull);
      expect(neighborhood.communeId, 'c1');
      expect(neighborhood.coordinates?.latitude, 5.36);
    });
  });

  group('Médias', () {
    test('format d’après le nom de fichier', () {
      expect(ImageType.fromFileName('photo.JPG'), ImageType.jpeg);
      expect(ImageType.fromFileName('logo.png'), ImageType.png);
      expect(ImageType.fromFileName('a.b.webp'), ImageType.webp);
      expect(ImageType.fromFileName('anim.gif'), isNull);
      expect(ImageType.fromFileName('sans-extension'), isNull);
      expect(ImageType.allExtensions, ['jpg', 'jpeg', 'png', 'webp']);
    });

    test('ticket d’envoi', () {
      final ticket = UploadTicket.fromJson({
        'key': 'spaces/cover/abc.jpg',
        'upload_url': 'http://localhost:9000/planshap-media/spaces/cover/abc.jpg?X-Amz-Signature=x',
        'method': 'PUT',
        'headers': {'Content-Type': 'image/jpeg'},
        'public_url': 'http://localhost:9000/planshap-media/spaces/cover/abc.jpg',
        'expires_in': 900,
        'max_size_bytes': 5242880,
      });
      expect(ticket.headers['Content-Type'], 'image/jpeg');
      expect(ticket.maxSizeBytes, 5242880);
    });

    test('taille lisible', () {
      expect(formatFileSize(300 * 1024), '300 Ko');
      expect(formatFileSize(1572864), '1,5 Mo');
      expect(formatFileSize(12 * 1024 * 1024), '12 Mo');
    });
  });
}