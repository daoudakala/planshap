import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_dashboard/shared/unsaved_changes.dart';

void main() {
  group('ChangeTracker', () {
    test('fiche chargée : modifiée seulement si la saisie diffère', () {
      var value = 'Maquis';
      final tracker = ChangeTracker(() => value)..reset();
      expect(tracker.isDirty, isFalse);
      value = 'Maquis du coin';
      expect(tracker.isDirty, isTrue);
      value = 'Maquis';
      expect(tracker.isDirty, isFalse, reason: 'retour à la valeur enregistrée');
    });

    test('enregistrement réussi : nouvelle référence', () {
      var value = 'A';
      final tracker = ChangeTracker(() => value)..reset();
      value = 'B';
      tracker.reset();
      expect(tracker.isDirty, isFalse);
    });

    test('création incomplète (empreinte impossible) : toute saisie compte', () {
      String fingerprint() => throw StateError('catégorie manquante');
      final tracker = ChangeTracker(fingerprint)..reset();
      expect(tracker.isDirty, isFalse);
      tracker.touch();
      expect(tracker.isDirty, isTrue);
      tracker.reset();
      expect(tracker.isDirty, isFalse);
    });
  });

  group('UnsavedChanges', () {
    tearDown(UnsavedChanges.discard);

    test('formulaire ouvert puis fermé', () {
      final owner = Object();
      var dirty = true;
      UnsavedChanges.register(owner, () => dirty);
      expect(UnsavedChanges.hasChanges, isTrue);
      dirty = false;
      expect(UnsavedChanges.hasChanges, isFalse);
      dirty = true;
      UnsavedChanges.unregister(owner);
      expect(UnsavedChanges.hasChanges, isFalse);
    });

    test('un ancien formulaire ne retire pas le nouveau', () {
      final previous = Object();
      final current = Object();
      UnsavedChanges.register(previous, () => false);
      UnsavedChanges.register(current, () => true);
      UnsavedChanges.unregister(previous);
      expect(UnsavedChanges.hasChanges, isTrue);
    });

    test('quitter sans enregistrer : plus rien à signaler', () {
      UnsavedChanges.register(Object(), () => true);
      UnsavedChanges.discard();
      expect(UnsavedChanges.hasChanges, isFalse);
    });
  });
}