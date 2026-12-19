import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/progress/domain/progress_summary.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

/// Istoricul din spatele Progres.dc.html: decembrie cu 6 antrenamente (2, 4, 7, 11, 14, 16),
/// recordurile din design (ramat +7,5 kg pe 7, presă piept +5 kg pe 14, presă picioare +15 kg
/// pe 16) și 4 săptămâni la rând.
WorkoutHistory progressHistory() => WorkoutHistory([
  workoutOn(DateTime(2026, 11, 25), [
    exerciseLog(ExerciseId.machineChestPress, weightKg: 15),
    exerciseLog(ExerciseId.legPress, weightKg: 55),
    exerciseLog(ExerciseId.seatedCableRow, weightKg: 22.5),
  ]),
  workoutOn(DateTime(2026, 12, 2), [
    exerciseLog(ExerciseId.machineChestPress, weightKg: 15),
    exerciseLog(ExerciseId.legPress, weightKg: 55),
  ]),
  workoutOn(DateTime(2026, 12, 4), [exerciseLog(ExerciseId.seatedCableRow, weightKg: 22.5)]),
  workoutOn(DateTime(2026, 12, 7), [exerciseLog(ExerciseId.seatedCableRow, weightKg: 30)]),
  workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.machineChestPress, weightKg: 15)]),
  workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]),
  workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 70)]),
]);

void main() {
  final saved = designSavedPlan(startedOn: DateTime(2026, 11, 23));
  final now = DateTime(2026, 12, 18, 9, 30);

  ProgressSummary compute({DateTime? month, WorkoutHistory? history, DateTime? at, SavedPlan? savedPlan}) {
    final s = savedPlan ?? saved;
    return ProgressSummary.compute(
      saved: s,
      plan: s.generate(),
      history: history ?? progressHistory(),
      month: month ?? at ?? now,
      now: at ?? now,
    );
  }

  List<int> dayNumbers(Iterable<CalendarDay> days) => [for (final d in days) d.date.day];

  group('ecranul din design (vineri, 18 decembrie 2026)', () {
    final summary = compute();

    test('statisticile: 6 antrenamente, 4 săpt. la rând, 3 recorduri noi', () {
      expect(summary.month, DateTime(2026, 12));
      expect(summary.workouts, 6);
      expect(summary.streakWeeks, 4);
      expect(summary.newRecords, 3);
    });

    test('calendarul: făcut, azi și planificat ca în design', () {
      expect(dayNumbers(summary.days.where((d) => d.done)), [2, 4, 7, 11, 14, 16]);
      expect(dayNumbers(summary.days.where((d) => d.isToday)), [18]);
      expect(dayNumbers(summary.days.where((d) => d.planned)), [21, 23, 25, 28, 30]);
      // Zilele ratate din trecut (miercuri, 9) nu se marchează; azi nu e „planificat”.
      expect(summary.days[8].planned || summary.days[8].done, isFalse);
      expect(summary.days[17].planned, isFalse);
      expect(dayNumbers(summary.days.where((d) => d.isFuture)), [for (var d = 19; d <= 31; d++) d]);
    });

    test('grila începe lunea: 1 decembrie e marți, deci o celulă goală; 5 rânduri', () {
      expect(summary.leadingBlanks, 1);
      final cells = summary.cells;
      expect(cells.length, 35);
      expect(cells.first, isNull);
      expect(cells[1]!.date, DateTime(2026, 12, 1));
      expect(cells.skip(32), everyElement(isNull));
    });

    test('ziua făcută deschide antrenamentul ei', () {
      final day = summary.days[15];
      expect(progressHistory().byId(day.workoutId!)!.startedAt.day, 16);
    });

    test('recordurile personale: actuale, cel mai recent primul, cu „+X kg” față de cel anterior', () {
      expect(summary.records.map((r) => (r.exercise, r.on.day, r.weightKg, r.weightDeltaKg)), [
        (ExerciseId.legPress, 16, 70, 15),
        (ExerciseId.machineChestPress, 14, 20, 5),
        (ExerciseId.seatedCableRow, 7, 30, 7.5),
      ]);
    });
  });

  group('navigarea între luni', () {
    test('de la luna în care a început planul până la luna de după cea curentă', () {
      final summary = compute();
      expect((summary.firstMonth, summary.lastMonth), (DateTime(2026, 11), DateTime(2027)));
      expect((summary.hasPrevious, summary.hasNext), (true, true));
      expect((summary.previousMonth, summary.nextMonth), (DateTime(2026, 11), DateTime(2027)));
    });

    test('o lună în afara limitelor se aduce la cea mai apropiată', () {
      expect(compute(month: DateTime(2026, 6, 10)).month, DateTime(2026, 11));
      expect(compute(month: DateTime(2027, 5)).month, DateTime(2027));
      expect(compute(month: DateTime(2026, 11)).hasPrevious, isFalse);
      expect(compute(month: DateTime(2027)).hasNext, isFalse);
    });

    test('un antrenament mai vechi decât planul mută prima lună mai devreme', () {
      final history = progressHistory().upsert(
        workoutOn(DateTime(2026, 10, 30), [exerciseLog(ExerciseId.legPress, weightKg: 50)], id: 'octombrie'),
      );
      expect(compute(history: history).firstMonth, DateTime(2026, 10));
    });

    test('fără istoric: doar luna planului și luna următoare', () {
      final fresh = designSavedPlan(startedOn: DateTime(2026, 12, 14));
      final summary = compute(history: WorkoutHistory.empty, savedPlan: fresh);
      expect((summary.firstMonth, summary.hasPrevious), (DateTime(2026, 12), false));
      expect((summary.workouts, summary.newRecords, summary.streakWeeks), (0, 0, 0));
      expect(summary.records, isEmpty);
    });
  });

  group('alte luni', () {
    test('noiembrie: antrenamentele și recordurile lunii; seria rămâne cea de azi; fără „azi”', () {
      final summary = compute(month: DateTime(2026, 11));
      expect(summary.workouts, 1);
      expect(summary.newRecords, 0);
      expect(summary.streakWeeks, 4);
      expect(summary.days.where((d) => d.isToday || d.planned || d.isFuture), isEmpty);
      // 1 noiembrie 2026 e duminică: 6 celule goale, 6 rânduri.
      expect((summary.leadingBlanks, summary.cells.length), (6, 42));
    });

    test('ianuarie (luna următoare): toate zilele sunt viitoare, Lu/Mi/Vi planificate', () {
      final summary = compute(month: DateTime(2027));
      expect(summary.workouts, 0);
      expect(summary.days.every((d) => d.isFuture && !d.done), isTrue);
      expect(dayNumbers(summary.days.where((d) => d.planned)).take(4), [1, 4, 6, 8]);
    });

    test('februarie are 28 sau 29 de zile', () {
      final saved2028 = designSavedPlan(startedOn: DateTime(2028, 1, 10));
      expect(compute(savedPlan: saved2028, history: WorkoutHistory.empty, at: DateTime(2028, 2, 3)).days.length, 29);
      final saved2027 = designSavedPlan(startedOn: DateTime(2027, 1, 10));
      expect(compute(savedPlan: saved2027, history: WorkoutHistory.empty, at: DateTime(2027, 2, 3)).days.length, 28);
    });

    test('luna cu trecerea la ora de vară: zilele sunt consecutive, iar ziua schimbării e marcată', () {
      final history = WorkoutHistory([
        workoutOn(DateTime(2027, 3, 26), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
        workoutOn(DateTime(2027, 3, 28), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
        workoutOn(DateTime(2027, 3, 29), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
      ]);
      final summary = compute(
        savedPlan: designSavedPlan(startedOn: DateTime(2027, 3, 1)),
        history: history,
        month: DateTime(2027, 3),
        at: DateTime(2027, 4, 2),
      );
      expect(dayNumbers(summary.days), [for (var d = 1; d <= 31; d++) d]);
      expect(dayNumbers(summary.days.where((d) => d.done)), [26, 28, 29]);
    });
  });

  test('antrenamentele deschise sau fără serii nu sunt „făcute”; două în aceeași zi contează ambele', () {
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.legPress, weightKg: 60)], id: 'dimineața'),
      workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.plank)], id: 'seara'),
      workoutOn(DateTime(2026, 12, 3), [exerciseLog(ExerciseId.legPress, weightKg: 60)], open: true),
      workoutOn(DateTime(2026, 12, 5), [exerciseLog(ExerciseId.legPress, amounts: const [])]),
    ]);
    final summary = compute(history: history);
    expect(dayNumbers(summary.days.where((d) => d.done)), [1]);
    expect(summary.workouts, 2);
  });

  test('azi, după antrenament: ziua e „făcută” (și rămâne azi)', () {
    final history = progressHistory().upsert(
      workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress, weightKg: 70)], id: 'azi'),
    );
    final today = compute(history: history).days[17];
    expect((today.isToday, today.done, today.workoutId), (true, true, 'azi'));
  });
}
