import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  final homeJson = {
    'categories': [
      {
        'id': 'c1', 'name': 'Restaurants', 'slug': 'restaurants', 'description': null,
        'icon': 'restaurant', 'color': '#D75639', 'show_on_home': true,
      },
    ],
    'event_categories': [
      {'id': 'e1', 'name': 'Concerts', 'slug': 'concerts', 'icon': 'mic', 'color': '#E8743B'},
    ],
    'nearby_spaces': [
      {
        'id': 's1', 'slug': 'maquis-coin-des-amis', 'name': 'Le Coin des Amis',
        'category': {'id': 'c1', 'name': 'Restaurants', 'slug': 'restaurants', 'icon': 'restaurant', 'color': '#D75639'},
        'type_name': 'Maquis', 'cover_url': null, 'city_name': 'Abidjan', 'commune_name': 'Cocody',
        'rating_avg': 4, 'rating_count': 12, 'price_level': 'budget', 'price_indicative': 5000,
        'is_open_now': null, 'distance_m': 850, 'is_featured': false, 'is_favorite': false,
      },
    ],
    'featured': [
      {
        'kind': 'event', 'id': 'ev1', 'slug': 'festival-anoumabo', 'title': 'Festival Anoumabo',
        'image_url': null, 'starts_at': '2026-12-19T20:00:00Z', 'ends_at': '2026-12-20T02:00:00Z',
        'is_free': false, 'price_from': 3000,
        'categories': [
          {'id': 'e1', 'name': 'Concerts', 'slug': 'concerts', 'icon': 'mic', 'color': '#E8743B'},
        ],
        'place_name': 'Espace Ficgayo', 'place_slug': null, 'commune_name': 'Marcory',
        'city_name': 'Abidjan', 'organizer_name': 'Gaou Prod', 'has_ticketing': true,
      },
      {
        'kind': 'announcement', 'id': 'an1', 'slug': 'happy-hour', 'title': 'Happy hour',
        'image_url': null, 'starts_at': '2026-12-08T18:00:00Z', 'ends_at': null,
        'is_free': true, 'price_from': null, 'categories': [],
        'place_name': 'Bushman Café', 'place_slug': 'bushman-cafe', 'commune_name': null,
        'city_name': 'Abidjan', 'organizer_name': null, 'has_ticketing': false,
      },
    ],
    'destinations': [
      {
        'id': 'ci1', 'region_id': 'r1', 'name': 'Assinie', 'slug': 'assinie',
        'coordinates': {'latitude': 5.13, 'longitude': -3.28}, 'cover_image_url': null, 'is_featured': true,
      },
    ],
  };

  test('HomeData : lecture complète de HomeOut', () {
    final home = HomeData.fromJson(homeJson);

    expect(home.categories.single.showOnHome, isTrue);
    expect(home.eventCategories.single.slug, 'concerts');

    final space = home.nearbySpaces.single;
    expect(space.ratingAvg, 4.0); // entier JSON → double
    expect(space.priceLevel, PriceLevel.budget);
    expect(space.isOpenNow, isNull);

    final event = home.featured.first;
    expect(event.isEvent, isTrue);
    expect(event.displayPrice, 3000);
    expect(event.locationLabel, 'Marcory, Abidjan');
    expect(event.startsAt.isUtc, isTrue);

    final announcement = home.featured.last;
    expect(announcement.kind, FeedCardKind.announcement);
    expect(announcement.displayPrice, 0); // gratuit
    expect(announcement.locationLabel, 'Abidjan');

    expect(home.destinations.single.coordinates?.latitude, 5.13);
  });

  test('valeurs inconnues tolérées (nouvelle version du backend)', () {
    final card = FeedCard.fromJson({
      ...(homeJson['featured']! as List).first as Map<String, dynamic>,
      'kind': 'job_offer',
    });
    expect(card.kind, FeedCardKind.unknown);

    final option = LocationOption.fromJson({
      'id': 'x', 'level': 'district', 'name': 'X', 'label': 'X', 'city_id': 'c',
    });
    expect(option.level, LocationLevel.unknown);
  });
}