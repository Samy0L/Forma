import 'package:flutter/painting.dart';

/// Toate culorile aplicației (DESIGN.md §1 + valorile exacte din `design/screens/*.dc.html`).
///
/// Ecranele și widget-urile nu folosesc niciodată valori hex direct, doar aceste tokenuri.
abstract final class AppColors {
  // ── Tema deschisă (DESIGN.md §1) ────────────────────────────────────────────
  static const Color bg = Color(0xFFF3F1EC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF8F7F3);
  static const Color track = Color(0xFFE6E2DA);

  /// Fundalul unui rând / card apăsat pe fundal deschis (cerință, nu apare în design).
  static const Color pressed = Color(0xFFECE9E2);
  static const Color line = Color(0xFFDFDBD2);
  static const Color lineStrong = Color(0xFFDCD8CF);
  static const Color lineSoft = Color(0xFFECE9E2);
  static const Color chipLine = Color(0xFFCFCBC2);
  static const Color ink = Color(0xFF141518);
  static const Color ink2 = Color(0xFF4A4D54);
  static const Color ink3 = Color(0xFF5F6269);
  static const Color volt = Color(0xFFD6F84A);
  static const Color voltTint = Color(0xFFFAFDE9);
  static const Color muscle = Color(0xFFFF5B3A);
  static const Color muscleSoft = Color(0xFFFFA08C);

  // ── Nutriție: macronutrienții (AziNutritie.dc.html, barele pe alb; pe cardul închis din
  // NutritieScop: [volt], [muscleSoft], [holoBlue]) ─────────────────────────────
  static const Color macroProtein = Color(0xFFC2E534);
  static const Color macroFat = Color(0xFFFF8A70);
  static const Color macroCarbs = Color(0xFF5BC2F0);

  /// Alimentul ales din listă, cu foaia lui deschisă (AdaugaAliment).
  static const Color rowChosen = Color(0xFFFAFAF7);

  // ── Valori din .dc.html care nu sunt în tabelul DESIGN.md ──────────────────
  /// Segmente neparcurse în OnboardingProgress, contur „RO · EN”.
  static const Color progressTrack = Color(0xFFD8D4CB);

  /// Contur bulină radio neselectată, contur slot foto punctat, marcaj „Nu știu încă”.
  static const Color radioRing = Color(0xFFB9B5AC);

  /// Fundal ChoiceCard neselectat: rgba(255,255,255,0.55).
  static const Color choiceIdle = Color(0x8CFFFFFF);

  /// Contur punctat „Planificat” în calendar.
  static const Color plannedDash = Color(0xFF8A8D94);

  /// Contur punctat al locului gol din Comunitățile tale („Adaugă a doua comunitate”).
  static const Color slotDash = Color(0xFFA9A59C);

  /// Placeholder în câmpuri de text.
  static const Color placeholder = Color(0xFF6B6E75);

  /// Conturul bifei nebifate pe card deschis (Consimtaminte).
  static const Color checkboxLine = Color(0xFF9A968D);

  /// Umbra segmentului activ: 0 1px 2px rgba(20,21,24,0.12).
  static const Color segmentShadow = Color(0x1F141518);

  /// Umbra butonului glisant din comparator: 0 2px 6px rgba(20,21,24,0.25).
  static const Color knobShadow = Color(0x40141518);

  /// Umbra butonului din ToggleSwitch: 0 1px 2px rgba(0,0,0,0.25).
  static const Color switchKnobShadow = Color(0x40000000);

  /// Etichetă dată peste poză: rgba(20,21,24,0.85).
  static const Color photoLabel = Color(0xD9141518);

  static const Color transparent = Color(0x00000000);

  /// Acțiuni ireversibile (ex. „Șterge pozele”): text roșu, contrast 5,8:1 pe [bg] și 5,4:1 pe
  /// [pressed] (minim 4,5:1). Doar pe fundal deschis.
  static const Color danger = Color(0xFFB3261E);

  // ── Tema închisă ───────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0E0F11);
  static const Color stage = Color(0xFF0B0C0E);
  static const Color darkSurface = Color(0xFF1C1D21);

  /// `darkLine`, de la subtil la vizibil.
  static const Color darkLine = Color(0xFF2A2C31);
  static const Color darkLineMid = Color(0xFF2E3035);
  static const Color darkLineStrong = Color(0xFF33353B);

  /// Conturul pastilelor de pe cardul închis (CerereGrup: „Începători”, „Antrenament acasă”).
  static const Color darkChipLine = Color(0xFF3A3C42);
  static const Color onDark = Color(0xFFF3F1EC);
  static const Color onDark2 = Color(0xFFC9CBD0);
  static const Color onDark3 = Color(0xFFA3A6AD);

  /// Fundalul unui rând / card apăsat pe fundal închis (cerință, nu apare în design).
  static const Color darkPressed = Color(0xFF24262B);

  /// Butoane peste cameră (Scanare): rgba(14,15,17,0.7).
  static const Color darkGlass = Color(0xB30E0F11);

  // ── Gradient holografic (doar în playerul de exerciții) ────────────────────
  static const Color holoBlue = Color(0xFF7FD6FF);
  static const Color holoViolet = Color(0xFFB9A4FF);
  static const Color holoPink = Color(0xFFFF9EC6);

  /// Legenda „Secundar” din Exercițiu (folosită cu opacitate 0.7).
  static const Color holoSecondary = Color(0xFFC9B9FF);
  static const List<Color> holoGradient = [holoBlue, holoViolet, holoPink];

  // ── Manechinul din player (ModelExercitiu.dc.html) ─────────────────────────
  static const Color mannequinOutline = Color(0xFF5E626A);
  static const Color mannequinLimb = Color(0xFFC9CCD2);
  static const Color mannequinSkinEdge = Color(0xFF8A8E96);
  static const Color mannequinSkinMid = Color(0xFFE4E6EA);
  static const Color mannequinDetail = Color(0xFF9A9EA6);
  static const Color mannequinFeet = Color(0xFFB8BBC2);
  static const Color mannequinHead = Color(0xFFD7D9DD);
  static const Color mannequinShortsLine = Color(0xFF7E9420);
  static const Color dumbbellBar = Color(0xFF3A3C42);
  static const Color dumbbellPlate = Color(0xFF17181B);

  /// Lumina de scenă și reflexia de pe podea (#D6E2FF).
  static const Color stageLight = Color(0xFFD6E2FF);

  // ── Scanare aparate (Scanare.dc.html) ──────────────────────────────────────
  /// Fundalul scenei de sub cameră (și până pornește camera).
  static const Color scanScene = Color(0xFF17181B);

  /// Podeaua din ilustrație, miniaturile și butonul de galerie din tava de jos.
  static const Color scanTile = Color(0xFF1E1F23);

  /// Conturul de sus al tăvii de jos.
  static const Color scanTrayLine = Color(0xFF23252A);

  /// Indicația „Încadrează un aparat întreg.”
  static const Color scanHint = Color(0xFFE1E2E5);

  /// Liniile aparatului din ilustrația scenei.
  static const Color scanIllustration = Color(0xFF7C7F87);

  /// Linia orizontală din cardul de pe Bun venit.
  static const Color welcomeHeroLine = Color(0xFF3A3C42);

  /// Ganterele din cardul de pe Bun venit.
  static const Color welcomeHeroFigure = Color(0xFFE8E5DE);

  /// Conturul punctat al sloturilor de poze și bulina radio neselectată.
  static const Color dashedSlot = radioRing;

  // ── Siluete placeholder pentru poze (PozeCorp, Comparator) ─────────────────
  static const Color silhouetteStroke = Color(0xFF9A968D);
  static const Color photoBeforeBg = Color(0xFFD9D5CC);
  static const Color photoBeforeFigure = Color(0xFFB5B0A6);
  static const Color photoAfterBg = Color(0xFFE9E6DF);
  static const Color photoAfterFigure = Color(0xFF8F8A80);
}

/// Opacități folosite în design.
abstract final class AppOpacity {
  /// Starea dezactivată. Nu apare în design: valoare propusă, de confirmat.
  static const double disabled = 0.4;

  /// Butoanele cu fundal plin (primar, chip selectat) și linkurile, cât timp sunt apăsate.
  static const double pressed = 0.85;

  /// Săgeata fazei inactive din player.
  static const double inactiveArrow = 0.22;

  /// Linia holografică de pe braț.
  static const double holoStroke = 0.65;

  /// Conturul articulației umărului.
  static const double jointStroke = 0.5;

  /// Mușchii secundari (pătrățelul „Secundar” din Exercițiu și silueta din player).
  static const double secondaryMuscle = 0.7;

  /// Lumina de scenă din player (0.16) și reflexia de pe podea (0.22).
  static const double stageLight = 0.16;
  static const double floorLight = 0.22;
}
