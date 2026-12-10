import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

// ---------------------------------------------------------------------------
// Coordonnées GPS saisies à la main ou collées depuis Google Maps (fonctions pures, testées)
// ---------------------------------------------------------------------------

final _patterns = [
  // Lieu précis d'une fiche Google Maps : …!3d5.3364!4d-4.0267
  RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)'),
  // Centre de la carte : …/@5.3364,-4.0267,17z
  RegExp(r'@(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)'),
  // Paramètres : ?q=5.3364,-4.0267 · ?query= · ?ll= · ?destination=
  RegExp(r'[?&](?:q|query|ll|destination)=(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)'),
  // Texte seul : « 5.3364, -4.0267 »
  RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*[,;\s]\s*(-?\d+(?:\.\d+)?)\s*$'),
];

/// Coordonnées depuis un lien Google Maps ou « latitude, longitude » ; null si introuvables
/// ou hors limites. Les liens courts (maps.app.goo.gl) ne contiennent pas les coordonnées.
Coordinates? parseCoordinates(String input) {
  final text = Uri.decodeFull(input.trim());
  if (text.isEmpty) return null;
  for (final pattern in _patterns) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final latitude = double.tryParse(match.group(1)!);
    final longitude = double.tryParse(match.group(2)!);
    if (latitude == null || longitude == null) continue;
    if (latitude.abs() > 90 || longitude.abs() > 180) return null;
    return Coordinates(latitude: latitude, longitude: longitude);
  }
  return null;
}

/// Coordonnées depuis les deux champs ; null si l'un est vide ou invalide.
Coordinates? coordinatesFromFields(String latitude, String longitude) {
  final lat = double.tryParse(latitude.trim().replaceAll(',', '.'));
  final lng = double.tryParse(longitude.trim().replaceAll(',', '.'));
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) return null;
  return Coordinates(latitude: lat, longitude: lng);
}

// ---------------------------------------------------------------------------
// Horaires de la semaine (immuable, fonctions pures, testées)
// ---------------------------------------------------------------------------

/// « 08:00:00 » ↔ minutes depuis minuit.
String clockValue(int minutes) {
  final h = (minutes ~/ 60) % 24;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:00';
}

/// Horaires en cours d'édition : créneaux par jour (0 = lundi … 6 = dimanche).
/// 24h/24 = un créneau dont l'ouverture égale la fermeture (convention du backend).
class WeekHours {
  WeekHours._(this._days);

  factory WeekHours.fromSlots(List<OpeningSlot> slots) {
    final days = List.generate(7, (_) => <OpeningSlot>[]);
    for (final slot in slots) {
      if (slot.dayOfWeek >= 0 && slot.dayOfWeek < 7) days[slot.dayOfWeek].add(slot);
    }
    for (final day in days) {
      day.sort((a, b) => a.opensMinutes.compareTo(b.opensMinutes));
    }
    return WeekHours._(days);
  }

  /// Créneau proposé à l'ajout.
  static const defaultOpens = 8 * 60;
  static const defaultCloses = 22 * 60;

  final List<List<OpeningSlot>> _days;

  List<OpeningSlot> day(int dayOfWeek) => List.unmodifiable(_days[dayOfWeek]);

  bool isClosed(int dayOfWeek) => _days[dayOfWeek].isEmpty;

  bool isAllDay(int dayOfWeek) => _days[dayOfWeek].length == 1 && _days[dayOfWeek].first.isAllDay;

  WeekHours _with(int dayOfWeek, List<OpeningSlot> slots) =>
      WeekHours._([for (var d = 0; d < 7; d++) d == dayOfWeek ? slots : _days[d]]);

  WeekHours close(int dayOfWeek) => _with(dayOfWeek, const []);

  WeekHours allDay(int dayOfWeek) =>
      _with(dayOfWeek, [OpeningSlot(dayOfWeek: dayOfWeek, opensAt: clockValue(0), closesAt: clockValue(0))]);

  /// Ajoute un créneau (8 h – 22 h si le jour est fermé ou 24h/24).
  WeekHours addSlot(int dayOfWeek) {
    final current = isAllDay(dayOfWeek) ? <OpeningSlot>[] : _days[dayOfWeek];
    return _with(dayOfWeek, [
      ...current,
      OpeningSlot(dayOfWeek: dayOfWeek, opensAt: clockValue(defaultOpens), closesAt: clockValue(defaultCloses)),
    ]);
  }

  WeekHours updateSlot(int dayOfWeek, int index, {int? opens, int? closes}) {
    final slots = [..._days[dayOfWeek]];
    final slot = slots[index];
    slots[index] = slot.copyWith(
      opensAt: opens == null ? slot.opensAt : clockValue(opens),
      closesAt: closes == null ? slot.closesAt : clockValue(closes),
    );
    return _with(dayOfWeek, slots);
  }

  WeekHours removeSlot(int dayOfWeek, int index) => _with(dayOfWeek, [..._days[dayOfWeek]]..removeAt(index));

  /// « Appliquer à toute la semaine » : copie les créneaux d'un jour sur les 7 jours.
  WeekHours copyToAllDays(int fromDay) => WeekHours._([
    for (var d = 0; d < 7; d++) [for (final slot in _days[fromDay]) slot.copyWith(dayOfWeek: d)],
  ]);

  List<OpeningSlot> toSlots() => [for (final day in _days) ...day];
}

// ---------------------------------------------------------------------------
// Enregistrement et soumission (seule écriture des fiches côté dashboard)
// ---------------------------------------------------------------------------

class SpaceEditorState {
  const SpaceEditorState({this.busy = false, this.error, this.fieldErrors = const {}, this.missing = const []});

  final bool busy;
  final ApiException? error;

  /// Erreurs du serveur par champ (name, category_id, phone…).
  final Map<String, String> fieldErrors;

  /// Champs manquants pour publier (space_incomplete → details.missing).
  final List<String> missing;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

class SpaceEditorController extends Notifier<SpaceEditorState> {
  @override
  SpaceEditorState build() => const SpaceEditorState();

  BusinessSpacesRepository get _repository => ref.read(businessSpacesRepositoryProvider);

  void _refresh(SpaceBusiness space) {
    ref.invalidate(mySpacesProvider);
    ref.invalidate(mySpaceProvider(space.id));
  }

  Future<T?> _run<T>(Future<T> Function() action) async {
    if (state.busy) return null;
    state = const SpaceEditorState(busy: true);
    try {
      final result = await action();
      if (ref.mounted) state = const SpaceEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) {
        final details = error.details;
        final missing = (error.code == 'space_incomplete' && details is Map && details['missing'] is List)
            ? [for (final item in details['missing'] as List) item.toString()]
            : const <String>[];
        state = SpaceEditorState(error: error, fieldErrors: error.fieldErrors, missing: missing);
      }
      return null;
    }
  }

  /// Crée (id null) ou met à jour la fiche ; null en cas d'erreur (état mis à jour).
  Future<SpaceBusiness?> save({String? id, required SpaceInput input}) => _run(() async {
    final space = id == null ? await _repository.create(input) : await _repository.update(id, input);
    _refresh(space);
    return space;
  });

  /// Enregistre d'abord les modifications, puis soumet la fiche à validation.
  Future<SpaceBusiness?> saveAndSubmit({required String id, required SpaceInput input}) => _run(() async {
    await _repository.update(id, input);
    final space = await _repository.submit(id);
    _refresh(space);
    return space;
  });

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = SpaceEditorState(
      error: state.error,
      fieldErrors: {...state.fieldErrors}..remove(field),
      missing: state.missing,
    );
  }
}

final spaceEditorProvider = NotifierProvider.autoDispose<SpaceEditorController, SpaceEditorState>(
  SpaceEditorController.new,
);
