import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/formatting.dart';
import '../../location/application/zone_controller.dart';
import '../data/scan_database.dart';

const _uuid = Uuid();

// ---------------------------------------------------------------------------
// Fournisseurs
// ---------------------------------------------------------------------------

final scanDatabaseProvider = Provider<ScanDatabase>((ref) {
  final db = ScanDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Identifiant stable de l'appareil de contrôle (journal des scans côté serveur).
final scanDeviceIdProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  const key = 'planshap.scan.device_id';
  final existing = prefs.getString(key);
  if (existing != null) return existing;
  final created = _uuid.v4();
  unawaited(prefs.setString(key, created));
  return created;
});

/// Événements que le compte peut contrôler (organisateur : owner / manager / controller, ou admin).
final scannableEventsProvider = FutureProvider.autoDispose<List<ScannableEvent>>((ref) {
  ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
  return ref.watch(scanningRepositoryProvider).events();
});

// ---------------------------------------------------------------------------
// État d'une session de contrôle
// ---------------------------------------------------------------------------

/// Résultat affiché en plein écran.
class ScanDisplay {
  const ScanDisplay({
    required this.result,
    required this.message,
    required this.offline,
    required this.at,
    this.ticketTypeName,
    this.attendeeName,
    this.code,
    this.firstUsedAt,
    this.firstUsedBy,
  });

  final ScanResult result;
  final String message;

  /// Décidé sur l'appareil (à confirmer à la synchronisation).
  final bool offline;
  final DateTime at;
  final String? ticketTypeName;
  final String? attendeeName;
  final String? code;
  final DateTime? firstUsedAt;
  final String? firstUsedBy;

  bool get granted => result.isGranted;
}

class ScanSessionState {
  const ScanSessionState({
    this.ready = false,
    this.ticketCount = 0,
    this.entered = 0,
    this.pending = 0,
    this.manifestAt,
    this.downloading = false,
    this.processing = false,
    this.online = true,
    this.syncing = false,
    this.last,
    this.conflicts = const [],
    this.notice,
    this.gate,
  });

  /// Manifeste présent sur l'appareil (contrôle hors-ligne possible).
  final bool ready;
  final int ticketCount;
  final int entered;
  final int pending;
  final DateTime? manifestAt;
  final bool downloading;
  final bool processing;

  /// Dernier échange avec le serveur réussi.
  final bool online;
  final bool syncing;
  final ScanDisplay? last;

  /// Conflits signalés par les synchronisations de cette session.
  final List<SyncItem> conflicts;

  /// Message ponctuel (échec de téléchargement, droits…).
  final String? notice;

  /// Porte / entrée (facultatif, journalisé).
  final String? gate;

  ScanSessionState copyWith({
    bool? ready,
    int? ticketCount,
    int? entered,
    int? pending,
    DateTime? manifestAt,
    bool? downloading,
    bool? processing,
    bool? online,
    bool? syncing,
    ScanDisplay? last,
    List<SyncItem>? conflicts,
    String? notice,
    bool clearNotice = false,
    String? gate,
    bool clearGate = false,
  }) => ScanSessionState(
    ready: ready ?? this.ready,
    ticketCount: ticketCount ?? this.ticketCount,
    entered: entered ?? this.entered,
    pending: pending ?? this.pending,
    manifestAt: manifestAt ?? this.manifestAt,
    downloading: downloading ?? this.downloading,
    processing: processing ?? this.processing,
    online: online ?? this.online,
    syncing: syncing ?? this.syncing,
    last: last ?? this.last,
    conflicts: conflicts ?? this.conflicts,
    notice: clearNotice ? null : (notice ?? this.notice),
    gate: clearGate ? null : (gate ?? this.gate),
  );
}

bool _isUnreachable(Object error) =>
    error is TimeoutException || (error is ApiException && (error.isNetwork || error.isServer));

// ---------------------------------------------------------------------------
// Contrôleur
// ---------------------------------------------------------------------------

class ScanController extends Notifier<ScanSessionState> {
  ScanController(this.eventId);

  final String eventId;

  static const _serverTimeout = Duration(seconds: 3);
  static const _repeatWindow = Duration(seconds: 3);
  static const _syncEvery = Duration(seconds: 30);
  static const _gateKey = 'planshap.scan.gate';

  Timer? _syncTimer;
  QrVerifier? _verifier;
  String? _verifierKey;
  String? _lastToken;
  DateTime? _lastTokenAt;

  ScanDatabase get _db => ref.read(scanDatabaseProvider);
  ScanningRepository get _api => ref.read(scanningRepositoryProvider);

  @override
  ScanSessionState build() {
    _syncTimer = Timer.periodic(_syncEvery, (_) => sync(silent: true));
    ref.onDispose(() => _syncTimer?.cancel());
    final gate = ref.read(sharedPreferencesProvider).getString(_gateKey);
    Future.microtask(_init);
    return ScanSessionState(gate: gate);
  }

  Future<void> _init() async {
    await _refreshCounts();
    await downloadManifest();
  }

  Future<void> _refreshCounts() async {
    final event = await _db.manifestEvent(eventId);
    final ticketCount = await _db.ticketCount(eventId);
    final entered = await _db.enteredCount(eventId);
    final pending = await _db.pendingCount(eventId);
    if (!ref.mounted) return;
    state = state.copyWith(
      ready: event != null,
      manifestAt: event?.downloadedAt,
      ticketCount: ticketCount,
      entered: entered,
      pending: pending,
    );
  }

  /// (Re)télécharge la liste des billets ; sans réseau, la copie existante reste utilisable.
  Future<void> downloadManifest() async {
    if (state.downloading) return;
    state = state.copyWith(downloading: true, clearNotice: true);
    try {
      final manifest = await _api.manifest(eventId);
      await _db.replaceManifest(manifest, DateTime.now().toUtc());
      if (!ref.mounted) return;
      state = state.copyWith(downloading: false, online: true);
      await _refreshCounts();
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        downloading: false,
        online: !_isUnreachable(error),
        notice: _isUnreachable(error)
            ? (state.ready ? null : 'Pas de réseau : la liste des billets n\'a pas pu être téléchargée.')
            : error.userMessage,
      );
    }
  }

  void setGate(String? gate) {
    final value = gate?.trim();
    final prefs = ref.read(sharedPreferencesProvider);
    if (value == null || value.isEmpty) {
      unawaited(prefs.remove(_gateKey));
      state = state.copyWith(clearGate: true);
    } else {
      unawaited(prefs.setString(_gateKey, value));
      state = state.copyWith(gate: value);
    }
  }

  /// Contenu lu par la caméra.
  Future<ScanDisplay?> scan(String raw) async {
    final token = raw.trim();
    final now = DateTime.now().toUtc();
    if (token.isEmpty || state.processing) return null;
    if (token == _lastToken && _lastTokenAt != null && now.difference(_lastTokenAt!) < _repeatWindow) {
      return null; // même QR encore devant la caméra
    }
    _lastToken = token;
    _lastTokenAt = now;
    state = state.copyWith(processing: true, clearNotice: true);

    ScanDisplay display;
    try {
      display = await _verifyOnline(token);
      if (state.pending > 0) unawaited(sync(silent: true));
    } on Object catch (error) {
      if (_isUnreachable(error)) {
        display = await _decideOffline(token, now);
      } else {
        display = ScanDisplay(
          result: ScanResult.invalid,
          message: error is ApiException ? error.userMessage : 'Contrôle impossible',
          offline: false,
          at: now,
        );
      }
    }

    if (!ref.mounted) return display;
    state = state.copyWith(processing: false, last: display);
    await _refreshCounts();
    return display;
  }

  Future<ScanDisplay> _verifyOnline(String token) async {
    final outcome = await _api
        .verify(eventId: eventId, token: token, deviceId: ref.read(scanDeviceIdProvider), gate: state.gate)
        .timeout(_serverTimeout);
    state = state.copyWith(online: true);

    if (outcome.granted) {
      final payload = await (await _currentVerifier())?.verify(token);
      if (payload != null) await _db.markUsedLocally(eventId, payload.ticketId, outcome.scannedAt);
    }
    final ticket = outcome.ticket;
    return ScanDisplay(
      result: outcome.result,
      message: outcome.message,
      offline: false,
      at: outcome.scannedAt,
      ticketTypeName: ticket?.ticketTypeName,
      attendeeName: ticket?.attendeeName ?? ticket?.buyerName,
      code: ticket?.code,
      firstUsedAt: outcome.firstUsedAt,
      firstUsedBy: outcome.firstUsedBy,
    );
  }

  Future<QrVerifier?> _currentVerifier() async {
    final event = await _db.manifestEvent(eventId);
    if (event == null) return null;
    if (_verifier == null || _verifierKey != event.publicKey) {
      _verifier = QrVerifier(event.publicKey);
      _verifierKey = event.publicKey;
    }
    return _verifier;
  }

  Future<ScanDisplay> _decideOffline(String token, DateTime now) async {
    final event = await _db.manifestEvent(eventId);
    if (ref.mounted) state = state.copyWith(online: false);
    if (event == null) {
      return ScanDisplay(
        result: ScanResult.invalid,
        message: 'Pas de réseau et aucune liste de billets sur cet appareil.',
        offline: true,
        at: now,
      );
    }

    final payload = await (await _currentVerifier())!.verify(token);
    final stored = payload == null ? null : await _db.ticket(eventId, payload.ticketId);
    final result = decideOffline(
      payload: payload,
      eventId: eventId,
      ticket: stored?.toManifestTicket(),
      usedLocally: stored?.usedLocallyAt != null,
      now: now,
      opensAt: event.scanOpensAt,
      closesAt: event.scanClosesAt,
    );

    if (result.isGranted && payload != null) {
      await _db.markUsedLocally(eventId, payload.ticketId, now);
    }
    await _db.addPending(
      StoredPendingScan(
        clientScanId: _uuid.v4(),
        eventId: eventId,
        token: token,
        scannedAt: now,
        localResult: result.wire,
        ticketId: payload?.ticketId,
        deviceId: ref.read(scanDeviceIdProvider),
        gate: state.gate,
      ),
    );

    final firstUse = stored?.usedLocallyAt;
    final message = switch (result) {
      ScanResult.granted => 'Accès autorisé — ${stored?.ticketTypeName ?? ''}'.trim(),
      ScanResult.alreadyUsed when firstUse != null => 'Déjà utilisé à ${formatHour(firstUse)}',
      _ => result.label,
    };
    return ScanDisplay(
      result: result,
      message: message,
      offline: true,
      at: now,
      ticketTypeName: stored?.ticketTypeName,
      attendeeName: stored?.attendeeName,
      code: stored?.code,
      firstUsedAt: firstUse,
    );
  }

  /// Envoie la file d'attente (paquets de 500) ; les conflits sont conservés pour affichage.
  Future<SyncReport?> sync({bool silent = false}) async {
    if (state.syncing) return null;
    final first = await _db.pending(eventId);
    if (first.isEmpty) return null;
    state = state.copyWith(syncing: true, clearNotice: true);

    var batch = first;
    final conflicts = [...state.conflicts];
    SyncReport? last;
    try {
      while (batch.isNotEmpty) {
        final report = await _api.sync(eventId, [
          for (final scan in batch)
            OfflineScan(
              clientScanId: scan.clientScanId,
              token: scan.token,
              scannedAt: scan.scannedAt,
              localResult: ScanResult.values.firstWhere(
                (r) => r.wire == scan.localResult,
                orElse: () => ScanResult.invalid,
              ),
              deviceId: scan.deviceId,
              gate: scan.gate,
            ),
        ]);
        await _db.deletePending(batch.map((s) => s.clientScanId));
        conflicts.addAll(report.items.where((item) => item.conflict));
        last = report;
        batch = await _db.pending(eventId);
      }
      if (!ref.mounted) return last;
      state = state.copyWith(syncing: false, online: true, conflicts: conflicts);
    } on ApiException catch (error) {
      if (!ref.mounted) return last;
      state = state.copyWith(
        syncing: false,
        online: !_isUnreachable(error),
        conflicts: conflicts,
        notice: silent
            ? null
            : (_isUnreachable(error) ? 'Pas de réseau : synchronisation reportée.' : error.userMessage),
      );
    }
    await _refreshCounts();
    return last;
  }
}

final scanControllerProvider = NotifierProvider.autoDispose.family<ScanController, ScanSessionState, String>(
  ScanController.new,
);
