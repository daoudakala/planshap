
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

/// Échelle typographique PLAN SHAP (police Outfit).
///
/// Getters et non constantes : google_fonts construit le style à l'appel.
abstract final class AppTypography {
  static TextStyle _outfit(
    double size,
    FontWeight weight, {
    double height = 1.3,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
    List<FontFeature>? fontFeatures,
  }) =>
      GoogleFonts.outfit(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
        fontFeatures: fontFeatures,
      );

  /// Titres d'écran forts (accueil, fiche).
  static TextStyle get display => _outfit(28, FontWeight.w700, height: 1.2, letterSpacing: -0.4);

  /// Titres de section (« Ce week-end », « À proximité »).
  static TextStyle get headline => _outfit(22, FontWeight.w700, height: 1.25, letterSpacing: -0.2);

  /// Titres de carte, d'app bar.
  static TextStyle get title => _outfit(18, FontWeight.w600);

  static TextStyle get titleSmall => _outfit(16, FontWeight.w600);

  /// Texte courant.
  static TextStyle get body => _outfit(15, FontWeight.w400, height: 1.45);

  static TextStyle get bodyStrong => _outfit(15, FontWeight.w600, height: 1.45);

  /// Métadonnées : adresse, date, distance.
  static TextStyle get bodySmall =>
      _outfit(13, FontWeight.w400, height: 1.4, color: AppColors.textSecondary);

  /// Boutons, chips, onglets.
  static TextStyle get label => _outfit(14, FontWeight.w600, height: 1.2);

  static TextStyle get caption =>
      _outfit(12, FontWeight.w500, height: 1.3, color: AppColors.textSecondary);

  /// Petites étiquettes en capitales (« GRATUIT », « COMPLET »).
  static TextStyle get overline => _outfit(
        11,
        FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.6,
        color: AppColors.textTertiary,
      );

  /// Prix en FCFA : chiffres de largeur fixe pour aligner les montants.
  static TextStyle get price => _outfit(
        16,
        FontWeight.w700,
        color: AppColors.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Correspondance avec le TextTheme Material (utilisée par le thème).
  static TextTheme textTheme() => TextTheme(
        displaySmall: display,
        headlineSmall: headline,
        titleLarge: title,
        titleMedium: titleSmall,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: bodySmall,
        labelLarge: label,
        labelMedium: caption,
        labelSmall: overline,
      );
}