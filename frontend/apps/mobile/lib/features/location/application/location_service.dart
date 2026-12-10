import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

enum GpsFailure {
  /// Localisation du téléphone désactivée.
  serviceDisabled,

  /// Autorisation refusée (peut être redemandée).
  denied,

  /// Autorisation bloquée : seuls les réglages permettent de la rétablir.
  deniedForever,

  /// Position introuvable (délai dépassé, pas de dernière position connue).
  unavailable,
}

class GpsResult {
  const GpsResult.success(double this.latitude, double this.longitude) : failure = null;
  const GpsResult.failure(GpsFailure this.failure) : latitude = null, longitude = null;

  final double? latitude;
  final double? longitude;
  final GpsFailure? failure;

  bool get isSuccess => failure == null;
}

/// Enveloppe de geolocator : aucune exception ne remonte, seulement un GpsResult.
class LocationService {
  /// Précision « approximative » : suffisante pour un rayon de 10 km, plus respectueuse.
  static const _settings = LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10));

  /// Demande l'autorisation si nécessaire (action de l'utilisateur).
  Future<GpsResult> currentPosition() => _read(askPermission: true);

  /// Rafraîchissement silencieux au démarrage : ne demande rien.
  Future<GpsResult> currentPositionIfAllowed() => _read(askPermission: false);

  Future<GpsResult> _read({required bool askPermission}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const GpsResult.failure(GpsFailure.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && askPermission) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.deniedForever:
          return const GpsResult.failure(GpsFailure.deniedForever);
        case LocationPermission.denied:
        case LocationPermission.unableToDetermine:
          return const GpsResult.failure(GpsFailure.denied);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }

      try {
        final position = await Geolocator.getCurrentPosition(locationSettings: _settings);
        return GpsResult.success(position.latitude, position.longitude);
      } on TimeoutException {
        final last = await Geolocator.getLastKnownPosition();
        return last == null
            ? const GpsResult.failure(GpsFailure.unavailable)
            : GpsResult.success(last.latitude, last.longitude);
      }
    } on Object {
      return const GpsResult.failure(GpsFailure.unavailable);
    }
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
