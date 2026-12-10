import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'location_service.dart';

/// Préférences de l'appareil, chargées dans main() avant runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider doit être surchargé dans main()'),
);

enum ZoneMode { none, gps, place }

/// Zone de l'accueil : aucune, « Autour de moi » (GPS) ou une ville / commune.
class HomeZone {
  const HomeZone.none() : mode = ZoneMode.none, latitude = null, longitude = null, place = null;

  const HomeZone.gps(double this.latitude, double this.longitude) : mode = ZoneMode.gps, place = null;

  const HomeZone.place(LocationOption this.place) : mode = ZoneMode.place, latitude = null, longitude = null;

  final ZoneMode mode;
  final double? latitude;
  final double? longitude;
  final LocationOption? place;

  String get label => switch (mode) {
    ZoneMode.gps => 'Autour de moi',
    ZoneMode.place => place!.label,
    ZoneMode.none => "Toute la Côte d'Ivoire",
  };

  // --- Paramètres de /home (une commune prime sur sa ville) ---
  String? get cityId => (place != null && !place!.isCommune) ? place!.id : null;
  String? get communeId => (place != null && place!.isCommune) ? place!.id : null;

  Map<String, Object?> toJson() => switch (mode) {
    ZoneMode.none => {'mode': 'none'},
    ZoneMode.gps => {'mode': 'gps', 'lat': latitude, 'lng': longitude},
    ZoneMode.place => {'mode': 'place', 'place': place!.toJson()},
  };

  /// Lecture tolérante : une valeur illisible redonne « aucune zone ».
  static HomeZone decode(String? raw) {
    if (raw == null) return const HomeZone.none();
    try {
      final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return switch (json['mode']) {
        'gps' => HomeZone.gps((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
        'place' => HomeZone.place(LocationOption.fromJson(Map<String, dynamic>.from(json['place'] as Map))),
        _ => const HomeZone.none(),
      };
    } on Object {
      return const HomeZone.none();
    }
  }
}

class ZoneState {
  const ZoneState({required this.zone, required this.asked});

  final HomeZone zone;

  /// L'écran « Où êtes-vous ? » a déjà reçu une réponse (y compris « Plus tard »).
  final bool asked;
}

class ZoneController extends Notifier<ZoneState> {
  static const _zoneKey = 'planshap.zone';
  static const _askedKey = 'planshap.zone_asked';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  ZoneState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final zone = HomeZone.decode(prefs.getString(_zoneKey));
    // « Autour de moi » : position relue à chaque démarrage, sans redemander l'autorisation
    if (zone.mode == ZoneMode.gps) Future.microtask(refreshGps);
    return ZoneState(zone: zone, asked: prefs.getBool(_askedKey) ?? false);
  }

  /// « Utiliser ma position » : null si réussi, sinon la raison de l'échec.
  Future<GpsFailure?> useGps() async {
    final result = await ref.read(locationServiceProvider).currentPosition();
    if (!ref.mounted) return null;
    if (!result.isSuccess) return result.failure;
    await _save(HomeZone.gps(result.latitude!, result.longitude!));
    return null;
  }

  /// Mise à jour silencieuse de la position (mode GPS uniquement).
  Future<void> refreshGps() async {
    final result = await ref.read(locationServiceProvider).currentPositionIfAllowed();
    if (!ref.mounted || !result.isSuccess || state.zone.mode != ZoneMode.gps) {
      return;
    }
    await _save(HomeZone.gps(result.latitude!, result.longitude!));
  }

  Future<void> choosePlace(LocationOption option) => _save(HomeZone.place(option));

  /// « Plus tard » : on ne redemande plus, l'accueil s'ouvre sans zone.
  Future<void> skip() async {
    await _prefs.setBool(_askedKey, true);
    state = ZoneState(zone: state.zone, asked: true);
  }

  Future<void> _save(HomeZone zone) async {
    await _prefs.setString(_zoneKey, jsonEncode(zone.toJson()));
    await _prefs.setBool(_askedKey, true);
    if (ref.mounted) state = ZoneState(zone: zone, asked: true);
  }
}

final zoneProvider = NotifierProvider<ZoneController, ZoneState>(ZoneController.new);
