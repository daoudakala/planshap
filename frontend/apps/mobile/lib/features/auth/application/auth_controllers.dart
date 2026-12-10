import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

/// État d'un formulaire d'authentification.
class AuthFormState {
  const AuthFormState({this.isSubmitting = false, this.error, this.fieldErrors = const {}});

  final bool isSubmitting;
  final ApiException? error;

  /// Erreurs du serveur par champ (full_name, phone, email, password, identifier).
  final Map<String, String> fieldErrors;

  String? fieldError(String field) => fieldErrors[field];

  /// Message du bandeau au-dessus du bouton (erreurs hors champs).
  String? get generalMessage {
    final value = error;
    if (value == null) return null;
    if (value.code == 'validation_error' && fieldErrors.isNotEmpty) {
      return 'Vérifiez les champs signalés.';
    }
    return value.userMessage;
  }
}

/// Socle commun : un seul envoi à la fois, erreurs serveur conservées pour l'affichage.
/// La session n'est modifiée que par SessionController.
abstract class AuthFormController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  /// true si l'action a réussi (la session a changé, le router redirige).
  Future<bool> run(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    state = const AuthFormState(isSubmitting: true);
    try {
      await action();
      if (ref.mounted) state = const AuthFormState();
      return true;
    } on ApiException catch (error) {
      if (ref.mounted) {
        state = AuthFormState(error: error, fieldErrors: error.fieldErrors);
      }
      return false;
    }
  }

  /// L'utilisateur corrige un champ : son erreur serveur disparaît.
  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = AuthFormState(error: state.error, fieldErrors: {...state.fieldErrors}..remove(field));
  }
}

class LoginController extends AuthFormController {
  Future<bool> submit({required String identifier, required String password}) =>
      run(() => ref.read(sessionProvider.notifier).login(identifier: identifier.trim(), password: password));
}

class RegisterController extends AuthFormController {
  Future<bool> submit({
    required AccountType accountType,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) => run(
    () => ref
        .read(sessionProvider.notifier)
        .register(accountType: accountType, fullName: fullName.trim(), phone: phone, email: email, password: password),
  );
}

final loginControllerProvider = NotifierProvider.autoDispose<LoginController, AuthFormState>(LoginController.new);

final registerControllerProvider = NotifierProvider.autoDispose<RegisterController, AuthFormState>(
  RegisterController.new,
);
