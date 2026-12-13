import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Téléchargement d'un fichier CSV par le navigateur (seul accès à package:web pour les fichiers).
///
/// UTF-8 précédé d'un BOM : Excel reconnaît alors les accents à l'ouverture.
void downloadCsv(String fileName, String content) {
  final bytes = utf8.encode('﻿$content');
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'text/csv;charset=utf-8'));
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}