import 'package:freezed_annotation/freezed_annotation.dart';

import '../ticketing/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ScanResult (core/enums.py)
enum ScanResult {
  @JsonValue('granted')
  granted('granted', 'Accès autorisé'),
  @JsonValue('already_used')
  alreadyUsed('already_used', 'Déjà utilisé'),
  @JsonValue('invalid')
  invalid('invalid', 'Billet invalide'),
  @JsonValue('wrong_event')
  wrongEvent('wrong_event', 'Autre événement'),
  @JsonValue('cancelled')
  cancelled('cancelled', 'Billet annulé'),
  @JsonValue('refunded')
  refunded('refunded', 'Billet remboursé'),
  @JsonValue('event_not_started')
  eventNotStarted('event_not_started', 'Contrôle pas encore ouvert'),
  @JsonValue('event_ended')
  eventEnded('event_ended', 'Contrôle terminé'),
  unknown('unknown', 'Résultat inconnu');

  const ScanResult(this.wire, this.label);

  final String wire;
  final String label;

  bool get isGranted => this == granted;
}

// OrganizerMemberRole (core/enums.py)
enum OrganizerMemberRole {
  @JsonValue('owner')
  owner('Propriétaire'),
  @JsonValue('manager')
  manager('Gestionnaire'),
  @JsonValue('controller')
  controller('Contrôleur'),
  unknown('Inconnu');

  const OrganizerMemberRole(this.label);

  final String label;
}

// ScannableEventOut — liste « Contrôler les billets ».
@freezed
abstract class ScannableEvent with _$ScannableEvent {
  const factory ScannableEvent({
    required String id,
    required String title,
    String? coverUrl,
    required DateTime startsAt,
    required DateTime endsAt,
    required String venueName,
    required String organizerName,

    /// null pour un admin.
    @JsonKey(unknownEnumValue: OrganizerMemberRole.unknown) OrganizerMemberRole? myRole,
    @Default(0) int ticketsSold,
    @Default(0) int entered,

    /// Contrôle ouvert maintenant (6 h avant le début → 2 h après la fin).
    @Default(false) bool scanOpen,
    required DateTime scanOpensAt,
    required DateTime scanClosesAt,
  }) = _ScannableEvent;

  factory ScannableEvent.fromJson(Map<String, dynamic> json) => _$ScannableEventFromJson(json);
}

// ScannedTicketOut
@freezed
abstract class ScannedTicket with _$ScannedTicket {
  const factory ScannedTicket({
    required String code,
    required String ticketTypeName,
    String? attendeeName,
    required String buyerName,
  }) = _ScannedTicket;

  factory ScannedTicket.fromJson(Map<String, dynamic> json) => _$ScannedTicketFromJson(json);
}

// ScanOut — résultat affiché en plein écran.
@freezed
abstract class ScanOutcome with _$ScanOutcome {
  const factory ScanOutcome({
    @JsonKey(unknownEnumValue: ScanResult.unknown) required ScanResult result,
    required bool granted,
    required String message,
    ScannedTicket? ticket,
    DateTime? firstUsedAt,
    String? firstUsedBy,
    String? firstUsedGate,
    required DateTime scannedAt,
  }) = _ScanOutcome;

  factory ScanOutcome.fromJson(Map<String, dynamic> json) => _$ScanOutcomeFromJson(json);
}

// ManifestTicketOut
@freezed
abstract class ManifestTicket with _$ManifestTicket {
  const factory ManifestTicket({
    required String id,

    /// Version du QR attendue.
    required int v,
    required String code,
    @JsonKey(unknownEnumValue: TicketStatus.unknown) required TicketStatus status,
    required String ticketTypeName,
    String? attendeeName,
    DateTime? usedAt,
  }) = _ManifestTicket;

  factory ManifestTicket.fromJson(Map<String, dynamic> json) => _$ManifestTicketFromJson(json);
}

// ManifestOut — conservé sur l'appareil de contrôle.
@freezed
abstract class ScanManifest with _$ScanManifest {
  const factory ScanManifest({
    required String eventId,
    required String eventTitle,
    required DateTime generatedAt,

    /// Clé publique Ed25519 (base64 standard) pour vérifier les QR hors-ligne.
    required String publicKey,
    required DateTime scanOpensAt,
    required DateTime scanClosesAt,
    @Default(<ManifestTicket>[]) List<ManifestTicket> tickets,
  }) = _ScanManifest;

  factory ScanManifest.fromJson(Map<String, dynamic> json) => _$ScanManifestFromJson(json);
}

/// OfflineScanIn — scan décidé sur place, envoyé à la synchronisation.
class OfflineScan {
  const OfflineScan({
    required this.clientScanId,
    required this.token,
    required this.scannedAt,
    required this.localResult,
    this.deviceId,
    this.gate,
  });

  final String clientScanId;
  final String token;
  final DateTime scannedAt;
  final ScanResult localResult;
  final String? deviceId;
  final String? gate;

  Map<String, Object?> toJson() => {
    'client_scan_id': clientScanId,
    'token': token,
    // AwareDatetime côté backend : toujours avec fuseau (Z)
    'scanned_at': scannedAt.toUtc().toIso8601String(),
    'local_result': localResult.wire,
    'device_id': ?deviceId,
    'gate': ?gate,
  };
}

// SyncItemOut
@freezed
abstract class SyncItem with _$SyncItem {
  const factory SyncItem({
    required String clientScanId,
    @JsonKey(unknownEnumValue: ScanResult.unknown) required ScanResult result,

    /// Accordé hors-ligne alors que le billet était déjà utilisé ailleurs.
    @Default(false) bool conflict,
    required String message,
  }) = _SyncItem;

  factory SyncItem.fromJson(Map<String, dynamic> json) => _$SyncItemFromJson(json);
}

// SyncOut
@freezed
abstract class SyncReport with _$SyncReport {
  const factory SyncReport({
    @Default(0) int processed,
    @Default(0) int granted,
    @Default(0) int conflicts,
    @Default(0) int alreadySynced,
    @Default(<SyncItem>[]) List<SyncItem> items,
  }) = _SyncReport;

  factory SyncReport.fromJson(Map<String, dynamic> json) => _$SyncReportFromJson(json);
}

// TicketTypeEntryStats
@freezed
abstract class TicketTypeEntryStats with _$TicketTypeEntryStats {
  const factory TicketTypeEntryStats({
    required String ticketTypeName,
    @Default(0) int sold,
    @Default(0) int entered,
  }) = _TicketTypeEntryStats;

  factory TicketTypeEntryStats.fromJson(Map<String, dynamic> json) => _$TicketTypeEntryStatsFromJson(json);
}

// RecentScanOut
@freezed
abstract class RecentScan with _$RecentScan {
  const factory RecentScan({
    @JsonKey(unknownEnumValue: ScanResult.unknown) required ScanResult result,
    String? code,
    String? ticketTypeName,
    required String controllerName,
    String? gate,
    required DateTime scannedAt,
    @Default(false) bool isOffline,
    @Default(false) bool isConflict,
  }) = _RecentScan;

  factory RecentScan.fromJson(Map<String, dynamic> json) => _$RecentScanFromJson(json);
}

// ScanStatsOut
@freezed
abstract class ScanStats with _$ScanStats {
  const factory ScanStats({
    required String eventId,
    @Default(0) int sold,
    @Default(0) int entered,
    @Default(0) int remaining,
    @Default(0) int refusedScans,
    @Default(0) int conflicts,
    @Default(<TicketTypeEntryStats>[]) List<TicketTypeEntryStats> byTicketType,
    @Default(<RecentScan>[]) List<RecentScan> recent,
  }) = _ScanStats;

  factory ScanStats.fromJson(Map<String, dynamic> json) => _$ScanStatsFromJson(json);
}