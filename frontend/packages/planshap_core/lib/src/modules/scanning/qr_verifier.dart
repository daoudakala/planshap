import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../ticketing/models.dart';
import 'models.dart';

/// Contenu d'un jeton QR authentique (ticketing/qr.py).
class QrPayload {
  const QrPayload({required this.ticketId, required this.eventId, required this.version});

  final String ticketId;
  final String eventId;
  final int version;
}

/// Vérification hors-ligne des jetons `PS1.<données base64url>.<signature base64url>`.
/// données (33 octets) = id billet (16) + id événement (16) + version (1) ; signature Ed25519 (64).
class QrVerifier {
  QrVerifier(String publicKeyBase64)
    : _publicKey = SimplePublicKey(base64.decode(publicKeyBase64), type: KeyPairType.ed25519);

  static const prefix = 'PS1';
  static const payloadSize = 33;
  static const signatureSize = 64;

  final SimplePublicKey _publicKey;
  final _ed25519 = Ed25519();

  /// null si le jeton est mal formé ou si la signature est fausse.
  Future<QrPayload?> verify(String token) async {
    final parts = token.trim().split('.');
    if (parts.length != 3 || parts[0] != prefix) return null;

    final Uint8List payload;
    final Uint8List signature;
    try {
      payload = _b64UrlDecode(parts[1]);
      signature = _b64UrlDecode(parts[2]);
    } on FormatException {
      return null;
    }
    if (payload.length != payloadSize || signature.length != signatureSize) return null;

    final authentic = await _ed25519.verify(payload, signature: Signature(signature, publicKey: _publicKey));
    if (!authentic) return null;

    return QrPayload(
      ticketId: uuidFromBytes(payload.sublist(0, 16)),
      eventId: uuidFromBytes(payload.sublist(16, 32)),
      version: payload[32],
    );
  }

  static Uint8List _b64UrlDecode(String text) =>
      base64Url.decode(text.padRight(text.length + (-text.length % 4), '='));
}

/// 16 octets → « xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx » (minuscules, comme str(uuid) en Python).
String uuidFromBytes(List<int> bytes) {
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Décision prise sur l'appareil, sans réseau (même logique que le serveur).
/// [usedLocally] : billet déjà accepté sur cet appareil depuis le téléchargement du manifeste.
ScanResult decideOffline({
  required QrPayload? payload,
  required String eventId,
  required ManifestTicket? ticket,
  required bool usedLocally,
  required DateTime now,
  required DateTime opensAt,
  required DateTime closesAt,
}) {
  if (payload == null) return ScanResult.invalid;
  if (payload.eventId != eventId) return ScanResult.wrongEvent;
  if (ticket == null || ticket.v != payload.version) return ScanResult.invalid;
  switch (ticket.status) {
    case TicketStatus.cancelled:
      return ScanResult.cancelled;
    case TicketStatus.refunded:
      return ScanResult.refunded;
    case TicketStatus.used:
      return ScanResult.alreadyUsed;
    case TicketStatus.valid:
      break;
    case TicketStatus.expired || TicketStatus.unknown:
      return ScanResult.invalid;
  }
  if (usedLocally) return ScanResult.alreadyUsed;
  if (now.isBefore(opensAt)) return ScanResult.eventNotStarted;
  if (now.isAfter(closesAt)) return ScanResult.eventEnded;
  return ScanResult.granted;
}