import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  test('SpaceType et CatalogService : lecture des schémas du backend', () {
    final type = SpaceType.fromJson({
      'id': 't1',
      'category_id': 'c1',
      'name': 'Maquis',
      'slug': 'maquis',
    });
    expect(type.categoryId, 'c1');

    final service = CatalogService.fromJson({'id': 's1', 'name': 'Wi-Fi', 'slug': 'wi-fi', 'icon': 'wifi'});
    expect(service.icon, 'wifi');
  });

  test('recherche de lieux : seuls les paramètres de /spaces sont envoyés', () {
    final filters = SearchFilters(
      spaceCategorySlug: 'restaurants',
      priceLevels: {PriceLevel.budget},
      openNow: true,
      datePreset: DatePreset.tonight, // ignoré pour les lieux
      sort: SearchSort.rating,
    );
    expect(ApiClient.cleanQuery(filters.toQuery(SearchTarget.spaces)), {
      'category_slug': 'restaurants',
      'price_levels': ['budget'],
      'open_now': 'true',
      'sort': 'rating',
    });
  });
}