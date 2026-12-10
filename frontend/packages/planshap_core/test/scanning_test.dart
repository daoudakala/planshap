import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

const _ticketId = '0b9a1c2d-3e4f-4a5b-8c6d-7e8f90a1b2c3';
const _eventId = '11111111-2222-4333-8444-555555555555';

List<int> _uuidBytes(String uuid) {
  final hex = uuid.replaceAll('-', '');
  return [for (var i = 0; i < 32; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)];
}

String _b64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// Signe un jeton comme ticketing/qr.py.
Future<(String token, String publicKey)> _signedToken({String eventId = _eventId, int version = 1}) async {
  final ed25519 = Ed25519();
  final keyPair = await ed25519.newKeyPair();
  final payload = Uint8List.fromList([..._uuidBytes(_ticketId), ..._uuidBytes(eventId), version]);
  final signature = await ed25519.sign(payload, keyPair: keyPair);
  final publicKey = await keyPair.extractPublicKey();
  return ('PS1.${_b64Url(payload)}.${_b64Url(signature.bytes)}', base64.encode(publicKey.bytes));
}

ManifestTicket _ticket({TicketStatus status = TicketStatus.valid, int v = 1}) => ManifestTicket(
  id: _ticketId,
  v: v,
  code: 'PSH-2026-TEST01',
  status: status,
  ticketTypeName: 'Standard',
);

void main() {
  group('QrVerifier', () {
    test('jeton authentique : ids et version lus', () async {
      final (token, publicKey) = await _signedToken(version: 2);
      final payload = await QrVerifier(publicKey).verify(token);
      expect(payload, isNotNull);
      expect(payload!.ticketId, _ticketId);
      expect(payload.eventId, _eventId);
      expect(payload.version, 2);
    });

    test('signature d\'une autre clé : refusé', () async {
      final (token, _) = await _signedToken();
      final (_, otherKey) = await _signedToken();
      expect(await QrVerifier(otherKey).verify(token), isNull);
    });

    test('jeton altéré ou mal formé : refusé', () async {
      final (token, publicKey) = await _signedToken();
      final verifier = QrVerifier(publicKey);
      final parts = token.split('.');
      final tampered = '${parts[0]}.${_b64Url(List.filled(33, 7))}.${parts[2]}';
      expect(await verifier.verify(tampered), isNull);
      expect(await verifier.verify('PSH-2026-TEST01'), isNull);
      expect(await verifier.verify('PS2.${parts[1]}.${parts[2]}'), isNull);
      expect(await verifier.verify('PS1.%%%.@@@'), isNull);
    });
  });

  group('decideOffline', () {
    final opens = DateTime.utc(2026, 12, 20, 14);
    final closes = DateTime.utc(2026, 12, 21, 2);
    final during = DateTime.utc(2026, 12, 20, 20);
    const payload = QrPayload(ticketId: _ticketId, eventId: _eventId, version: 1);

    ScanResult decide({
      QrPayload? qr = payload,
      ManifestTicket? ticket,
      bool usedLocally = false,
      DateTime? now,
      bool noTicket = false,
    }) => decideOffline(
      payload: qr,
      eventId: _eventId,
      ticket: noTicket ? null : (ticket ?? _ticket()),
      usedLocally: usedLocally,
      now: now ?? during,
      opensAt: opens,
      closesAt: closes,
    );

    test('cas nominal', () => expect(decide(), ScanResult.granted));
    test('QR invalide', () => expect(decide(qr: null), ScanResult.invalid));
    test('autre événement', () {
      expect(
        decide(qr: const QrPayload(ticketId: _ticketId, eventId: 'autre', version: 1)),
        ScanResult.wrongEvent,
      );
    });
    test('absent du manifeste', () => expect(decide(noTicket: true), ScanResult.invalid));
    test('QR obsolète', () => expect(decide(ticket: _ticket(v: 2)), ScanResult.invalid));
    test('annulé / remboursé / déjà utilisé', () {
      expect(decide(ticket: _ticket(status: TicketStatus.cancelled)), ScanResult.cancelled);
      expect(decide(ticket: _ticket(status: TicketStatus.refunded)), ScanResult.refunded);
      expect(decide(ticket: _ticket(status: TicketStatus.used)), ScanResult.alreadyUsed);
      expect(decide(usedLocally: true), ScanResult.alreadyUsed);
    });
    test('fenêtre de contrôle', () {
      expect(decide(now: DateTime.utc(2026, 12, 20, 13)), ScanResult.eventNotStarted);
      expect(decide(now: DateTime.utc(2026, 12, 21, 3)), ScanResult.eventEnded);
    });
  });

  test('OfflineScan.toJson : date avec fuseau, champs facultatifs omis', () {
    final json = OfflineScan(
      clientScanId: 'scan-0001',
      token: 'PS1.x.y',
      scannedAt: DateTime.utc(2026, 12, 20, 20, 15),
      localResult: ScanResult.granted,
    ).toJson();
    expect(json, {
      'client_scan_id': 'scan-0001',
      'token': 'PS1.x.y',
      'scanned_at': '2026-12-20T20:15:00.000Z',
      'local_result': 'granted',
    });
  });

  test('ScanOutcome : lit ScanOut (déjà utilisé)', () {
    final outcome = ScanOutcome.fromJson({
      'result': 'already_used',
      'granted': false,
      'message': 'Déjà utilisé à 20h12',
      'ticket': {'code': 'PSH-1', 'ticket_type_name': 'VIP', 'attendee_name': null, 'buyer_name': 'Awa'},
      'first_used_at': '2026-12-20T20:12:00Z',
      'first_used_by': 'Yao',
      'first_used_gate': 'Porte A',
      'scanned_at': '2026-12-20T20:30:00Z',
    });
    expect(outcome.result, ScanResult.alreadyUsed);
    expect(outcome.ticket?.ticketTypeName, 'VIP');
    expect(outcome.firstUsedGate, 'Porte A');
  });
}