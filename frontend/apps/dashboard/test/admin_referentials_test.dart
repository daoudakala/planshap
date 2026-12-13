import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_dashboard/features/admin/application/admin_referentials.dart';
import 'package:planshap_ui/planshap_ui.dart';

void main() {
  GeoSelection geo(String location) => geoSelectionFromUri(Uri.parse(location));
  CatalogSelection catalog(String location) => catalogSelectionFromUri(Uri.parse(location));

  group('Géographie dans l’adresse', () {
    test('cascade complète', () {
      expect(geo('/admin/geo'), (regionId: null, cityId: null, communeId: null));
      expect(geo('/admin/geo?region=r&city=c&commune=m'), (regionId: 'r', cityId: 'c', communeId: 'm'));
    });

    test('niveau sans parent ignoré', () {
      expect(geo('/admin/geo?city=c&commune=m'), (regionId: null, cityId: null, communeId: null));
      expect(geo('/admin/geo?region=r&commune=m'), (regionId: 'r', cityId: null, communeId: null));
      expect(geo('/admin/geo?region=%20'), (regionId: null, cityId: null, communeId: null));
    });

    test('allers-retours', () {
      for (final selection in <GeoSelection>[
        (regionId: null, cityId: null, communeId: null),
        (regionId: 'r', cityId: null, communeId: null),
        (regionId: 'r', cityId: 'c', communeId: 'm'),
      ]) {
        expect(geo(adminGeoLocation(selection)), selection);
      }
      expect(adminGeoLocation((regionId: null, cityId: null, communeId: null)), '/admin/geo');
    });
  });

  group('Catalogue dans l’adresse', () {
    test('onglet par défaut : catégories de lieux (omis)', () {
      expect(catalog('/admin/catalog'), (tab: CatalogTab.categories, categoryId: null));
      expect(catalog('/admin/catalog?tab=inconnu'), (tab: CatalogTab.categories, categoryId: null));
      expect(adminCatalogLocation((tab: CatalogTab.categories, categoryId: null)), '/admin/catalog');
    });

    test('catégorie ouverte seulement dans son onglet', () {
      expect(catalog('/admin/catalog?category=k'), (tab: CatalogTab.categories, categoryId: 'k'));
      expect(catalog('/admin/catalog?tab=services&category=k'), (tab: CatalogTab.services, categoryId: null));
    });

    test('allers-retours', () {
      for (final selection in <CatalogSelection>[
        (tab: CatalogTab.categories, categoryId: 'k'),
        (tab: CatalogTab.services, categoryId: null),
        (tab: CatalogTab.eventCategories, categoryId: null),
        (tab: CatalogTab.interests, categoryId: null),
      ]) {
        expect(catalog(adminCatalogLocation(selection)), selection);
      }
      expect(
        adminCatalogLocation((tab: CatalogTab.eventCategories, categoryId: null)),
        '/admin/catalog?tab=event-categories',
      );
    });
  });

  test('ordre d’affichage', () {
    expect(parseSortOrder(''), 0);
    expect(parseSortOrder(' 12 '), 12);
    expect(parseSortOrder('-1'), isNull);
    expect(parseSortOrder('1,5'), isNull);
  });

  test('couleur', () {
    expect(colorFromHex('#D75639'), const Color(0xFFD75639));
    expect(colorFromHex('#d75639'), const Color(0xFFD75639));
    expect(colorFromHex('D75639'), isNull);
    expect(colorFromHex(null), isNull);
    for (final hex in referentialColors) {
      expect(colorFromHex(hex), isNotNull, reason: hex);
    }
  });

  test('icônes : clés partagées avec l’app, repli pour une clé inconnue', () {
    expect(referentialIconKeys, contains('restaurant'));
    expect(catalogIcon('restaurant'), Icons.restaurant_rounded);
    expect(catalogIcon('inconnue'), catalogFallbackIcon);
    expect(catalogIcon(null), catalogFallbackIcon);
    expect(isKnownCatalogIcon('wifi'), isTrue);
  });
}