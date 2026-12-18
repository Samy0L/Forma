import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/start_weight.dart';

void main() {
  group('Epley', () {
    test('1RM = w × (1 + reps / 30)', () {
      expect(StartWeight.oneRepMax(100, 30), 200);
      expect(StartWeight.oneRepMax(60, 0), 60);
      expect(StartWeight.oneRepMax(17.5, 15), closeTo(26.25, 1e-9));
    });
  });

  group('valorile din Forta.dc.html', () {
    test('Presă piept 17,5 kg × 15 → pornești cu 20 kg, maxim ~26,5 kg', () {
      expect(StartWeight.start(weightKg: 17.5, reps: 15, stepKg: LoadKind.machine.stepKg!), 20);
      expect(StartWeight.displayedMax(17.5, 15), 26.5);
    });

    test('Presă picioare 55 kg × 14, pas 5 → 60 kg, maxim ~80,5 kg', () {
      expect(StartWeight.start(weightKg: 55, reps: 14, stepKg: LoadKind.legPress.stepKg!), 60);
      expect(StartWeight.displayedMax(55, 14), 80.5);
    });

    test('Ramat la scripete 22,5 kg × 14 → 25 kg, maxim ~33 kg', () {
      expect(StartWeight.start(weightKg: 22.5, reps: 14, stepKg: LoadKind.cable.stepKg!), 25);
      expect(StartWeight.displayedMax(22.5, 14), 33);
    });

    test('Împins umeri cu gantere 6 kg × 10, pas 2 → 2 × 6 kg', () {
      expect(StartWeight.start(weightKg: 6, reps: 10, stepKg: LoadKind.dumbbellPair.stepKg!), 6);
    });
  });

  group('regula „nu porni sub ce ridici deja”', () {
    test('estimarea sub greutatea actuală → rămâne greutatea actuală', () {
      // 20 × (1 + 1/30) × 0,75 = 15,5 → 15 kg, dar ridici deja 20 kg.
      expect(StartWeight.start(weightKg: 20, reps: 1, stepKg: 2.5), 20);
    });

    test('greutate 0 → start 0', () {
      expect(StartWeight.start(weightKg: 0, reps: 10, stepKg: 2.5), 0);
    });

    test('rezultatul e mereu multiplu de pas sau egal cu greutatea actuală', () {
      for (final kind in LoadKind.values.where((k) => k.isWeighted)) {
        final step = kind.stepKg!;
        for (var w = step; w <= 30 * step; w += step) {
          for (var reps = StartWeight.minReps; reps <= StartWeight.maxReps; reps++) {
            final start = StartWeight.start(weightKg: w, reps: reps, stepKg: step);
            expect(start, greaterThanOrEqualTo(w));
            final steps = start / step;
            expect(steps, closeTo(steps.roundToDouble(), 1e-9), reason: '$kind $w × $reps');
          }
        }
      }
    });
  });

  group('pașii pe echipament (DESIGN.md §5)', () {
    test('aparate și scripete 2,5 kg, presă picioare 5 kg, gantere 2 kg, corp fără pas', () {
      expect(LoadKind.machine.stepKg, 2.5);
      expect(LoadKind.cable.stepKg, 2.5);
      expect(LoadKind.legPress.stepKg, 5);
      expect(LoadKind.dumbbellPair.stepKg, 2);
      expect(LoadKind.dumbbellSingle.stepKg, 2);
      expect(LoadKind.bodyweight.stepKg, isNull);
      expect(LoadKind.bodyweight.isWeighted, isFalse);
    });

    test('stepper-ul nu coboară sub 0 și repetările stau în 1–30', () {
      expect(StartWeight.decrement(2, 2.5), 0);
      expect(StartWeight.decrement(17.5, 2.5), 15);
      expect(StartWeight.clampReps(0), 1);
      expect(StartWeight.clampReps(31), 30);
      expect(StartWeight.clampReps(12), 12);
    });
  });
}
