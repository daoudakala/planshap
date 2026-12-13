import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../../shared/paged_list.dart';

// ---------------------------------------------------------------------------
// Filtres de la liste, lus depuis l'URL (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// /o/:orgId/events?status=…&page=… → critères du provider (page 1 par défaut).
MyEventsQuery eventsQueryFromUri(String organizerId, Uri uri) {
  final params = uri.queryParameters;
  final statusWire = params['status'];
  final status = EventStatus.values.where((s) => s != EventStatus.unknown && s.wire == statusWire).firstOrNull;
  return (organizerId: organizerId, status: status, offset: offsetOfPage(params['page'], myEventsPageSize));
}

/// Créneau proposé pour un nouvel événement : demain 20 h → 23 h (heure d'Abidjan).
({DateTime start, DateTime end}) defaultEventPeriod(DateTime now) {
  final today = now.toUtc();
  final start = DateTime.utc(today.year, today.month, today.day + 1, 20);
  return (start: start, end: start.add(const Duration(hours: 3)));
}

// ---------------------------------------------------------------------------
// Écritures (seul accès en écriture aux événements côté dashboard)
// ---------------------------------------------------------------------------

class EventEditorState {
  const EventEditorState({this.busy = false, this.error, this.fieldErrors = const {}, this.missing = const []});

  final bool busy;
  final ApiException? error;
  final Map<String, String> fieldErrors;

  /// Informations manquantes (`details.missing` du refus event_incomplete).
  final List<String> missing;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

class EventEditorController extends Notifier<EventEditorState> {
  @override
  EventEditorState build() => const EventEditorState();

  BusinessEventsRepository get _repository => ref.read(businessEventsRepositoryProvider);

  Future<EventBusiness?> _run(Future<EventBusiness> Function() action) async {
    if (state.busy) return null;
    state = const EventEditorState(busy: true);
    try {
      final result = await action();
      ref.invalidate(myEventsProvider);
      ref.invalidate(myEventProvider(result.id));
      if (ref.mounted) state = const EventEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) {
        final details = error.details;
        final missing = (error.code == 'event_incomplete' && details is Map && details['missing'] is List)
            ? [for (final item in details['missing'] as List) item.toString()]
            : const <String>[];
        state = EventEditorState(error: error, fieldErrors: error.fieldErrors, missing: missing);
      }
      return null;
    }
  }

  /// Création d'un brouillon.
  Future<EventBusiness?> create(String organizerId, EventInput input) =>
      _run(() => _repository.create(organizerId, input));

  Future<EventBusiness?> update(String id, EventInput input, {required EventInput original}) =>
      _run(() => _repository.update(id, input, original: original));

  /// Enregistre les modifications puis soumet à validation (fiche relue même si la soumission échoue).
  Future<EventBusiness?> updateAndSubmit(String id, EventInput input, {required EventInput original}) =>
      _run(() async {
        await _repository.update(id, input, original: original);
        ref.invalidate(myEventProvider(id));
        return _repository.submit(id);
      });

  /// Propriétaire seulement : remboursements à suivre.
  Future<EventBusiness?> cancel(String id, String reason) => _run(() => _repository.cancel(id, reason));

  Future<EventBusiness?> close(String id) => _run(() => _repository.close(id));

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = EventEditorState(
      error: state.error,
      fieldErrors: {...state.fieldErrors}..remove(field),
      missing: state.missing,
    );
  }
}

final eventEditorProvider = NotifierProvider.autoDispose<EventEditorController, EventEditorState>(
  EventEditorController.new,
);