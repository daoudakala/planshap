import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  const concerts = {'id': 'e1', 'name': 'Concerts', 'slug': 'concerts', 'icon': 'concert', 'color': '#D75639'};

  test('EventSummary : lieu, organisateur, prix', () {
    final event = EventSummary.fromJson({
      'id': 'ev1', 'slug': 'demo-live-afro-jazz-rooftop', 'title': 'Live Afro Jazz au Rooftop',
      'cover_url': null, 'starts_at': '2026-12-08T21:00:00Z', 'ends_at': '2026-12-09T03:00:00Z',
      'is_free': false, 'price_from': 5000, 'categories': [concerts],
      'venue': {
        'name': 'Rooftop Lagune', 'space_id': 's1', 'space_slug': 'demo-rooftop-lagune',
        'city_name': 'Abidjan', 'commune_name': 'Plateau',
      },
      'organizer': {
        'id': 'o1', 'slug': 'demo-plan-shap-events', 'name': 'PLAN SHAP Démo Events',
        'logo_url': null, 'is_verified': true,
      },
      'distance_m': 1200, 'is_featured': true, 'is_past': false, 'is_favorite': false,
    });
    expect(event.displayPrice, 5000);
    expect(event.locationLabel, 'Plateau, Abidjan');
    expect(event.venue.spaceSlug, 'demo-rooftop-lagune');
    expect(event.organizer.isVerified, isTrue);
    expect(event.categories.single.slug, 'concerts');
  });

  test('AnnouncementSummary : type « new » → nouveauté, type inconnu toléré', () {
    final json = {
      'id': 'an1', 'slug': 'demo-nouveau-spa-palmiers', 'title': 'Nouveau : spa face à la mer',
      'type': 'new', 'image_url': null, 'starts_at': '2026-12-03T09:00:00Z', 'ends_at': null,
      'is_free': true, 'price_from': null, 'categories': [concerts],
      'space': {
        'id': 's6', 'slug': 'demo-hotel-palmiers-assinie', 'name': "Hôtel Les Palmiers d'Assinie",
        'city_name': 'Assinie', 'commune_name': null,
      },
    };
    final announcement = AnnouncementSummary.fromJson(json);
    expect(announcement.type, AnnouncementType.novelty);
    expect(announcement.type.label, 'Nouveauté');
    expect(announcement.displayPrice, 0);
    expect(announcement.locationLabel, 'Assinie');

    expect(AnnouncementSummary.fromJson({...json, 'type': 'flash_sale'}).type, AnnouncementType.unknown);
  });
}