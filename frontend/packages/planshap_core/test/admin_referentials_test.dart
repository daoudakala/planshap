import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('ville admin : GPS, couverture, à la une, drapeaux', () {
    final city = CityAdmin.fromJson({
      'id': 'c-1',
      'region_id': 'r-1',
      'name': 'Assinie',
      'slug': 'assinie',
      'coordinates': {'latitude': 5.13, 'longitude': -3.28},
      'description': null,
      'cover_image_url': 'https://cdn.example/assinie.jpg',
      'is_featured': true,
      'sort_order': 3,
      'is_active': false,
    });
    expect(city.coordinates, const Coordinates(latitude: 5.13, longitude: -3.28));
    expect((city.isFeatured, city.sortOrder, city.isActive), (true, 3, false));

    // Saisie depuis la fiche : même contenu renvoyé (cover_image_url → cover_url)
    expect(CityInput.fromAdmin(city).toJson(), {
      'region_id': 'r-1',
      'name': 'Assinie',
      'sort_order': 3,
      'coordinates': {'latitude': 5.13, 'longitude': -3.28},
      'description': null,
      'cover_url': 'https://cdn.example/assinie.jpg',
      'is_featured': true,
    });
  });

  test('drapeaux absents : ordre 0, actif', () {
    final region = RegionAdmin.fromJson({'id': 'r-1', 'name': 'Sud-Como\u00E9', 'slug': 'sud-comoe'});
    expect((region.sortOrder, region.isActive), (0, true));
    final type = SpaceTypeAdmin.fromJson({'id': 't-1', 'category_id': 'k-1', 'name': 'Maquis', 'slug': 'maquis'});
    expect(type.categoryId, 'k-1');
  });

  test('catégorie : textes nettoyés, couleur en majuscules', () {
    final input = CategoryInput(
      name: '  Restaurants ',
      icon: 'restaurant',
      color: '#d75639',
      description: '   ',
      showOnHome: false,
      sortOrder: 2,
    );
    expect(input.toJson(), {
      'name': 'Restaurants',
      'icon': 'restaurant',
      'color': '#D75639',
      'description': null,
      'show_on_home': false,
      'sort_order': 2,
    });
  });

  test('commune ou quartier : GPS facultatif', () {
    expect(const PlaceInput(name: 'Cocody').toJson(), {'name': 'Cocody', 'sort_order': 0, 'coordinates': null});
  });

  test('centre d’int\u00E9r\u00EAt : un seul lien, icône facultative', () {
    expect(
      const InterestInput(name: 'Plage', icon: ' ', categoryId: 'k-1', eventCategoryId: 'e-1').toJson(),
      {'name': 'Plage', 'icon': null, 'category_id': 'k-1', 'event_category_id': null, 'sort_order': 0},
    );
    expect(const InterestInput(name: 'Concerts', eventCategoryId: 'e-1').toJson()['event_category_id'], 'e-1');
  });

  test('couleur #RRGGBB', () {
    expect(isHexColor('#D75639'), isTrue);
    expect(isHexColor(' #a1b2c3 '), isTrue);
    for (final value in ['D75639', '#D7563', '#D7563Z', '#D756390', '']) {
      expect(isHexColor(value), isFalse, reason: value);
    }
  });

  test('chemins d’administration', () {
    expect(ReferentialKind.spaceType.item('t 1'), '/admin/catalog/space-types/t%201');
    expect(ReferentialKind.neighborhood.path, '/admin/geo/neighborhoods');
  });
}