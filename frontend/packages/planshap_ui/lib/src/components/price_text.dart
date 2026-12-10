import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';
import '../tokens/typography.dart';

/// Formate un montant entier en FCFA : 5000 → « 5 000 FCFA », -1500 → « -1 500 FCFA ».
///
/// Séparateur de milliers insécable : le montant ne se coupe jamais en fin de ligne.
String formatFcfa(int amount, {bool withCurrency = true}) {
  const nbsp = '\u00A0';
  final digits = amount.abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(nbsp);
    buffer.write(digits[i]);
  }
  if (withCurrency) buffer.write('${nbsp}FCFA');
  return buffer.toString();
}

/// Prix affiché selon les règles du backend (montants entiers en FCFA).
///
/// - `amount == null` : rien (ex. lieu sans prix)
/// - `amount == 0`    : « Gratuit » en vert
/// - `from: true`     : « Dès 3 000 FCFA » (price_from d'un événement)
///
/// Exemple carte événement : `PriceText(event.isFree ? 0 : event.priceFrom, from: true)`.
class PriceText extends StatelessWidget {
  const PriceText(
    this.amount, {
    super.key,
    this.from = false,
    this.style,
    this.freeLabel = 'Gratuit',
    this.fromLabel = 'Dès',
  });

  final int? amount;
  final bool from;
  final TextStyle? style;
  final String freeLabel;
  final String fromLabel;

  @override
  Widget build(BuildContext context) {
    final value = amount;
    if (value == null) return const SizedBox.shrink();

    final base = AppTypography.price.merge(style);

    if (value == 0) {
      return Text(freeLabel, style: base.copyWith(color: AppColors.success), maxLines: 1);
    }

    if (!from) {
      return Text(formatFcfa(value), style: base, maxLines: 1);
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$fromLabel\u00A0',
            style: base.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: (base.fontSize ?? 16) * 0.85,
              color: AppColors.textSecondary,
            ),
          ),
          TextSpan(text: formatFcfa(value), style: base),
        ],
      ),
      maxLines: 1,
    );
  }
}