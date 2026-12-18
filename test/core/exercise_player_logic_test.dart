import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/widgets/exercise_player/exercise_animation.dart';
import 'package:forma/core/widgets/exercise_player/shoulder_press_mannequin.dart';

void main() {
  const tempo = PlayerTempo(up: Duration(seconds: 1), down: Duration(seconds: 2));

  test('tempo-ul din design: buclă de 3 s, faza sus = o treime', () {
    expect(tempo.total, const Duration(seconds: 3));
    expect(tempo.upFraction, closeTo(1 / 3, 1e-9));
  });

  group('PlayerWindow', () {
    test('interval normal [0.75 s, 1.5 s)', () {
      const w = PlayerWindow(Duration(milliseconds: 750), Duration(milliseconds: 1500));
      expect(w.contains(const Duration(milliseconds: 749)), isFalse);
      expect(w.contains(const Duration(milliseconds: 750)), isTrue);
      expect(w.contains(const Duration(milliseconds: 1499)), isTrue);
      expect(w.contains(const Duration(milliseconds: 1500)), isFalse);
    });

    test('interval peste capătul buclei [2.7 s, 3 s) ∪ [0, 0.24 s)', () {
      const w = PlayerWindow(Duration(milliseconds: 2700), Duration(milliseconds: 240));
      expect(w.contains(Duration.zero), isTrue);
      expect(w.contains(const Duration(milliseconds: 239)), isTrue);
      expect(w.contains(const Duration(milliseconds: 240)), isFalse);
      expect(w.contains(const Duration(milliseconds: 1500)), isFalse);
      expect(w.contains(const Duration(milliseconds: 2700)), isTrue);
      expect(w.contains(const Duration(milliseconds: 2999)), isTrue);
    });
  });

  group('mișcarea manechinului', () {
    final up = tempo.upFraction;

    test('pornește jos, ajunge sus la finalul fazei sus, revine jos', () {
      expect(mannequinLift(0, up), closeTo(0, 1e-9));
      expect(mannequinLift(up, up), closeTo(1, 1e-9));
      expect(mannequinLift(1, up), closeTo(0, 1e-9));
    });

    test('easing-ul e monoton pe fiecare fază', () {
      var prev = -1.0;
      for (var t = 0.0; t <= up; t += up / 20) {
        final v = mannequinLift(t, up);
        expect(v, greaterThanOrEqualTo(prev - 1e-9));
        prev = v;
      }
      prev = 2;
      for (var t = up; t <= 1; t += (1 - up) / 20) {
        final v = mannequinLift(t, up);
        expect(v, lessThanOrEqualTo(prev + 1e-9));
        prev = v;
      }
    });

    test('mușchii pulsează 0.45 → 1 → 0.45, cu vârful la finalul fazei sus', () {
      expect(musclePulse(0, up), closeTo(0.45, 1e-9));
      expect(musclePulse(up, up), closeTo(1, 1e-9));
      expect(musclePulse(1, up), closeTo(0.45, 1e-9));
    });
  });
}
