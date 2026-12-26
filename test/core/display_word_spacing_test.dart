import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/theme/theme.dart';

import '../support/app_harness.dart';

double _width(String text, TextStyle style) {
  final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Cât spațiu se vede între [left] și [right]: lățimea cu spațiul minus lățimea fără el (kerningul inclus).
double _gap(String left, String right, TextStyle style) =>
    _width('$left $right', style) - _width('$left$right', style);

/// „CORP ÎNTREG · 3 ZILE” se citea „CORPÎNTREG”: textul avea un spațiu obișnuit, dar Archivo are o pereche de
/// kerning „P” + spațiu de −0,05 em, iar la wdth 66–72 spațiul are doar 0,125 em. Titlurile display primesc
/// +0,05 em între cuvinte, ca după „P” să rămână cel puțin un spațiu întreg.
void main() {
  final styles = {
    'displayWelcome': AppTypography.displayWelcome,
    'displayToday': AppTypography.displayToday,
    'displayWorkout': AppTypography.displayWorkout,
    'displayProfile': AppTypography.displayProfile,
    'displaySignIn': AppTypography.displaySignIn,
    'displayConfirm': AppTypography.displayConfirm,
    'displayScreen': AppTypography.displayScreen,
    'displayExercise': AppTypography.displayExercise,
    'displayTab': AppTypography.displayTab,
    'displayHero': AppTypography.displayHero,
    'displaySheet': AppTypography.displaySheet,
    'displaySheetCompact': AppTypography.displaySheetCompact,
    'displayCard': AppTypography.displayCard,
    'displayCardSmall': AppTypography.displayCardSmall,
  };

  testWidgets('după „P” se vede cel puțin un spațiu întreg, în toate titlurile display', (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final MapEntry(key: name, value: style) in styles.entries) {
      expect(style.wordSpacing, closeTo(AppTypography.displayWordSpacingEm * style.fontSize!, 1e-9), reason: name);
      final plain = style.copyWith(wordSpacing: 0);
      // Spațiul fără kerning (între „3” și „Z” nu e nicio pereche): referința.
      final space = _gap('3', 'Z', plain);
      expect(space, greaterThan(0), reason: name);
      // Fără corectură, perechea de kerning îl micșorează vizibil: cauza.
      expect(_gap('P', 'Î', plain), lessThan(space - 0.04 * style.fontSize!), reason: name);
      // Cu corectura, după „P” rămâne cel puțin spațiul întreg.
      expect(_gap('P', 'Î', style), greaterThanOrEqualTo(space - 0.01), reason: name);
    }
  });
}
