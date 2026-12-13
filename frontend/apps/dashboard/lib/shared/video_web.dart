import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// Vidéo dans le navigateur (seul accès à package:web pour les vidéos, avec csv_download.dart
// et leave_warning.dart).

/// Durée (secondes) lue par le navigateur dans les métadonnées du fichier ; null si le navigateur
/// ne sait pas le lire (codec non pris en charge, fichier abîmé) ou ne répond pas.
Future<double?> probeVideoDuration(Uint8List bytes) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'video/mp4'));
  final url = web.URL.createObjectURL(blob);
  final video = web.HTMLVideoElement()
    ..preload = 'metadata'
    ..muted = true;
  final completer = Completer<double?>();
  video.onloadedmetadata = ((web.Event _) {
    if (!completer.isCompleted) completer.complete(video.duration.toDouble());
  }).toJS;
  video.onerror = ((web.Event _) {
    if (!completer.isCompleted) completer.complete(null);
  }).toJS;
  video.src = url;
  try {
    return await completer.future.timeout(const Duration(seconds: 20), onTimeout: () => null);
  } finally {
    video.removeAttribute('src');
    web.URL.revokeObjectURL(url);
  }
}

/// Ouvre une adresse dans un nouvel onglet (lecture de la vidéo envoyée).
void openInNewTab(String url) => web.window.open(url, '_blank', 'noopener');
