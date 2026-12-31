import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/exercise/domain/exercise_media.dart';
import 'package:forma/features/exercise/domain/exercise_media_catalog.dart';
import 'package:forma/features/exercise/presentation/exercise_l10n.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/l10n/app_localizations.dart';

void main() {
  group('ExerciseMediaCatalog', () {
    test('fiecare exercițiu are date pentru player: poziție și indicații în buclă', () {
      for (final id in ExerciseId.values) {
        final media = ExerciseMediaCatalog.of(id);
        expect(media.exercise, id);
        expect(media.cues, isNotEmpty, reason: id.name);
      }
    });

    test('împins umeri: manechinul și indicațiile din Exercitiu.dc.html', () {
      final media = ExerciseMediaCatalog.of(ExerciseId.dumbbellShoulderPress);
      expect(media.animation, isA<MannequinSource>());
      expect(media.position, ExercisePosition.standing);
      expect(media.cues.map((c) => c.text), [CueText.elbowsUnderWrists, CueText.armsNearlyVertical]);
      final vertical = media.cues[1].timing as WindowTiming;
      expect(vertical.start, const Duration(milliseconds: 750));
      expect(vertical.end, const Duration(milliseconds: 1500));
      expect(media.angles.single.degrees, 90);
    });

    test('ramatul la aparat e în picioare, cu pieptul pe pernă, ca aparatul din imagine', () {
      expect(ExerciseMediaCatalog.of(ExerciseId.machineRow).position, ExercisePosition.standing);
    });

    test('celelalte exerciții: silueta, cu o indicație la urcare și una la coborâre', () {
      for (final id in ExerciseId.values.where((id) => id != ExerciseId.dumbbellShoulderPress)) {
        final media = ExerciseMediaCatalog.of(id);
        expect(media.animation, isA<SilhouetteSource>(), reason: id.name);
        expect(media.cues.map((c) => (c.timing as PhaseTiming).phase), [LoopPhase.up, LoopPhase.down]);
      }
    });
  });

  group('ghidurile', () {
    for (final locale in AppLocalizations.supportedLocales) {
      test('în ${locale.languageCode}: 3 pași și greșeala frecventă pentru fiecare exercițiu', () {
        final l = lookupAppLocalizations(locale);
        final mistakes = <String>{};
        for (final id in ExerciseId.values) {
          final guide = id.guide(l);
          expect(guide.steps, hasLength(3), reason: id.name);
          expect(guide.steps.every((s) => s.trim().length > 10 && s.endsWith('.')), isTrue, reason: id.name);
          // Greșeala urmează după „Greșeală frecventă:”, deci începe cu literă mică.
          expect(guide.mistake[0], guide.mistake[0].toLowerCase(), reason: id.name);
          expect(guide.mistake.endsWith('.'), isTrue, reason: id.name);
          mistakes.add('${id.name}: ${guide.mistake}');
        }
        expect(mistakes, hasLength(ExerciseId.values.length));
      });

      test('în ${locale.languageCode}: indicațiile au două rânduri, pozițiile și mușchii au nume', () {
        final l = lookupAppLocalizations(locale);
        for (final cue in CueText.values) {
          expect(cue.label(l).split('\n'), hasLength(2), reason: cue.name);
        }
        expect(ExercisePosition.values.map((p) => p.label(l)).toSet(), hasLength(ExercisePosition.values.length));
      });
    }

    test('textul din design pentru împins umeri', () {
      final guide = ExerciseId.dumbbellShoulderPress.guide(lookupAppLocalizations(const Locale('ro')));
      expect(guide.steps, [
        'Ține ganterele la nivelul urechilor, cu coatele sub încheieturi.',
        'Împinge deasupra capului într-o secundă, până aproape de vertical.',
        'Coboară controlat în 2 secunde, până la 90° la cot.',
      ]);
      expect(guide.mistake, 'arcuiești spatele. Strânge abdomenul.');
    });
  });
}
