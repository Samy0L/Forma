import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/plan_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

void main() {
  for (final locale in const [Locale('ro'), Locale('en')]) {
    final l = lookupAppLocalizations(locale);

    test('numele scurte (${locale.languageCode}): cel mult 21 de caractere, toate diferite', () {
      final shorts = <String, ExerciseId>{};
      for (final id in ExerciseId.values) {
        final short = id.shortName(l);
        expect(short.length, lessThanOrEqualTo(21), reason: '$id: „$short”');
        expect(shorts[short], isNull, reason: '$id și ${shorts[short]} au același nume scurt „$short”');
        shorts[short] = id;
        expect(short.length, lessThanOrEqualTo(id.name(l).length), reason: '$id');
      }
    });
  }

  test('exemple: variantele aceluiași exercițiu rămân deosebite', () {
    final l = lookupAppLocalizations(const Locale('ro'));
    expect(ExerciseId.cableChestPress.shortName(l), 'Împins la scripete');
    expect(ExerciseId.dumbbellFloorPress.shortName(l), 'Împins de pe podea');
    expect(ExerciseId.inclineDumbbellPress.shortName(l), 'Împins înclinat');
    expect(ExerciseId.dumbbellRomanianDeadlift.shortName(l), 'Îndreptări cu gantere');
    expect(ExerciseId.barbellRomanianDeadlift.shortName(l), 'Îndreptări cu bara');
  });
}
