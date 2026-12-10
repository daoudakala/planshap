import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_mobile/features/auth/application/auth_controllers.dart';
import 'package:planshap_mobile/features/auth/presentation/auth_widgets.dart';

final _user = User(
  id: 'u1',
  phone: '+2250707123456',
  fullName: 'Awa Koné',
  status: UserStatus.active,
  createdAt: DateTime.utc(2026, 12, 1),
);

/// Session factice : pas de réseau, pas de stockage.
class _FakeSession extends SessionController {
  ApiException? error;

  @override
  SessionState build() => const SessionSignedOut();

  @override
  Future<void> login({required String identifier, required String password}) async {
    if (error != null) throw error!;
    state = SessionSignedIn(user: _user);
  }

  @override
  Future<void> register({
    required AccountType accountType,
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    if (error != null) throw error!;
    state = SessionSignedIn(user: _user);
  }
}

void main() {
  group('normalizeCiPhone', () {
    test('numéro ivoirien saisi avec espaces', () {
      expect(normalizeCiPhone('07 07 12 34 56'), '+2250707123456');
    });
    test('déjà au format international', () {
      expect(normalizeCiPhone('+225 07 07 12 34 56'), '+2250707123456');
      expect(normalizeCiPhone('2250707123456'), '+2250707123456');
    });
    test('numéro étranger conservé', () {
      expect(normalizeCiPhone('+33 6 12 34 56 78'), '+33612345678');
      expect(normalizeCiPhone('0033612345678'), '+33612345678');
    });
  });

  group('contrôleurs', () {
    late _FakeSession session;
    late ProviderContainer container;

    setUp(() {
      session = _FakeSession();
      container = ProviderContainer(overrides: [sessionProvider.overrideWith(() => session)]);
      container.listen(loginControllerProvider, (_, _) {});
      container.listen(registerControllerProvider, (_, _) {});
    });
    tearDown(() => container.dispose());

    test('connexion réussie : session ouverte, aucune erreur', () async {
      final ok = await container.read(loginControllerProvider.notifier).submit(identifier: 'awa', password: 'x');
      expect(ok, isTrue);
      expect(container.read(sessionProvider), isA<SessionSignedIn>());
      expect(container.read(loginControllerProvider).generalMessage, isNull);
    });

    test('identifiants refusés : message du backend dans le bandeau', () async {
      session.error = const ApiException(
        code: 'invalid_credentials',
        message: 'Identifiant ou mot de passe incorrect',
        statusCode: 401,
      );
      final ok = await container.read(loginControllerProvider.notifier).submit(identifier: 'awa', password: 'x');
      expect(ok, isFalse);
      expect(container.read(loginControllerProvider).generalMessage, 'Identifiant ou mot de passe incorrect');
    });

    test('inscription refusée : erreurs sous les champs, effacées à la saisie', () async {
      session.error = const ApiException(
        code: 'validation_error',
        message: 'Données invalides',
        statusCode: 422,
        fieldErrors: {'phone': 'Numéro invalide'},
      );
      final controller = container.read(registerControllerProvider.notifier);
      await controller.submit(
        accountType: AccountType.visitor,
        fullName: 'Awa Koné',
        phone: '+2250707',
        password: 'secret123',
      );
      expect(container.read(registerControllerProvider).fieldError('phone'), 'Numéro invalide');
      expect(container.read(registerControllerProvider).generalMessage, 'Vérifiez les champs signalés.');

      controller.clearFieldError('phone');
      expect(container.read(registerControllerProvider).fieldError('phone'), isNull);
    });
  });
}
