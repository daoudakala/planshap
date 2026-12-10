import 'package:flutter/widgets.dart';

/// Espacements (base 4).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Marge horizontale des écrans mobiles.
  static const double screen = 16;
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: screen);
}

/// Rayons d'arrondi.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));

  /// Haut arrondi des feuilles du bas (FilterSheet).
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(xl));
}

/// Ombres douces (fond crème : ombres légères et chaudes).
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x141D1B18), blurRadius: 16, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1F1D1B18), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Barre du bas, boutons d'action flottants.
  static const List<BoxShadow> bar = [
    BoxShadow(color: Color(0x0F1D1B18), blurRadius: 12, offset: Offset(0, -2)),
  ];
}

/// Durées d'animation et de délai.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  /// Délai avant de lancer la recherche pendant la saisie (filtres).
  static const Duration debounce = Duration(milliseconds: 300);
}

/// Tailles récurrentes.
abstract final class AppSizes {
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double inputHeight = 52;
  static const double chipHeight = 36;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 64;

  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 64;

  /// Ratio des images de couverture (cartes lieu / événement).
  static const double coverAspectRatio = 16 / 10;

  /// Largeur maximale du contenu sur grand écran (dashboard).
  static const double maxContentWidth = 1200;
}

/// Points de rupture (dashboard Web, tablette).
abstract final class AppBreakpoints {
  static const double compact = 600;   // < 600 : téléphone
  static const double medium = 1024;   // 600–1024 : tablette, petite fenêtre
  static const double expanded = 1440; // > 1024 : bureau

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < medium;
  static bool isExpanded(double width) => width >= medium;
}