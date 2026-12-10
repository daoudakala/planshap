import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

Map<String, dynamic>? query(SearchFilters filters, SearchTarget target) =>
    ApiClient.cleanQuery(filters.toQuery(target));

void main() {
  test('événements : « Ce week-end » + chips en OU', () {
    final filters = SearchFilters(
      datePreset: DatePreset.weekend,
      categorySlugs: {'concerts', 'soirees'},
      price: PriceFilter.free,
    );
    expect(query(filters, SearchTarget.events), {
      'date_preset': 'weekend',
      'event_category_slugs': ['concerts', 'soirees'],
      'price': 'free',
    });
  });

  test('dates envoyées seulement avec « Choisir des dates »', () {
    final dates = SearchFilters(
      dateFrom: DateTime(2026, 12, 24),
      dateTo: DateTime(2026, 12, 31),
    );
    expect(
      query(
        dates.copyWith(datePreset: DatePreset.tonight),
        SearchTarget.events,
      ),
      {'date_preset': 'tonight'},
    );
    expect(
      query(dates.copyWith(datePreset: DatePreset.custom), SearchTarget.events),
      {
        'date_preset': 'custom',
        'date_from': '2026-12-24',
        'date_to': '2026-12-31',
      },
    );
  });

  test('lieux : ni dates ni prix FCFA, budget et services à la place', () {
    final filters = SearchFilters(
      datePreset: DatePreset.today,
      price: PriceFilter.paid,
      spaceCategorySlug: 'restaurants',
      priceLevels: {PriceLevel.budget, PriceLevel.moderate},
      openNow: true,
      minRating: 4,
    );
    expect(query(filters, SearchTarget.spaces), {
      'category_slug': 'restaurants',
      'price_levels': ['budget', 'moderate'],
      'open_now': 'true',
      'min_rating': '4.0',
    });
  });

  test(
    'position : lat/lng ensemble, rayon et tri distance seulement avec position',
    () {
      final noPosition = SearchFilters(radiusKm: 5, sort: SearchSort.distance);
      expect(query(noPosition, SearchTarget.events), isNull);

      final withPosition = noPosition.copyWith(lat: 5.36, lng: -4.01);
      expect(query(withPosition, SearchTarget.events), {
        'lat': '5.36',
        'lng': '-4.01',
        'radius_km': '5.0',
        'sort': 'distance',
      });
    },
  );

  test('tri non accepté par la cible : pas envoyé', () {
    // « Mieux notés » n'existe que pour les lieux
    final rating = SearchFilters(sort: SearchSort.rating);
    expect(query(rating, SearchTarget.spaces), {'sort': 'rating'});
    expect(query(rating, SearchTarget.events), isNull);

    // Pas de tri par date ni par prix pour les lieux
    expect(
      query(SearchFilters(sort: SearchSort.price), SearchTarget.spaces),
      isNull,
    );
  });

  test('annonces : types, « nouveauté » envoyé en new', () {
    final filters = SearchFilters(
      announcementTypes: {AnnouncementType.novelty, AnnouncementType.happyHour},
    );
    expect(query(filters, SearchTarget.announcements), {
      'types': ['new', 'happy_hour'],
    });
  });

  test('pastille de filtres et réinitialisation', () {
    final filters = SearchFilters(
      q: 'jazz',
      categorySlugs: {'concerts'},
      datePreset: DatePreset.weekend,
      priceMax: 10000,
      lat: 5.36,
      lng: -4.01,
      radiusKm: 10,
    );
    expect(
      filters.activeCount(SearchTarget.events),
      3,
    ); // dates, prix, distance

    final reset = filters.reset();
    expect(reset.q, isNull);
    expect(reset.categorySlugs, isEmpty);
    expect(reset.hasPosition, isTrue); // la position n'est pas un filtre
    expect(reset.activeCount(SearchTarget.events), 0);
  });
  test('combinaisons refusées par le backend : jamais envoyées', () {
    // « Gratuit » + fourchette → fourchette ignorée
    expect(
      query(
        SearchFilters(price: PriceFilter.free, priceMin: 1000, priceMax: 5000),
        SearchTarget.feed,
      ),
      {'price': 'free'},
    );
    // « Choisir des dates » sans date → ignoré
    expect(
      query(SearchFilters(datePreset: DatePreset.custom), SearchTarget.events),
      isNull,
    );
    // Bornes inversées → remises dans l'ordre
    expect(
      query(
        SearchFilters(priceMin: 10000, priceMax: 2000),
        SearchTarget.events,
      ),
      {'price_min': '2000', 'price_max': '10000'},
    );
    // Rayon borné à 200 km
    expect(
      query(
        SearchFilters(lat: 5.36, lng: -4.01, radiusKm: 500),
        SearchTarget.events,
      )?['radius_km'],
      '200.0',
    );
  });
}
