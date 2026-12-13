import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Modifications non enregistrées du formulaire ouvert (un seul formulaire d'édition à la fois).
///
/// Le formulaire s'enregistre à l'ouverture (`register`) avec une fonction qui dit s'il a été modifié,
/// et se retire à la fermeture (`unregister`). La navigation (`onExit` des routes d'édition) et la
/// fermeture de l'onglet (`leave_warning.dart`) le consultent.
abstract final class UnsavedChanges {
  static Object? _owner;
  static bool Function()? _isDirty;

  static void register(Object owner, bool Function() isDirty) {
    _owner = owner;
    _isDirty = isDirty;
  }

  /// Sans effet si un autre formulaire s'est enregistré entre-temps.
  static void unregister(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _isDirty = null;
  }

  static bool get hasChanges {
    final isDirty = _isDirty;
    if (isDirty == null) return false;
    try {
      return isDirty();
    } on Object {
      return false;
    }
  }

  /// Quitter sans enregistrer : plus rien à signaler jusqu'au prochain formulaire.
  static void discard() {
    _owner = null;
    _isDirty = null;
  }
}

/// Suivi d'un formulaire : empreinte de la saisie au dernier enregistrement (ou au chargement)
/// comparée à l'empreinte actuelle. Si l'empreinte ne peut pas être calculée (champs obligatoires
/// encore vides d'une création), toute saisie compte comme une modification.
class ChangeTracker {
  ChangeTracker(this._fingerprint);

  final String Function() _fingerprint;
  String? _baseline;
  bool _touched = false;

  String? _safe() {
    try {
      return _fingerprint();
    } on Object {
      return null;
    }
  }

  /// Référence = saisie actuelle (après chargement ou enregistrement réussi).
  void reset() {
    _baseline = _safe();
    _touched = false;
  }

  /// Saisie dans le formulaire (`Form.onChanged`).
  void touch() => _touched = true;

  bool get isDirty {
    final now = _safe();
    final baseline = _baseline;
    if (now == null || baseline == null) return _touched;
    return now != baseline;
  }
}

/// `onExit` des routes d'édition : demande confirmation s'il reste des modifications.
Future<bool> confirmLeaveIfUnsaved(BuildContext context, GoRouterState state) async {
  if (!UnsavedChanges.hasChanges) return true;
  final leave =
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Quitter sans enregistrer ?'),
          content: const SizedBox(width: 420, child: Text('Vos modifications de ce formulaire seront perdues.')),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Rester')),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Quitter')),
          ],
        ),
      ) ??
      false;
  if (leave) UnsavedChanges.discard();
  return leave;
}