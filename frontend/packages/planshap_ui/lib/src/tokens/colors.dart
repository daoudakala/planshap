import 'package:flutter/painting.dart';

/// Palette PLAN SHAP.
///
/// Les apps n'écrivent jamais une couleur en dur : tout passe par ici.
/// Les couleurs de catégories viennent de l'API (champ `color`) : voir [fromHex].
abstract final class AppColors {
  // --- Marque ---
  static const primary = Color(0xFFD75639);
  static const primaryPressed = Color(0xFFB9442A);
  static const primarySoft = Color(0xFFFBE8E3); // chip active, badge, fond d'accent
  static const onPrimary = Color(0xFFFFFFFF);

  // --- Fonds et surfaces ---
  static const background = Color(0xFFFAF9F6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF2F0EB); // chip inactive, champ de saisie
  static const border = Color(0xFFE7E3DC);
  static const divider = Color(0xFFEFECE6);

  // --- Texte ---
  static const textPrimary = Color(0xFF1D1B18);
  static const textSecondary = Color(0xFF6B6760);
  static const textTertiary = Color(0xFF9D988F);
  static const textOnDark = Color(0xFFFFFFFF);

  // --- États ---
  static const success = Color(0xFF2E9E5B);
  static const successSoft = Color(0xFFE3F4EA);
  static const warning = Color(0xFFD99A00);
  static const warningSoft = Color(0xFFFCF1D6);
  static const error = Color(0xFFC0362C);
  static const errorSoft = Color(0xFFFBE4E2);
  static const info = Color(0xFF2F6FDE);
  static const infoSoft = Color(0xFFE3ECFB);

  // --- Voiles (texte posé sur une photo) ---
  static const scrim = Color(0x99000000);
  static const scrimLight = Color(0x33000000);

  /// Couleur reçue de l'API ("#E8743B" ou "#FFE8743B") ; repli si absente ou invalide.
  static Color fromHex(String? hex, {Color fallback = primary}) {
    if (hex == null) return fallback;
    final value = hex.trim().replaceFirst('#', '');
    if (value.length != 6 && value.length != 8) return fallback;
    final parsed = int.tryParse(value.length == 6 ? 'FF$value' : value, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }
}