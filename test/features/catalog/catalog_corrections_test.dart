import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/catalog/domain/catalog_corrections.dart';
import 'package:forma/features/catalog/domain/exercise_key.dart';
import 'package:forma/features/exercise/domain/exercise_media.dart';
import 'package:forma/features/plan/domain/exercise.dart';

Map<String, Object?> _guide(String first) => {
  'steps': [first, 'Doi', 'Trei'],
  'mistake': 'Greșeala',
};

Map<String, Object?> _clip({Object? cues}) => {
  'revision': 1,
  'loop_ms': 8000,
  'reps': 2,
  'up_ms': 1000,
  'down_ms': 2000,
  'first_phase': 'up',
  'cues':
      cues ??
      [
        {'text': 'exhaleOnPush', 'start_ms': 0, 'end_ms': 1000},
      ],
};

CatalogCorrections _parse(List<Object?> exercises, {int version = 3}) =>
    CatalogCorrections.parse({'version': version, 'exercises': exercises});

void main() {
  group('ExerciseKey', () {
    test('id-ul din aplicație scris cu _, și invers', () {
      expect(ExerciseKey.of(ExerciseId.dumbbellShoulderPress), 'dumbbell_shoulder_press');
      expect(ExerciseKey.of(ExerciseId.plank), 'plank');
      expect(ExerciseKey.clipFile(ExerciseId.legPress), 'leg_press.mp4');
      for (final id in ExerciseId.values) {
        expect(ExerciseKey.parse(ExerciseKey.of(id)), id, reason: id.name);
      }
      expect(ExerciseKey.parse('db_shoulder_press'), isNull);
      expect(ExerciseKey.parse('dumbbellShoulderPress'), isNull);
    });

    test('fiecare exercițiu are un nume de fișier diferit, doar cu litere mici, cifre și _', () {
      final keys = {for (final id in ExerciseId.values) ExerciseKey.of(id)};
      expect(keys, hasLength(ExerciseId.values.length));
      for (final k in keys) {
        expect(RegExp(r'^[a-z][a-z0-9_]{1,48}$').hasMatch(k), isTrue, reason: k);
      }
    });
  });

  group('CatalogCorrections.parse', () {
    test('un rând complet: greutatea, seriile, repetările, ghidul, scos, clipul', () {
      final c = _parse([
        {
          'id': 'dumbbell_shoulder_press',
          'guide': {'ro': _guide('Unu'), 'en': _guide('One')},
          'default_load_kg': 4.0,
          'sets': 2,
          'reps': 12,
          'hold_seconds': null,
          'retired': true,
          'clip': _clip(),
        },
      ]);
      expect(c.version, 3);
      final correction = c.exercises[ExerciseId.dumbbellShoulderPress]!;
      expect((correction.defaultLoadKg, correction.sets, correction.dose), (4.0, 2, const RepsDose(12)));
      expect(c.retired, {ExerciseId.dumbbellShoulderPress});
      expect(c.guide(ExerciseId.dumbbellShoulderPress, 'ro')!.steps, ['Unu', 'Doi', 'Trei']);
      expect(c.guide(ExerciseId.dumbbellShoulderPress, 'en')!.mistake, 'Greșeala');
      expect(c.guide(ExerciseId.dumbbellShoulderPress, 'de'), isNull);
      expect(c.clips[ExerciseId.dumbbellShoulderPress]!.cues.single.text, CueText.exhaleOnPush);
    });

    test('un id necunoscut se ignoră; la un id repetat rămâne primul rând', () {
      final c = _parse([
        {'id': 'barbell_back_squat', 'sets': 2},
        {'id': 'leg_press', 'sets': 2},
        {'id': 'leg_press', 'sets': 4},
        {'id': 42, 'sets': 4},
        'nu e un obiect',
      ]);
      expect(c.exercises.keys, [ExerciseId.legPress]);
      expect(c.exercises[ExerciseId.legPress]!.sets, 2);
    });

    test('greutatea: peste 0, cel mult 200 kg, multiplu de pas, doar cu greutăți', () {
      double? load(String id, Object? kg) => _parse([
        {'id': id, 'default_load_kg': kg},
      ]).exercises[ExerciseKey.parse(id)]?.defaultLoadKg;
      expect(load('leg_press', 45), 45.0);
      expect(load('leg_press', 47.5), isNull, reason: 'presa de picioare crește din 5 în 5 kg');
      expect(load('machine_chest_press', 17.5), 17.5);
      expect(load('leg_press', 0), isNull);
      expect(load('leg_press', -5), isNull);
      expect(load('leg_press', 205), isNull);
      expect(load('leg_press', '45'), isNull);
      expect(load('plank', 5), isNull, reason: 'greutatea corpului rămâne fără kg');
    });

    test('seriile 1–6; repetările doar la exercițiile cu repetări, secundele doar la mențineri', () {
      final c = _parse([
        {'id': 'leg_press', 'sets': 7, 'reps': 31},
        {'id': 'goblet_squat', 'sets': 0, 'hold_seconds': 30},
        {'id': 'plank', 'sets': 2, 'hold_seconds': 45, 'reps': 10},
        {'id': 'side_plank', 'hold_seconds': 4},
      ]);
      expect(c.exercises.containsKey(ExerciseId.legPress), isFalse);
      expect(c.exercises.containsKey(ExerciseId.gobletSquat), isFalse);
      expect(c.exercises.containsKey(ExerciseId.sidePlank), isFalse);
      final plank = c.exercises[ExerciseId.plank]!;
      expect((plank.sets, plank.dose), (2, const HoldDose(45)));
    });

    test('ghidul se validează pe fiecare limbă', () {
      final c = _parse([
        {
          'id': 'plank',
          'guide': {
            'ro': _guide('Unu'),
            'en': {
              'steps': ['One', 'Two'],
              'mistake': 'M',
            },
          },
        },
        {
          'id': 'leg_press',
          'guide': {'fr': _guide('Un')},
        },
        {
          'id': 'goblet_squat',
          'guide': {
            'ro': {
              'steps': ['a', ' ', 'c'],
              'mistake': 'd',
            },
          },
        },
        {
          'id': 'dead_bug',
          'guide': {
            'ro': {..._guide('Unu'), 'extra': 1},
          },
        },
        {
          'id': 'cat_cow',
          'guide': {
            'ro': {
              'steps': ['a', 'b', 'c'],
              'mistake': 'x' * 301,
            },
          },
        },
      ]);
      expect(c.guide(ExerciseId.plank, 'ro'), isNotNull);
      expect(c.guide(ExerciseId.plank, 'en'), isNull, reason: 'doar 2 pași');
      expect(c.guides.keys, [ExerciseId.plank]);
    });

    test('textele ghidului se curăță de spații', () {
      final c = _parse([
        {
          'id': 'plank',
          'guide': {'ro': _guide('  Unu  ')},
        },
      ]);
      expect(c.guide(ExerciseId.plank, 'ro')!.steps.first, 'Unu');
    });

    test('un clip nevalid se ignoră, iar restul rândului se aplică', () {
      final c = _parse([
        {
          'id': 'leg_press',
          'sets': 2,
          'clip': _clip(
            cues: [
              {'text': 'nuExista', 'start_ms': 0, 'end_ms': 900},
            ],
          ),
        },
      ]);
      expect(c.clips, isEmpty);
      expect(c.exercises[ExerciseId.legPress]!.sets, 2);
    });

    test('„scos” doar cu true; un rând fără nimic de aplicat nu lasă corectură', () {
      final c = _parse([
        {'id': 'leg_press', 'retired': 'da'},
        {'id': 'plank', 'retired': false},
      ]);
      expect(c.retired, isEmpty);
      expect(c.exercises, isEmpty);
    });

    test('forma de ansamblu greșită aruncă FormatException', () {
      expect(() => CatalogCorrections.parse({'exercises': []}), throwsFormatException);
      expect(() => CatalogCorrections.parse({'version': -1, 'exercises': []}), throwsFormatException);
      expect(() => CatalogCorrections.parse({'version': 2}), throwsFormatException);
      expect(() => CatalogCorrections.parse({'version': 2, 'unchanged': true}), throwsFormatException);
      expect(CatalogCorrections.parse({'version': 0, 'exercises': []}).exercises, isEmpty);
    });

    test('versionOf citește versiunea fără să valideze restul', () {
      expect(CatalogCorrections.versionOf({'version': 7}), 7);
      expect(CatalogCorrections.versionOf({'version': '7'}), 0);
      expect(CatalogCorrections.versionOf({}), 0);
    });
  });
}
