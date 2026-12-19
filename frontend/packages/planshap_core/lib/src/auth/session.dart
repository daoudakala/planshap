import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/api_exception.dart';
import '../modules/users/models.dart';
import '../providers.dart';
import 'auth_models.dart';
import 'auth_repository.dart';
import 'token_manager.dart';

/// État de la session, lu par go_router (redirections) et par les écrans.
sealed class SessionState {
  const SessionState();
}

/// Démarrage : tentative de reprise de session (refresh token enregistré).
final class SessionRestoring extends SessionState {
  const SessionRestoring();
}

enum SignedOutReason { loggedOut, expired }

final class SessionSignedOut extends SessionState {
  const SessionSignedOut({this.reason});

  /// `expired` : afficher « Votre session a expiré, reconnectez-vous ».
  final SignedOutReason? reason;
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn({required this.user, this.me});

  final User user;

  /// Chargé juste après la connexion (profil, intérêts, complétion).
  final Me? me;

  List<UserRole> get roles => me?.roles ?? user.roles;
}

/// Le backend a signalé account_suspended.
final class SessionSuspended extends SessionState {
  const SessionSuspended();
}

/// Serveur injoignable au démarrage : refresh token conservé, « Réessayer ».
final class SessionOffline extends SessionState {
  const SessionOffline();
}

class SessionController extends Notifier<SessionState> {
  AuthRepository get _auth => ref.read(authRepositoryProvider);
  TokenManager get _tokens => ref.read(tokenManagerProvider);

  @override
  SessionState build() {
    final subscription = ref
        .watch(tokenManagerProvider)
        .events
        .listen(_onTokenEvent);
    ref.onDispose(subscription.cancel);
    Future.microtask(restore);
    return const SessionRestoring();
  }

  void _onTokenEvent(SessionEvent event) {
    state = switch (event) {
      SessionEvent.expired => const SessionSignedOut(
        reason: SignedOutReason.expired,
      ),
      SessionEvent.suspended => const SessionSuspended(),
    };
  }

  /// Reprise au démarrage (ou bouton « Réessayer » de SessionOffline).
  Future<void> restore() async {
    state = const SessionRestoring();
    try {
      final pair = await _tokens.refresh();
      if (pair == null) {
        if (state is SessionRestoring) state = const SessionSignedOut();
        return;
      }
      state = SessionSignedIn(user: pair.user);
      await refreshMe();
    } on ApiException catch (error) {
      state = (error.isNetwork || error.isServer)
          ? const SessionOffline()
          : const SessionSignedOut();
    }
  }

  /// Les erreurs (mauvais mot de passe, phone_required…) remontent à l'écran en ApiException.
  Future<void> login({required String identifier, required String password}) =>
      _open(_auth.login(identifier: identifier, password: password));

  Future<void> register({
    required AccountType accountType,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) => _open(
    _auth.register(
      accountType: accountType,
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
    ),
  );

  Future<void> loginWithGoogle({
    required String idToken,
    AccountType accountType = AccountType.visitor,
    String? phone,
  }) => _open(
    _auth.loginWithGoogle(
      idToken: idToken,
      accountType: accountType,
      phone: phone,
    ),
  );

  Future<void> _open(Future<TokenPair> request) async {
    final pair = await request;
    await _tokens.save(pair);
    state = SessionSignedIn(user: pair.user);
    unawaited(refreshMe());
  }

  /// Relit /me (après connexion, au retour au premier plan, après modification du profil).
  Future<void> refreshMe() async {
    try {
      final me = await _auth.me();
      if (state is SessionSignedIn) {
        state = SessionSignedIn(user: me.toUser(), me: me);
      }
    } on ApiException {
      // Suspension : déjà gérée par l'intercepteur (événement). Réseau : on garde l'état actuel.
    }
  }

  /// Après PATCH /me, PATCH /me/profile ou PUT /me/interests : la réponse (MeOut) devient l'état
  /// de la session, sans relire /me.
  void applyMe(Me me) {
    if (state is SessionSignedIn) {
      state = SessionSignedIn(user: me.toUser(), me: me);
    }
  }

  /// Déconnexion : révocation côté serveur si possible, puis oubli local dans tous les cas.
  Future<void> logout({bool everywhere = false}) async {
    final refreshToken = await _tokens.readRefreshToken();
    try {
      if (everywhere) {
        await _auth.logoutAll();
      } else if (refreshToken != null || _tokens.usesCookie) {
        await _auth.logout(refreshToken);
      }
    } on ApiException {
      // Hors-ligne : la session locale est quand même fermée
    }
    await _tokens.clear();
    state = const SessionSignedOut(reason: SignedOutReason.loggedOut);
  }
}
