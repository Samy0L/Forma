import 'package:flutter/painting.dart';

/// Familiile de fonturi (asset-uri variabile, vezi pubspec.yaml).
abstract final class AppFonts {
  /// Archivo variabil: axe `wght` 100–900 și `wdth` 62–125. Implicit wght e 600,
  /// de aceea setăm mereu ambele axe explicit.
  static const String display = 'Archivo';

  /// Inter Tight variabil: axa `wght` 100–900.
  static const String text = 'InterTight';
}

/// Stilurile de text din DESIGN.md §1, cu valorile exacte din `.dc.html`.
///
/// Fonturile sunt variabile, așa că fiecare stil setează și `fontWeight`, și `FontVariation('wght')`.
/// Titlurile display sunt scrise cu MAJUSCULE de widget (`toUpperCase()`), nu de stil.
/// `letterSpacing` din CSS (em) e convertit în px: em × mărime.
abstract final class AppTypography {
  /// Archivo cu axele `wght` și `wdth` (CSS `font-stretch: N%` = `wdth` N).
  static TextStyle archivo({
    required double size,
    required double weight,
    required double width,
    double? height,
    double letterSpacingEm = 0,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: FontWeight(weight.round()),
      fontVariations: [FontVariation('wght', weight), FontVariation('wdth', width)],
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      height: height,
      letterSpacing: letterSpacingEm == 0 ? null : letterSpacingEm * size,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// `line-height: normal` din CSS pentru Inter Tight (ascender + descender din font = 1,21).
  /// Textele din design fără `line-height` îl au; fără el, în aplicație ar moșteni 22/15 din
  /// stilul implicit (corpul de text).
  static const double interNormalHeight = 1.21;

  /// `line-height: normal` pentru Archivo (ascender + descender din font = 1,088).
  static const double archivoNormalHeight = 1.088;

  /// Inter Tight. [lineHeight] e în px, ca în CSS (ex. 16/22 → size 16, lineHeight 22).
  static TextStyle inter({
    required double size,
    double weight = 400,
    double? lineHeight,
    double letterSpacingEm = 0,
  }) {
    return TextStyle(
      fontFamily: AppFonts.text,
      fontSize: size,
      fontWeight: FontWeight(weight.round()),
      fontVariations: [FontVariation('wght', weight)],
      height: lineHeight == null ? null : lineHeight / size,
      letterSpacing: letterSpacingEm == 0 ? null : letterSpacingEm * size,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Inter Tight cu `line-height: normal` ([interNormalHeight]): textele din design fără `line-height`.
  static TextStyle interNormal({required double size, double weight = 400, double letterSpacingEm = 0}) =>
      inter(size: size, weight: weight, letterSpacingEm: letterSpacingEm).copyWith(height: interNormalHeight);

  // ── Display: Archivo condensat, 850, MAJUSCULE ─────────────────────────────
  /// Spațiul dintre cuvinte în plus la titlurile display (em). Archivo are o pereche de kerning „P” + spațiu
  /// de −0,05 em; la wdth 66–72 spațiul are doar 0,125 em, așa că „CORP ÎNTREG” se citea „CORPÎNTREG”
  /// (la fel și în randarea designului). +0,05 em readuce spațiul de după „P” la un spațiu întreg.
  static const displayWordSpacingEm = 0.05;

  static TextStyle _display({
    required double size,
    required double width,
    double? height,
    double letterSpacingEm = 0,
  }) => archivo(size: size, weight: 850, width: width, height: height, letterSpacingEm: letterSpacingEm)
      .copyWith(wordSpacing: displayWordSpacingEm * size);

  /// Bun venit: 52, wdth 68, lh 0.93, ls −0.005em.
  static final TextStyle displayWelcome = _display(size: 52, width: 68, height: 0.93, letterSpacingEm: -0.005);

  /// Cardul „Azi”: 44, wdth 66, lh 0.92.
  static final TextStyle displayToday = _display(size: 44, width: 66, height: 0.92);

  /// Antrenament ghidat: 40, wdth 66, lh 0.94.
  static final TextStyle displayWorkout = _display(size: 40, width: 66, height: 0.94);

  /// Numele din Profil și Avatar („ANDREI P.”): 30, wdth 70, lh 1.
  static final TextStyle displayProfile = _display(size: 30, width: 70, height: 1);

  /// Autentificare „Bine ai revenit”: 44, wdth 68, lh 0.95.
  static final TextStyle displaySignIn = _display(size: 44, width: 68, height: 0.95);

  /// ConfirmaEmail „Verifică-ți emailul”: 40, lh 0.98.
  static final TextStyle displayConfirm = _display(size: 40, width: 68, height: 0.98);

  /// Titlu de ecran: 38, wdth 68, lh 1.
  static final TextStyle displayScreen = _display(size: 38, width: 68, height: 1);

  /// Exercițiu: 36, wdth 66, lh 0.95.
  static final TextStyle displayExercise = _display(size: 36, width: 66, height: 0.95);

  /// Titlu de tab (Comunitate): 36, wdth 68, lh 1.
  static final TextStyle displayTab = _display(size: 36, width: 68, height: 1);

  /// Card plan / salut: 34, wdth 68, lh 1.
  static final TextStyle displayHero = _display(size: 34, width: 68, height: 1);

  /// Titlu bottom sheet: 32, wdth 68, lh 1.
  static final TextStyle displaySheet = _display(size: 32, width: 68, height: 1);

  /// Titlul foii compacte (alegerea manuală sub 700 px, AlegereManuala320): 26.
  static final TextStyle displaySheetCompact = _display(size: 26, width: 68, height: 1);

  /// Numele alimentului din foaia lui (AdaugaAliment): 28, wdth 68, lh 1.
  static final TextStyle displayFood = _display(size: 28, width: 68, height: 1);

  /// Titlul cardului închis din CerereGrup („Încă nu există un grup în Florești”): 28, wdth 70, lh 1.
  static final TextStyle displayCard = _display(size: 28, width: 70, height: 1);

  /// Titlul cardului din CerereTrimisa („Grupul Florești”): 26, wdth 72, lh 1.
  static final TextStyle displayCardSmall = _display(size: 26, width: 72, height: 1);

  /// Logo „FORMA”: 22, 900, wdth 72, ls 0.06em.
  static final TextStyle logo = archivo(size: 22, weight: 900, width: 72, letterSpacingEm: 0.06);

  /// Sigla din antetul Autentificare: 20.
  static final TextStyle logoSmall = archivo(size: 20, weight: 900, width: 72, letterSpacingEm: 0.06);

  // ── Cifre: Archivo, cifre tabulare ─────────────────────────────────────────
  /// Stepper mare (Ghidat): 52, 850, wdth 72.
  static final TextStyle numberXL = archivo(
    size: 52,
    weight: 850,
    width: 72,
    height: 1,
    tabular: true,
  );

  /// Număr de zile (Zile): 44, 850, wdth 70.
  static final TextStyle numberCount = archivo(
    size: 44,
    weight: 850,
    width: 70,
    height: 1,
    tabular: true,
  );

  /// StatBlock mare: 34, 850, wdth 72.
  static final TextStyle numberL = archivo(
    size: 34,
    weight: 850,
    width: 72,
    height: 1,
    tabular: true,
  );

  /// Cronometru pauză: 30, 850, wdth 72.
  static final TextStyle numberTimer = archivo(size: 30, weight: 850, width: 72, tabular: true);

  /// Cifrele din nutriție: 850, wdth 72 (64 ținta, 40 caloriile zilei, 32 cantitatea, 26 / 22
  /// macronutrienții, 24 câmpurile cu unitate).
  static TextStyle numberNutrition(double size) =>
      archivo(size: size, weight: 850, width: 72, height: 1, tabular: true);

  /// StatBlock mic, recorduri: 20, 800, wdth 80.
  static final TextStyle numberM = archivo(size: 20, weight: 800, width: 80, tabular: true);

  /// Valoare stepper în linie, zi din DayToggle: 17, 800, wdth 80.
  static final TextStyle numberS = archivo(size: 17, weight: 800, width: 80, tabular: true);

  /// Chip de timp („45 min”): 17, 700, wdth 80.
  static final TextStyle numberChip = archivo(size: 17, weight: 700, width: 80, tabular: true);

  /// Serii × repetări în listă: 16, 800, wdth 80.
  static final TextStyle numberRow = archivo(size: 16, weight: 800, width: 80, tabular: true);

  /// Ceas antrenament, valoare serie: 16, 700, wdth 80.
  static final TextStyle numberClock = archivo(size: 16, weight: 700, width: 80, tabular: true);

  /// Calendar: 15, wdth 85 (500 normal, 800 făcut/azi).
  static final TextStyle numberCalendar = archivo(size: 15, weight: 500, width: 85, tabular: true);

  /// Index de listă, „2/6”: 14, 700, wdth 75.
  static final TextStyle index = archivo(size: 14, weight: 700, width: 75, tabular: true);

  /// Tag de index în player („05”): 13, 800, wdth 80.
  static final TextStyle indexTag = archivo(size: 13, weight: 800, width: 80, tabular: true);

  // ── Player (ModelExercitiu) ────────────────────────────────────────────────
  /// Dozaj „3 × 10”: 40, 850, wdth 70.
  static final TextStyle playerDose = archivo(size: 40, weight: 850, width: 70, tabular: true);

  /// Cue-uri: 12, 800, wdth 78, ls 0.02em.
  static final TextStyle playerCue = archivo(size: 12, weight: 800, width: 78, letterSpacingEm: 0.02);

  /// „90°”, „1 s”: 12, 800, wdth 80.
  static final TextStyle playerMark = archivo(size: 12, weight: 800, width: 80, tabular: true);

  /// „SUS” / „JOS” în inelul de tempo: 11, 800, wdth 80.
  static final TextStyle playerPhase = archivo(size: 11, weight: 800, width: 80);

  /// „TEMPO”: Inter Tight 11, 600, ls 0.06em.
  static final TextStyle playerCaption = inter(size: 11, weight: 600, letterSpacingEm: 0.06);

  /// „SERII × REPETĂRI”: Inter Tight 10, 600, ls 0.08em.
  static final TextStyle playerDoseCaption = inter(size: 10, weight: 600, letterSpacingEm: 0.08);

  // ── Text: Inter Tight ──────────────────────────────────────────────────────
  /// Lead 16/22.
  static final TextStyle lead = inter(size: 16, lineHeight: 22);

  /// Corp 15/22.
  static final TextStyle body = inter(size: 15, lineHeight: 22);

  /// Titlu de rând / opțiune: 15, 600.
  static final TextStyle bodyStrong = inter(size: 15, weight: 600);

  /// Titlu de card de opțiune: 16, 600.
  static final TextStyle title = inter(size: 16, weight: 600);

  /// Buton primar: 16, 600.
  static final TextStyle button = inter(size: 16, weight: 600);

  /// 14/20.
  static final TextStyle small = inter(size: 14, lineHeight: 20);

  /// 14/19.
  static final TextStyle smallTight = inter(size: 14, lineHeight: 19);

  /// Etichete de control: 14, 600.
  static final TextStyle label = inter(size: 14, weight: 600);

  /// 13/18.
  static final TextStyle caption = inter(size: 13, lineHeight: 18);

  /// 13, 600.
  static final TextStyle captionStrong = inter(size: 13, weight: 600);

  /// Caption 12.
  static final TextStyle micro = inter(size: 12);

  /// 12, 600.
  static final TextStyle microStrong = inter(size: 12, weight: 600);

  /// Etichetă tab: 11 (500 normal, 700 activ), cu înălțimea „normală” a rândului (TabBar.dc.html
  /// nu are `line-height`).
  static final TextStyle tabLabel = inter(size: 11, weight: 500).copyWith(height: interNormalHeight);

  /// Eyebrow: 13, 600, MAJUSCULE, ls 0.06em.
  static final TextStyle eyebrow = inter(size: 13, weight: 600, letterSpacingEm: 0.06);

  /// Eyebrow mic: 12, 600, MAJUSCULE, ls 0.06em.
  static final TextStyle eyebrowSmall = inter(size: 12, weight: 600, letterSpacingEm: 0.06);

  /// Eyebrow larg (Ghidat „Seria 2 din 3”): 12, 600, ls 0.08em.
  static final TextStyle eyebrowWide = inter(size: 12, weight: 600, letterSpacingEm: 0.08);
}

/// Simboluri tipografice folosite ca grafică (nu sunt text traductibil).
abstract final class AppGlyphs {
  /// U+2212, butonul „−” al stepper-ului.
  static const String minus = '\u2212';
  static const String plus = '+';
}

/// Ajustări care păstrează sincronizate `fontWeight` și axa `wght`.
extension AppTextStyleX on TextStyle {
  /// Schimbă greutatea (ex. `<b style="font-weight:700">`).
  TextStyle withWeight(double weight) => copyWith(
    fontWeight: FontWeight(weight.round()),
    fontVariations: _withAxis(fontVariations, 'wght', weight),
  );

  /// Schimbă lățimea Archivo (`font-stretch`).
  TextStyle withWidth(double width) =>
      copyWith(fontVariations: _withAxis(fontVariations, 'wdth', width));

  TextStyle withColor(Color color) => copyWith(color: color);

  static List<FontVariation> _withAxis(List<FontVariation>? current, String axis, double value) {
    return [
      for (final v in current ?? const <FontVariation>[])
        if (v.axis != axis) v,
      FontVariation(axis, value),
    ];
  }
}
