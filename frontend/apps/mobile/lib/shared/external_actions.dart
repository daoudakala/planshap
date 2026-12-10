import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------------------------------------------------------------------------
// Construction des liens (fonctions pures, testées)
// ---------------------------------------------------------------------------

String _digits(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');

/// Numéro international sans « + » (225XXXXXXXXXX). Un numéro local à 10 chiffres
/// commençant par 0 reçoit l'indicatif ivoirien.
String internationalDigits(String phone) {
  final digits = _digits(phone);
  if (digits.length == 10 && digits.startsWith('0')) return '225$digits';
  return digits;
}

Uri phoneUri(String phone) => Uri(scheme: 'tel', path: '+${internationalDigits(phone)}');

Uri whatsappUri(String phone, {String? message}) =>
    Uri.https('wa.me', '/${internationalDigits(phone)}', message == null ? null : {'text': message});

/// Site web saisi par un gestionnaire : « https:// » ajouté s'il manque.
Uri? websiteUri(String website) {
  final value = website.trim();
  if (value.isEmpty) return null;
  final withScheme = value.contains('://') ? value : 'https://$value';
  final uri = Uri.tryParse(withScheme);
  return (uri == null || uri.host.isEmpty) ? null : uri;
}

/// Itinéraire : Plans sur iOS, Google Maps ailleurs (application si installée, sinon navigateur).
Uri directionsUri(Coordinates to, {required TargetPlatform platform, String? label}) {
  final destination = '${to.latitude},${to.longitude}';
  if (platform == TargetPlatform.iOS) {
    return Uri.https('maps.apple.com', '/', {'daddr': destination, 'q': ?label});
  }
  return Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination});
}

// ---------------------------------------------------------------------------
// Service (seul point d'accès à url_launcher et share_plus)
// ---------------------------------------------------------------------------

/// Actions qui quittent l'application. Chaque méthode renvoie `false` si rien n'a pu
/// être ouvert : l'écran affiche alors un message.
class ExternalActions {
  const ExternalActions();

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }

  Future<bool> call(String phone) => _open(phoneUri(phone));

  Future<bool> whatsapp(String phone, {String? message}) => _open(whatsappUri(phone, message: message));

  Future<bool> website(String website) async {
    final uri = websiteUri(website);
    return uri == null ? false : _open(uri);
  }

  Future<bool> directions(Coordinates to, {String? label}) =>
      _open(directionsUri(to, platform: defaultTargetPlatform, label: label));

  /// Partage le lien public renvoyé par le backend (`share_url`).
  Future<void> share({required String url, String? title}) async {
    try {
      await SharePlus.instance.share(ShareParams(text: title == null ? url : '$title\n$url'));
    } on Object {
      // Feuille de partage indisponible : rien à faire.
    }
  }
}

final externalActionsProvider = Provider<ExternalActions>((ref) => const ExternalActions());
