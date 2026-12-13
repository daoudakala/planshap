import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'unsaved_changes.dart';

bool _installed = false;

/// Fermeture de l'onglet ou F5 avec des modifications non enregistrées : alerte du navigateur
/// (texte imposé par le navigateur). Seul autre accès à package:web avec csv_download.dart.
void installLeaveWarning() {
  if (_installed) return;
  _installed = true;
  web.window.addEventListener(
    'beforeunload',
    ((web.Event event) {
      if (UnsavedChanges.hasChanges) event.preventDefault();
    }).toJS,
  );
}