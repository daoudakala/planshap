import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:planshap_core/planshap_core.dart';

import 'auth_controllers.dart';

/// Enveloppe du plugin google_sign_in 7 (singleton à initialiser une seule fois).
class GoogleAuthService {
  GoogleAuthService(this._config);

  final AppConfig _config;
  Future<void>? _initialization;

  /// Bouton Google affiché seulement si configuré (et hors Web : le Web exige le bouton du SDK).
  bool get isAvailable => !kIsWeb && _config.googleServerClientId != null;

  Future<void> _ensureInitialized() => _initialization ??= GoogleSignIn.instance.initialize(
    clientId: defaultTargetPlatform == TargetPlatform.iOS ? _config.googleIosClientId : null,
    serverClientId: _config.googleServerClientId,
  );

  /// id_token Google à envoyer au backend ; null si l'utilisateur a fermé le sélecteur.
  Future<String?> requestIdToken() async {
    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const ApiException(
          code: 'google_no_token',
          message: "Google n'a pas transmis votre identité. Réessayez.",
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled || error.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw ApiException(
        code: 'google_error',
        message: 'La connexion avec Google a échoué. Réessayez ou utilisez votre téléphone.',
        details: error.code.name,
      );
    }
  }

  /// À la déconnexion : le sélecteur de compte réapparaîtra à la prochaine connexion.
  Future<void> signOut() async {
    if (_initialization == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Sans incidence : la session PLAN SHAP est déjà fermée
    }
  }
}

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) => GoogleAuthService(ref.watch(appConfigProvider)));

/// id_token en attente du numéro (1er passage, phone_required). Gardé en mémoire, jamais dans l'URL.
class PendingGoogleSignIn extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? idToken) => state = idToken;
}

final pendingGoogleSignInProvider = NotifierProvider<PendingGoogleSignIn, String?>(PendingGoogleSignIn.new);

enum GoogleSignInOutcome { signedIn, needsPhone, cancelled, failed }

class GoogleSignInController extends AuthFormController {
  /// Connexion directe si le compte existe ; sinon `needsPhone` → écran /auth/phone.
  Future<GoogleSignInOutcome> signIn() async {
    var outcome = GoogleSignInOutcome.failed;

    await run(() async {
      final idToken = await ref.read(googleAuthServiceProvider).requestIdToken();
      if (idToken == null) {
        outcome = GoogleSignInOutcome.cancelled;
        return;
      }
      try {
        await ref.read(sessionProvider.notifier).loginWithGoogle(idToken: idToken);
        outcome = GoogleSignInOutcome.signedIn;
      } on ApiException catch (error) {
        if (error.code != 'phone_required') rethrow;
        ref.read(pendingGoogleSignInProvider.notifier).set(idToken);
        outcome = GoogleSignInOutcome.needsPhone;
      }
    });

    return outcome;
  }

  /// Dernière étape du 1er passage : type de compte + téléphone.
  Future<bool> completeWithPhone({required AccountType accountType, required String phone}) {
    final idToken = ref.read(pendingGoogleSignInProvider);
    if (idToken == null) return Future.value(false);
    return run(() async {
      await ref
          .read(sessionProvider.notifier)
          .loginWithGoogle(idToken: idToken, accountType: accountType, phone: phone);
      ref.read(pendingGoogleSignInProvider.notifier).set(null);
    });
  }
}

final googleSignInControllerProvider = NotifierProvider.autoDispose<GoogleSignInController, AuthFormState>(
  GoogleSignInController.new,
);
