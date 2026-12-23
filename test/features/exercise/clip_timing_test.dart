import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/exercise/domain/clip_timing.dart';
import 'package:forma/features/exercise/domain/exercise_media.dart';

Map<String, Object?> _clip([Map<String, Object?> changes = const {}]) => {
  'revision': 2,
  'loop_ms': 8000,
  'reps': 2,
  'up_ms': 1000,
  'down_ms': 2000,
  'first_phase': 'down',
  'cues': [
    {'text': 'controlDown', 'start_ms': 400, 'end_ms': 2000},
    {'text': 'exhaleOnPush', 'start_ms': 7600, 'end_ms': 400},
  ],
  ...changes,
};

void main() {
  test('datele valide: bucla, repetările, tempo-ul, faza de început și indicațiile', () {
    final clip = ClipTiming.parse(_clip())!;
    expect(clip.revision, 2);
    expect(clip.loop, const Duration(seconds: 8));
    expect(clip.reps, 2);
    expect(clip.slot, const Duration(seconds: 4));
    expect((clip.up, clip.down), (const Duration(seconds: 1), const Duration(seconds: 2)));
    expect(clip.firstPhase, LoopPhase.down);
    expect(clip.cues, [
      const ClipCue(CueText.controlDown, Duration(milliseconds: 400), Duration(seconds: 2)),
      const ClipCue(CueText.exhaleOnPush, Duration(milliseconds: 7600), Duration(milliseconds: 400)),
    ]);
  });

  test('numerele întregi pot veni și ca 8000.0', () {
    expect(ClipTiming.parse(_clip({'loop_ms': 8000.0}))?.loop, const Duration(seconds: 8));
    expect(ClipTiming.parse(_clip({'loop_ms': 8000.5})), isNull);
  });

  final invalid = <String, Map<String, Object?>>{
    'fără revizie': {'revision': null},
    'revizia 0': {'revision': 0},
    'bucla prea scurtă': {'loop_ms': 1999},
    'bucla prea lungă': {'loop_ms': 20001},
    'zero repetări': {'reps': 0},
    'prea multe repetări': {'reps': 11},
    'faza sus prea scurtă': {'up_ms': 100},
    'faza jos prea lungă': {'down_ms': 10001},
    'repetările nu încap în buclă': {'reps': 3},
    'faza de început necunoscută': {'first_phase': 'sideways'},
    'indicațiile nu sunt o listă': {'cues': 'controlDown'},
    'prea multe indicații': {
      'cues': [
        for (var i = 0; i < 9; i++) {'text': 'coreTight', 'start_ms': i * 100, 'end_ms': i * 100 + 50},
      ],
    },
    'o cheie pe care aplicația n-o are': {
      'cues': [
        {'text': 'keepSmiling', 'start_ms': 0, 'end_ms': 900},
      ],
    },
    'o indicație după capătul buclei': {
      'cues': [
        {'text': 'coreTight', 'start_ms': 0, 'end_ms': 8001},
      ],
    },
    'un început negativ': {
      'cues': [
        {'text': 'coreTight', 'start_ms': -1, 'end_ms': 900},
      ],
    },
    'un interval gol': {
      'cues': [
        {'text': 'coreTight', 'start_ms': 500, 'end_ms': 500},
      ],
    },
    'două indicații în același timp': {
      'cues': [
        {'text': 'coreTight', 'start_ms': 0, 'end_ms': 1000},
        {'text': 'chestUp', 'start_ms': 900, 'end_ms': 2000},
      ],
    },
    'o indicație peste capătul buclei suprapusă peste alta': {
      'cues': [
        {'text': 'coreTight', 'start_ms': 7000, 'end_ms': 500},
        {'text': 'chestUp', 'start_ms': 200, 'end_ms': 900},
      ],
    },
    'un câmp în plus la indicație': {
      'cues': [
        {'text': 'coreTight', 'start_ms': 0, 'end_ms': 900, 'x': 1},
      ],
    },
  };
  for (final MapEntry(key: reason, value: changes) in invalid.entries) {
    test('nevalid: $reason', () => expect(ClipTiming.parse(_clip(changes)), isNull));
  }

  test('nu e un obiect', () {
    expect(ClipTiming.parse(null), isNull);
    expect(ClipTiming.parse([1, 2]), isNull);
  });

  test('o indicație poate trece peste capătul buclei și poate atinge capetele', () {
    final clip = ClipTiming.parse(
      _clip({
        'cues': [
          {'text': 'coreTight', 'start_ms': 8000, 'end_ms': 0},
        ],
      }),
    );
    expect(clip, isNotNull);
  });
}
