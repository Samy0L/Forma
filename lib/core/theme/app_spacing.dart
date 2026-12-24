/// Spațieri din DESIGN.md §1 și `.dc.html`. Numele spun valoarea în pt.
abstract final class AppSpacing {
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s22 = 22;
  static const double s24 = 24;
  static const double s32 = 32;

  /// Padding lateral în onboarding.
  static const double pageOnboarding = 24;

  /// Padding lateral în ecranele cu tab bar.
  static const double pageTabs = 20;
}

/// Dimensiuni fixe ale componentelor (DESIGN.md §1).
abstract final class AppSizes {
  /// Locul minim pe care îl ocupă în layout un element apăsabil (iOS, WCAG AAA): 44×44.
  static const double minTouchTarget = 44;

  /// Zona de atingere și dreptunghiul citit de TalkBack / VoiceOver (recomandarea Android): 48×48.
  /// Trece peste locul din layout în spațiul liber din jur, fără să mute nimic pe ecran
  /// (`MinTouchTarget`, `TouchZoneScope`).
  static const double touchZone = 48;

  static const double primaryButton = 56;

  /// Buton secundar, icon, segmentat.
  static const double control = 44;

  static const double chipMedium = 36;
  static const double chipSmall = 32;

  static const double switchWidth = 52;
  static const double switchHeight = 32;
  static const double switchKnob = 26;

  /// Tab bar fără inset-ul de jos.
  static const double tabBar = 60;

  static const double progressSegment = 4;
}
