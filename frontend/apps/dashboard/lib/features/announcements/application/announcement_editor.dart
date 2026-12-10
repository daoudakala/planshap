import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

// ---------------------------------------------------------------------------
// Filtres de la liste, lus depuis l'URL (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// /announcements?space=…&status=…&page=… → critères du provider (page 1 par défaut).
MyAnnouncementsQuery announcementsQueryFromUri(Uri uri) {
  final params = uri.queryParameters;
  final statusWire = params['status'];
  final status = AnnouncementStatus.values
      .where((s) => s != AnnouncementStatus.unknown && s.wire == statusWire)
      .firstOrNull;
  final page = int.tryParse(params['page'] ?? '') ?? 1;
  final space = params['space'];
  return (
    spaceId: (space == null || space.isEmpty) ? null : space,
    status: status,
    offset: (page < 1 ? 0 : page - 1) * myAnnouncementsPageSize,
  );
}

/// Numéro de page (1, 2…) d'un critère.
int pageOf(MyAnnouncementsQuery query) => query.offset ~/ myAnnouncementsPageSize + 1;

// ---------------------------------------------------------------------------
// Dates et heures d'Abidjan (UTC) saisies séparément (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// Nouveau jour, même heure (UTC = heure d'Abidjan).
DateTime withDate(DateTime current, DateTime day) {
  final time = current.toUtc();
  return DateTime.utc(day.year, day.month, day.day, time.hour, time.minute);
}

/// Même jour, nouvelle heure.
DateTime withTime(DateTime current, int hour, int minute) {
  final date = current.toUtc();
  return DateTime.utc(date.year, date.month, date.day, hour, minute);
}

/// Créneau proposé pour une nouvelle annonce : demain 18 h → 23 h.
({DateTime start, DateTime end}) defaultAnnouncementPeriod(DateTime now) {
  final today = now.toUtc();
  final start = DateTime.utc(today.year, today.month, today.day + 1, 18);
  return (start: start, end: start.add(const Duration(hours: 5)));
}

// ---------------------------------------------------------------------------
// Enregistrement, publication, retrait (seule écriture des annonces côté dashboard)
// ---------------------------------------------------------------------------

class AnnouncementEditorState {
  const AnnouncementEditorState({this.busy = false, this.error, this.fieldErrors = const {}, this.missing = const []});

  final bool busy;
  final ApiException? error;
  final Map<String, String> fieldErrors;

  /// Conditions manquantes pour publier (announcement_incomplete → details.missing).
  final List<String> missing;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

class AnnouncementEditorController extends Notifier<AnnouncementEditorState> {
  @override
  AnnouncementEditorState build() => const AnnouncementEditorState();

  BusinessAnnouncementsRepository get _repository => ref.read(businessAnnouncementsRepositoryProvider);

  void _refresh(AnnouncementBusiness announcement) {
    ref.invalidate(myAnnouncementsProvider);
    ref.invalidate(myAnnouncementProvider(announcement.id));
  }

  Future<AnnouncementBusiness?> _run(Future<AnnouncementBusiness> Function() action) async {
    if (state.busy) return null;
    state = const AnnouncementEditorState(busy: true);
    try {
      final result = await action();
      _refresh(result);
      if (ref.mounted) state = const AnnouncementEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) {
        final details = error.details;
        final missing = (error.code == 'announcement_incomplete' && details is Map && details['missing'] is List)
            ? [for (final item in details['missing'] as List) item.toString()]
            : const <String>[];
        state = AnnouncementEditorState(error: error, fieldErrors: error.fieldErrors, missing: missing);
      }
      return null;
    }
  }

  /// Création (brouillon, ou publiée si `publish`).
  Future<AnnouncementBusiness?> create(AnnouncementInput input, {bool publish = false}) =>
      _run(() => _repository.create(input, publish: publish));

  Future<AnnouncementBusiness?> update(String id, AnnouncementInput input) => _run(() => _repository.update(id, input));

  /// Enregistre les modifications puis publie.
  Future<AnnouncementBusiness?> updateAndPublish(String id, AnnouncementInput input) => _run(() async {
    await _repository.update(id, input);
    return _repository.publish(id);
  });

  /// Actions rapides de la liste.
  Future<AnnouncementBusiness?> publish(String id) => _run(() => _repository.publish(id));

  Future<AnnouncementBusiness?> withdraw(String id) => _run(() => _repository.withdraw(id));

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = AnnouncementEditorState(
      error: state.error,
      fieldErrors: {...state.fieldErrors}..remove(field),
      missing: state.missing,
    );
  }

  void clearError() => state = const AnnouncementEditorState();
}

final announcementEditorProvider = NotifierProvider.autoDispose<AnnouncementEditorController, AnnouncementEditorState>(
  AnnouncementEditorController.new,
);
