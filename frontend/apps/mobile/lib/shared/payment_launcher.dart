import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

/// Ouvre la page de paiement du prestataire dans un navigateur intégré sécurisé
/// (ASWebAuthenticationSession / Custom Tabs), refermé automatiquement quand le prestataire
/// renvoie vers `planshap://payment/return` (PAYMENT_RETURN_URL du backend).
///
/// Le résultat n'indique jamais si le paiement a réussi : seul GET …/payment fait foi.
class PaymentLauncher {
  const PaymentLauncher();

  static const callbackScheme = 'planshap';

  /// Se termine au retour (redirection) ou quand l'utilisateur ferme la page.
  Future<void> open(String checkoutUrl) async {
    try {
      await FlutterWebAuth2.authenticate(url: checkoutUrl, callbackUrlScheme: callbackScheme);
    } on PlatformException {
      // Page fermée par l'utilisateur ou navigateur indisponible : le statut sera interrogé quand même.
    }
  }
}

final paymentLauncherProvider = Provider<PaymentLauncher>((ref) => const PaymentLauncher());
