import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

/// État commun des écritures organisateur (profil, équipe).
class OrganizerEditorState {
  const OrganizerEditorState({this.busy = false, this.error, this.fieldErrors = const {}});

  final bool busy;
  final ApiException? error;
  final Map<String, String> fieldErrors;

  String? fieldError(String field) => fieldErrors[field];

  String? get message {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) return 'Vérifiez les champs signalés.';
    return value.userMessage;
  }
}

/// Écritures organisateur : profil, rôles et retraits (l'ajout de membre a son propre dialogue).
class OrganizerEditorController extends Notifier<OrganizerEditorState> {
  @override
  OrganizerEditorState build() => const OrganizerEditorState();

  BusinessOrganizersRepository get _repository => ref.read(businessOrganizersRepositoryProvider);

  Future<T?> _run<T>(Future<T> Function() action) async {
    if (state.busy) return null;
    state = const OrganizerEditorState(busy: true);
    try {
      final result = await action();
      if (ref.mounted) state = const OrganizerEditorState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) state = OrganizerEditorState(error: error, fieldErrors: error.fieldErrors);
      return null;
    }
  }

  /// Création : le compte devient propriétaire et reçoit le rôle organizer → session relue
  /// pour ouvrir l'espace Organisateur.
  Future<OrganizerBusiness?> create(OrganizerInput input) => _run(() async {
    final organizer = await _repository.create(input);
    await ref.read(sessionProvider.notifier).refreshMe();
    ref.invalidate(myOrganizersProvider);
    return organizer;
  });

  Future<OrganizerBusiness?> update(String id, OrganizerInput input) => _run(() async {
    final organizer = await _repository.update(id, input);
    ref.invalidate(myOrganizersProvider);
    ref.invalidate(myOrganizerProvider(id));
    return organizer;
  });

  Future<List<OrganizerMember>?> changeRole(String id, String userId, OrganizerMemberRole role) => _run(() async {
    final members = await _repository.updateMemberRole(id, userId, role);
    ref.invalidate(organizerMembersProvider(id));
    ref.invalidate(myOrganizersProvider);
    ref.invalidate(myOrganizerProvider(id));
    return members;
  });

  /// Retrait d'un membre, ou départ volontaire (mes organisateurs sont relus).
  Future<List<OrganizerMember>?> removeMember(String id, String userId) => _run(() async {
    final members = await _repository.removeMember(id, userId);
    ref.invalidate(organizerMembersProvider(id));
    ref.invalidate(myOrganizersProvider);
    return members;
  });

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = OrganizerEditorState(error: state.error, fieldErrors: {...state.fieldErrors}..remove(field));
  }
}

final organizerEditorProvider = NotifierProvider.autoDispose<OrganizerEditorController, OrganizerEditorState>(
  OrganizerEditorController.new,
);