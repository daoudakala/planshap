import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/features/auth/application/google_auth.dart';

final _user = User(
  id: 'u1',
  phone: '+2250707123456',
  fullName: 'Awa Koné',
  status: UserStatus.active,
  createdAt: DateTime.utc(2026, 12, 1),
);

class _FakeGoogle extends GoogleAuthService {
  _FakeGoogle() : super(const AppConfig(apiBaseUrl: 'http://test', googleServerClientId: 'web-id'));

  String? token = 'google-id-token';

  @override
  Future<String?> requestIdToken() async => token;
}

/// Compte Google inconnu tant qu'aucun téléphone n'est fourni.
class _FakeSession extends SessionController {
  AccountType? lastType;

  @override
  SessionState build() => const SessionSignedOut();

  @override
  Future<void> loginWithGoogle({
    required String idToken,
    AccountType accountType = AccountType.visitor,
    String? phone,
  }) async {
    if (phone == null) {
      throw const ApiException(code: 'phone_required', message: 'Numéro de téléphone requis', statusCode: 422);
    }
    lastType = accountType;
    state = SessionSignedIn(user: _user);
  }
}

void main() {
  late _FakeGoogle google;
  late _FakeSession session;
  late ProviderContainer container;

  setUp(() {
    google = _FakeGoogle();
    session = _FakeSession();
    container = ProviderContainer(
      overrides: [googleAuthServiceProvider.overrideWithValue(google), sessionProvider.overrideWith(() => session)],
    );
    container.listen(googleSignInControllerProvider, (_, _) {});
  });
  tearDown(() => container.dispose());

  test('1er passage : phone_required → token gardé en mémoire, pas d\'erreur affichée', () async {
    final outcome = await container.read(googleSignInControllerProvider.notifier).signIn();
    expect(outcome, GoogleSignInOutcome.needsPhone);
    expect(container.read(pendingGoogleSignInProvider), 'google-id-token');
    expect(container.read(googleSignInControllerProvider).generalMessage, isNull);
  });

  test('dernière étape : compte créé avec le type choisi, token oublié', () async {
    final controller = container.read(googleSignInControllerProvider.notifier);
    await controller.signIn();
    final ok = await controller.completeWithPhone(accountType: AccountType.organizer, phone: '+2250707123456');

    expect(ok, isTrue);
    expect(session.lastType, AccountType.organizer);
    expect(container.read(sessionProvider), isA<SessionSignedIn>());
    expect(container.read(pendingGoogleSignInProvider), isNull);
  });

  test('sélecteur Google fermé : rien ne se passe', () async {
    google.token = null;
    final outcome = await container.read(googleSignInControllerProvider.notifier).signIn();
    expect(outcome, GoogleSignInOutcome.cancelled);
    expect(container.read(googleSignInControllerProvider).generalMessage, isNull);
    expect(container.read(sessionProvider), isA<SessionSignedOut>());
  });
}
