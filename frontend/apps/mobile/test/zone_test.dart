import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/features/location/application/location_service.dart';
import 'package:planshap_mobile/features/location/application/zone_controller.dart';
import 'package:planshap_mobile/router/router.dart';
import 'package:planshap_mobile/shared/text.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocation extends LocationService {
  GpsResult result = const GpsResult.success(5.36, -4.01);

  @override
  Future<GpsResult> currentPosition() async => result;

  @override
  Future<GpsResult> currentPositionIfAllowed() async => result;
}

const _cocody = LocationOption(
  id: 'cocody',
  level: LocationLevel.commune,
  name: 'Cocody',
  label: 'Cocody, Abidjan',
  cityId: 'abidjan',
);

Future<ProviderContainer> _container(_FakeLocation location, [Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      locationServiceProvider.overrideWithValue(location),
    ],
  );
  container.listen(zoneProvider, (_, _) {});
  return container;
}

void main() {
  test('premier lancement : aucune zone, question pas encore posée', () async {
    final container = await _container(_FakeLocation());
    addTearDown(container.dispose);
    expect(container.read(zoneProvider).asked, isFalse);
    expect(container.read(zoneProvider).zone.mode, ZoneMode.none);
  });

  test('« Utiliser ma position » : zone GPS mémorisée sur l\'appareil', () async {
    final location = _FakeLocation();
    final container = await _container(location);
    addTearDown(container.dispose);

    expect(await container.read(zoneProvider.notifier).useGps(), isNull);
    expect(container.read(zoneProvider).zone.mode, ZoneMode.gps);
    expect(container.read(zoneProvider).asked, isTrue);

    // Relance de l'app : la zone est relue
    final preferences = await SharedPreferences.getInstance();
    expect(HomeZone.decode(preferences.getString('planshap.zone')).mode, ZoneMode.gps);
  });

  test('autorisation refusée : raison renvoyée, la question reste ouverte', () async {
    final location = _FakeLocation()..result = const GpsResult.failure(GpsFailure.denied);
    final container = await _container(location);
    addTearDown(container.dispose);

    expect(await container.read(zoneProvider.notifier).useGps(), GpsFailure.denied);
    expect(container.read(zoneProvider).asked, isFalse);
  });

  test('commune choisie : commune_id envoyé, pas city_id', () async {
    final container = await _container(_FakeLocation());
    addTearDown(container.dispose);

    await container.read(zoneProvider.notifier).choosePlace(_cocody);
    final zone = container.read(zoneProvider).zone;
    expect(zone.communeId, 'cocody');
    expect(zone.cityId, isNull);
    expect(zone.label, 'Cocody, Abidjan');
  });

  test('« Plus tard » : plus de redirection vers /zone', () async {
    final container = await _container(_FakeLocation());
    addTearDown(container.dispose);

    expect(zoneRedirect(asked: false, uri: Uri.parse('/home')), '/zone');
    await container.read(zoneProvider.notifier).skip();
    expect(zoneRedirect(asked: container.read(zoneProvider).asked, uri: Uri.parse('/home')), isNull);
  });

  test('lien direct vers une fiche : jamais intercepté', () {
    expect(zoneRedirect(asked: false, uri: Uri.parse('/events/festival')), isNull);
  });

  test('recherche sans accents', () {
    expect(foldAccents('Côte d\'Ivoire'), "cote d'ivoire");
    expect(foldAccents('  BINGERVILLE '), 'bingerville');
  });
}
