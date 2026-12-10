// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScannableEvent _$ScannableEventFromJson(Map<String, dynamic> json) =>
    _ScannableEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      coverUrl: json['cover_url'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      venueName: json['venue_name'] as String,
      organizerName: json['organizer_name'] as String,
      myRole: $enumDecodeNullable(
        _$OrganizerMemberRoleEnumMap,
        json['my_role'],
        unknownValue: OrganizerMemberRole.unknown,
      ),
      ticketsSold: (json['tickets_sold'] as num?)?.toInt() ?? 0,
      entered: (json['entered'] as num?)?.toInt() ?? 0,
      scanOpen: json['scan_open'] as bool? ?? false,
      scanOpensAt: DateTime.parse(json['scan_opens_at'] as String),
      scanClosesAt: DateTime.parse(json['scan_closes_at'] as String),
    );

Map<String, dynamic> _$ScannableEventToJson(_ScannableEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'cover_url': instance.coverUrl,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'venue_name': instance.venueName,
      'organizer_name': instance.organizerName,
      'my_role': _$OrganizerMemberRoleEnumMap[instance.myRole],
      'tickets_sold': instance.ticketsSold,
      'entered': instance.entered,
      'scan_open': instance.scanOpen,
      'scan_opens_at': instance.scanOpensAt.toIso8601String(),
      'scan_closes_at': instance.scanClosesAt.toIso8601String(),
    };

const _$OrganizerMemberRoleEnumMap = {
  OrganizerMemberRole.owner: 'owner',
  OrganizerMemberRole.manager: 'manager',
  OrganizerMemberRole.controller: 'controller',
  OrganizerMemberRole.unknown: 'unknown',
};

_ScannedTicket _$ScannedTicketFromJson(Map<String, dynamic> json) =>
    _ScannedTicket(
      code: json['code'] as String,
      ticketTypeName: json['ticket_type_name'] as String,
      attendeeName: json['attendee_name'] as String?,
      buyerName: json['buyer_name'] as String,
    );

Map<String, dynamic> _$ScannedTicketToJson(_ScannedTicket instance) =>
    <String, dynamic>{
      'code': instance.code,
      'ticket_type_name': instance.ticketTypeName,
      'attendee_name': instance.attendeeName,
      'buyer_name': instance.buyerName,
    };

_ScanOutcome _$ScanOutcomeFromJson(Map<String, dynamic> json) => _ScanOutcome(
  result: $enumDecode(
    _$ScanResultEnumMap,
    json['result'],
    unknownValue: ScanResult.unknown,
  ),
  granted: json['granted'] as bool,
  message: json['message'] as String,
  ticket: json['ticket'] == null
      ? null
      : ScannedTicket.fromJson(json['ticket'] as Map<String, dynamic>),
  firstUsedAt: json['first_used_at'] == null
      ? null
      : DateTime.parse(json['first_used_at'] as String),
  firstUsedBy: json['first_used_by'] as String?,
  firstUsedGate: json['first_used_gate'] as String?,
  scannedAt: DateTime.parse(json['scanned_at'] as String),
);

Map<String, dynamic> _$ScanOutcomeToJson(_ScanOutcome instance) =>
    <String, dynamic>{
      'result': _$ScanResultEnumMap[instance.result]!,
      'granted': instance.granted,
      'message': instance.message,
      'ticket': instance.ticket?.toJson(),
      'first_used_at': instance.firstUsedAt?.toIso8601String(),
      'first_used_by': instance.firstUsedBy,
      'first_used_gate': instance.firstUsedGate,
      'scanned_at': instance.scannedAt.toIso8601String(),
    };

const _$ScanResultEnumMap = {
  ScanResult.granted: 'granted',
  ScanResult.alreadyUsed: 'already_used',
  ScanResult.invalid: 'invalid',
  ScanResult.wrongEvent: 'wrong_event',
  ScanResult.cancelled: 'cancelled',
  ScanResult.refunded: 'refunded',
  ScanResult.eventNotStarted: 'event_not_started',
  ScanResult.eventEnded: 'event_ended',
  ScanResult.unknown: 'unknown',
};

_ManifestTicket _$ManifestTicketFromJson(Map<String, dynamic> json) =>
    _ManifestTicket(
      id: json['id'] as String,
      v: (json['v'] as num).toInt(),
      code: json['code'] as String,
      status: $enumDecode(
        _$TicketStatusEnumMap,
        json['status'],
        unknownValue: TicketStatus.unknown,
      ),
      ticketTypeName: json['ticket_type_name'] as String,
      attendeeName: json['attendee_name'] as String?,
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
    );

Map<String, dynamic> _$ManifestTicketToJson(_ManifestTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'v': instance.v,
      'code': instance.code,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'ticket_type_name': instance.ticketTypeName,
      'attendee_name': instance.attendeeName,
      'used_at': instance.usedAt?.toIso8601String(),
    };

const _$TicketStatusEnumMap = {
  TicketStatus.valid: 'valid',
  TicketStatus.used: 'used',
  TicketStatus.cancelled: 'cancelled',
  TicketStatus.refunded: 'refunded',
  TicketStatus.expired: 'expired',
  TicketStatus.unknown: 'unknown',
};

_ScanManifest _$ScanManifestFromJson(Map<String, dynamic> json) =>
    _ScanManifest(
      eventId: json['event_id'] as String,
      eventTitle: json['event_title'] as String,
      generatedAt: DateTime.parse(json['generated_at'] as String),
      publicKey: json['public_key'] as String,
      scanOpensAt: DateTime.parse(json['scan_opens_at'] as String),
      scanClosesAt: DateTime.parse(json['scan_closes_at'] as String),
      tickets:
          (json['tickets'] as List<dynamic>?)
              ?.map((e) => ManifestTicket.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ManifestTicket>[],
    );

Map<String, dynamic> _$ScanManifestToJson(_ScanManifest instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'event_title': instance.eventTitle,
      'generated_at': instance.generatedAt.toIso8601String(),
      'public_key': instance.publicKey,
      'scan_opens_at': instance.scanOpensAt.toIso8601String(),
      'scan_closes_at': instance.scanClosesAt.toIso8601String(),
      'tickets': instance.tickets.map((e) => e.toJson()).toList(),
    };

_SyncItem _$SyncItemFromJson(Map<String, dynamic> json) => _SyncItem(
  clientScanId: json['client_scan_id'] as String,
  result: $enumDecode(
    _$ScanResultEnumMap,
    json['result'],
    unknownValue: ScanResult.unknown,
  ),
  conflict: json['conflict'] as bool? ?? false,
  message: json['message'] as String,
);

Map<String, dynamic> _$SyncItemToJson(_SyncItem instance) => <String, dynamic>{
  'client_scan_id': instance.clientScanId,
  'result': _$ScanResultEnumMap[instance.result]!,
  'conflict': instance.conflict,
  'message': instance.message,
};

_SyncReport _$SyncReportFromJson(Map<String, dynamic> json) => _SyncReport(
  processed: (json['processed'] as num?)?.toInt() ?? 0,
  granted: (json['granted'] as num?)?.toInt() ?? 0,
  conflicts: (json['conflicts'] as num?)?.toInt() ?? 0,
  alreadySynced: (json['already_synced'] as num?)?.toInt() ?? 0,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SyncItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SyncItem>[],
);

Map<String, dynamic> _$SyncReportToJson(_SyncReport instance) =>
    <String, dynamic>{
      'processed': instance.processed,
      'granted': instance.granted,
      'conflicts': instance.conflicts,
      'already_synced': instance.alreadySynced,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };

_TicketTypeEntryStats _$TicketTypeEntryStatsFromJson(
  Map<String, dynamic> json,
) => _TicketTypeEntryStats(
  ticketTypeName: json['ticket_type_name'] as String,
  sold: (json['sold'] as num?)?.toInt() ?? 0,
  entered: (json['entered'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TicketTypeEntryStatsToJson(
  _TicketTypeEntryStats instance,
) => <String, dynamic>{
  'ticket_type_name': instance.ticketTypeName,
  'sold': instance.sold,
  'entered': instance.entered,
};

_RecentScan _$RecentScanFromJson(Map<String, dynamic> json) => _RecentScan(
  result: $enumDecode(
    _$ScanResultEnumMap,
    json['result'],
    unknownValue: ScanResult.unknown,
  ),
  code: json['code'] as String?,
  ticketTypeName: json['ticket_type_name'] as String?,
  controllerName: json['controller_name'] as String,
  gate: json['gate'] as String?,
  scannedAt: DateTime.parse(json['scanned_at'] as String),
  isOffline: json['is_offline'] as bool? ?? false,
  isConflict: json['is_conflict'] as bool? ?? false,
);

Map<String, dynamic> _$RecentScanToJson(_RecentScan instance) =>
    <String, dynamic>{
      'result': _$ScanResultEnumMap[instance.result]!,
      'code': instance.code,
      'ticket_type_name': instance.ticketTypeName,
      'controller_name': instance.controllerName,
      'gate': instance.gate,
      'scanned_at': instance.scannedAt.toIso8601String(),
      'is_offline': instance.isOffline,
      'is_conflict': instance.isConflict,
    };

_ScanStats _$ScanStatsFromJson(Map<String, dynamic> json) => _ScanStats(
  eventId: json['event_id'] as String,
  sold: (json['sold'] as num?)?.toInt() ?? 0,
  entered: (json['entered'] as num?)?.toInt() ?? 0,
  remaining: (json['remaining'] as num?)?.toInt() ?? 0,
  refusedScans: (json['refused_scans'] as num?)?.toInt() ?? 0,
  conflicts: (json['conflicts'] as num?)?.toInt() ?? 0,
  byTicketType:
      (json['by_ticket_type'] as List<dynamic>?)
          ?.map((e) => TicketTypeEntryStats.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TicketTypeEntryStats>[],
  recent:
      (json['recent'] as List<dynamic>?)
          ?.map((e) => RecentScan.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <RecentScan>[],
);

Map<String, dynamic> _$ScanStatsToJson(_ScanStats instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'sold': instance.sold,
      'entered': instance.entered,
      'remaining': instance.remaining,
      'refused_scans': instance.refusedScans,
      'conflicts': instance.conflicts,
      'by_ticket_type': instance.byTicketType.map((e) => e.toJson()).toList(),
      'recent': instance.recent.map((e) => e.toJson()).toList(),
    };
