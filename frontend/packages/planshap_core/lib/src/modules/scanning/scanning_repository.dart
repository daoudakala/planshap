import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';

Map<String, dynamic> _map(Object? json) => Map<String, dynamic>.from(json! as Map);

/// Contrôle des billets (/scan/…). Compte organisateur (owner, manager, controller) ou admin.
class ScanningRepository {
  ScanningRepository(this._api);

  final ApiClient _api;

  String _event(String id) => '/scan/events/${Uri.encodeComponent(id)}';

  Future<List<ScannableEvent>> events() => _api.get(
    '/scan/events',
    parse: (json) => [for (final item in json! as List) ScannableEvent.fromJson(_map(item))],
  );

  /// Toujours 200 : le résultat (accordé ou refusé) est dans le corps.
  Future<ScanOutcome> verify({
    required String eventId,
    required String token,
    String? deviceId,
    String? gate,
  }) => _api.post(
    '/scan/verify',
    body: {'event_id': eventId, 'token': token, 'device_id': ?deviceId, 'gate': ?gate},
    parse: (json) => ScanOutcome.fromJson(_map(json)),
  );

  Future<ScanManifest> manifest(String eventId) =>
      _api.get('${_event(eventId)}/manifest', parse: (json) => ScanManifest.fromJson(_map(json)));

  /// 500 scans au plus par appel (le contrôleur découpe la file).
  Future<SyncReport> sync(String eventId, List<OfflineScan> scans) => _api.post(
    '${_event(eventId)}/sync',
    body: {'scans': [for (final scan in scans) scan.toJson()]},
    parse: (json) => SyncReport.fromJson(_map(json)),
  );

  Future<ScanStats> stats(String eventId) =>
      _api.get('${_event(eventId)}/stats', parse: (json) => ScanStats.fromJson(_map(json)));
}

final scanningRepositoryProvider = Provider<ScanningRepository>(
  (ref) => ScanningRepository(ref.watch(apiClientProvider)),
);