import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/data/saved_plan_codec.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  const codecs = AppHealthCodecs();
  final plan = designSavedPlan();
  final schedule = ScheduleChanges(skips: {DateTime(2026, 12, 16)});
  final done = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 12)], id: 'w1');
  final open = workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress)], id: 'w2', open: true);

  RemoteSnapshot snapshotOf(HealthSyncActions a) => RemoteSnapshot(
    plan: RemoteDocument(schemaVersion: codecs.planVersion, payload: a.uploadPlan!),
    schedule: RemoteDocument(schemaVersion: codecs.scheduleVersion, payload: a.uploadSchedule!),
    workoutHashes: {for (final u in a.uploadWorkouts) u.log.id: u.hash},
  );

  test('contul gol: telefonul trimite planul, programul și doar antrenamentele terminate', () {
    final a = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule,
      localHistory: WorkoutHistory([done, open]),
      remote: RemoteSnapshot.empty,
      codecs: codecs,
    );
    expect(a.restorePlan, isNull);
    expect(a.uploadPlan, isNotNull);
    expect(a.uploadSchedule, isNotNull);
    expect(a.uploadWorkouts.map((u) => u.log.id), ['w1']);
    expect(a.downloadWorkouts, isEmpty);
  });

  test('aceleași date: nu pleacă nimic, oricum ar fi ordonate cheile pe server', () {
    final first = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule,
      localHistory: WorkoutHistory([done]),
      remote: RemoteSnapshot.empty,
      codecs: codecs,
    );
    final reordered = RemoteSnapshot(
      plan: RemoteDocument(
        schemaVersion: codecs.planVersion,
        payload: Map.fromEntries(first.uploadPlan!.entries.toList().reversed),
      ),
      schedule: snapshotOf(first).schedule,
      workoutHashes: snapshotOf(first).workoutHashes,
    );
    final again = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule,
      localHistory: WorkoutHistory([done]),
      remote: reordered,
      codecs: codecs,
    );
    expect(again.isEmpty, isTrue);
  });

  test('o schimbare pe telefon (sau o versiune veche în cont) se trimite din nou', () {
    final first = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule,
      localHistory: WorkoutHistory([done]),
      remote: RemoteSnapshot.empty,
      codecs: codecs,
    );
    final remote = snapshotOf(first);
    final edited = done.copyWith(exercises: [exerciseLog(ExerciseId.legPress, weightKg: 14)]);
    final a = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule.withSkip(DateTime(2026, 12, 18)),
      localHistory: WorkoutHistory([edited]),
      remote: RemoteSnapshot(
        plan: RemoteDocument(schemaVersion: codecs.planVersion - 1, payload: remote.plan!.payload),
        schedule: remote.schedule,
        workoutHashes: remote.workoutHashes,
      ),
      codecs: codecs,
    );
    expect(a.uploadPlan, isNotNull);
    expect(a.uploadSchedule, isNotNull);
    expect(a.uploadWorkouts.map((u) => u.log.id), ['w1']);
  });

  test('telefon nou: planul și programul vin din cont, antrenamentele lipsă se aduc', () {
    final first = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: schedule,
      localHistory: WorkoutHistory([done]),
      remote: RemoteSnapshot.empty,
      codecs: codecs,
    );
    final a = HealthSyncPlanner.plan(
      localPlan: null,
      localSchedule: ScheduleChanges.none,
      localHistory: WorkoutHistory.empty,
      remote: snapshotOf(first),
      codecs: codecs,
    );
    expect(a.restorePlan?.startedOn, plan.startedOn);
    expect(a.restoreSchedule?.skips, schedule.skips);
    expect(a.uploadPlan, isNull);
    expect(a.uploadSchedule, isNull);
    expect(a.downloadWorkouts, ['w1']);
  });

  test('un plan scris de o versiune mai nouă a aplicației (sau stricat) nu se restaurează', () {
    for (final document in [
      RemoteDocument(schemaVersion: SavedPlanCodec.schemaVersion + 1, payload: SavedPlanCodec.encode(plan)),
      const RemoteDocument(schemaVersion: SavedPlanCodec.schemaVersion, payload: {'input': 'stricat'}),
    ]) {
      final a = HealthSyncPlanner.plan(
        localPlan: null,
        localSchedule: ScheduleChanges.none,
        localHistory: WorkoutHistory.empty,
        remote: RemoteSnapshot(plan: document),
        codecs: codecs,
      );
      expect(a.restorePlan, isNull);
      expect(a.restoreSchedule, isNull);
      expect(a.uploadPlan, isNull);
    }
  });

  test('antrenamentele se unesc: nu se șterge nimic, nici pe telefon, nici în cont', () {
    final a = HealthSyncPlanner.plan(
      localPlan: plan,
      localSchedule: ScheduleChanges.none,
      localHistory: WorkoutHistory([done]),
      remote: const RemoteSnapshot(workoutHashes: {'w0': 'abc'}),
      codecs: codecs,
    );
    expect(a.downloadWorkouts, ['w0']);
    expect(a.uploadWorkouts.map((u) => u.log.id), ['w1']);
  });

  test('amprenta nu depinde de ordinea cheilor', () {
    expect(
      HealthSyncPlanner.fingerprint({
        'a': 1,
        'b': [
          1,
          {'y': 2, 'x': 3},
        ],
      }),
      HealthSyncPlanner.fingerprint({
        'b': [
          1,
          {'x': 3, 'y': 2},
        ],
        'a': 1,
      }),
    );
    expect(HealthSyncPlanner.fingerprint({'a': 1}), isNot(HealthSyncPlanner.fingerprint({'a': 2})));
    expect(
      HealthSyncPlanner.canonicalJson({'kg': 12.0, 'x': 2.5}),
      HealthSyncPlanner.canonicalJson({'x': 2.5, 'kg': 12}),
    );
  });
}
