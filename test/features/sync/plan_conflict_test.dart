import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/domain/plan_usage.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

/// „Ai două planuri” (Etapa 12F, AduPlanul.dc.html, DESIGN-ajustari.md §3): planul și programul se
/// compară cu amprentele de la ultima sincronizare.
void main() {
  const codecs = AppHealthCodecs();
  final phonePlan = designSavedPlan();
  final otherPlan = SavedPlan(
    input: designInput(profile: EquipmentProfileKind.home, days: {Weekday.tuesday, Weekday.thursday}),
    variant: 0,
    startedOn: DateTime(2026, 12, 1),
  );
  final schedule = ScheduleChanges(skips: {DateTime(2026, 12, 16)});
  final otherSchedule = ScheduleChanges(skips: {DateTime(2026, 12, 15)});
  final done = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1');
  final savedAt = DateTime(2026, 12, 15, 20);

  RemoteDocument planDoc(SavedPlan plan, {int? version}) => RemoteDocument(
    schemaVersion: version ?? codecs.planVersion,
    payload: codecs.encodePlan(plan),
    updatedAt: savedAt,
  );
  RemoteDocument scheduleDoc(ScheduleChanges changes) =>
      RemoteDocument(schemaVersion: codecs.scheduleVersion, payload: codecs.encodeSchedule(changes));
  String planPrint(SavedPlan plan) => planDoc(plan).fingerprint;
  String schedulePrint(ScheduleChanges changes) => scheduleDoc(changes).fingerprint;

  HealthSyncActions run({
    SavedPlan? local,
    ScheduleChanges? localSchedule,
    required RemoteSnapshot remote,
    SyncBase base = SyncBase.none,
    WorkoutHistory? history,
  }) => HealthSyncPlanner.plan(
    localPlan: local ?? phonePlan,
    localSchedule: localSchedule ?? schedule,
    localHistory: history ?? WorkoutHistory([done]),
    remote: remote,
    codecs: codecs,
    base: base,
  );

  test('aceleași planuri: nimic de trimis, amprentele se țin minte', () {
    final a = run(remote: RemoteSnapshot(plan: planDoc(phonePlan), schedule: scheduleDoc(schedule)));
    expect(a.uploadPlan, isNull);
    expect(a.uploadSchedule, isNull);
    expect(a.conflict, isNull);
    expect(a.base, SyncBase(plan: planPrint(phonePlan), schedule: schedulePrint(schedule)));
  });

  test('s-a schimbat doar telefonul: planul se trimite', () {
    final a = run(
      remote: RemoteSnapshot(plan: planDoc(otherPlan), schedule: scheduleDoc(schedule)),
      base: SyncBase(plan: planPrint(otherPlan), schedule: schedulePrint(schedule)),
    );
    expect(a.uploadPlan, isNotNull);
    expect(a.restorePlan, isNull);
    expect(a.conflict, isNull);
    expect(a.base.plan, planPrint(phonePlan));
  });

  test('s-a schimbat doar contul (alt telefon): planul și programul vin din cont', () {
    final a = run(
      remote: RemoteSnapshot(plan: planDoc(otherPlan), schedule: scheduleDoc(otherSchedule)),
      base: SyncBase(plan: planPrint(phonePlan), schedule: schedulePrint(schedule)),
    );
    expect(a.restorePlan?.input.days, {Weekday.tuesday, Weekday.thursday});
    expect(a.restoreSchedule, otherSchedule);
    expect(a.uploadPlan, isNull);
    expect(a.uploadSchedule, isNull);
    expect(a.conflict, isNull);
    expect(a.base, SyncBase(plan: planPrint(otherPlan), schedule: schedulePrint(otherSchedule)));
  });

  test('s-au schimbat amândouă: „Ai două planuri”; nimic nu se suprascrie, antrenamentele merg mai departe', () {
    final a = run(
      remote: RemoteSnapshot(plan: planDoc(otherPlan), schedule: scheduleDoc(otherSchedule)),
      base: const SyncBase(plan: 'vechi', schedule: 'vechi'),
    );
    expect(a.conflict, isNotNull);
    expect(a.conflict!.remotePlan.input.profile, EquipmentProfileKind.home);
    expect(a.conflict!.remoteSchedule, otherSchedule);
    expect(a.conflict!.savedAt, savedAt);
    expect(a.uploadPlan, isNull);
    expect(a.uploadSchedule, isNull);
    expect(a.restorePlan, isNull);
    expect(a.restoreSchedule, isNull);
    expect(a.base, const SyncBase(plan: 'vechi', schedule: 'vechi'), reason: 'amprentele rămân până la alegere');
    expect(a.uploadWorkouts.map((u) => u.log.id), ['w1']);
  });

  test('telefonul nu s-a mai sincronizat cu acest cont (fără amprente) și planurile diferă: „Ai două planuri”', () {
    final a = run(remote: RemoteSnapshot(plan: planDoc(otherPlan), schedule: scheduleDoc(otherSchedule)));
    expect(a.conflict, isNotNull);
    expect(a.uploadPlan, isNull);
  });

  test('planul din cont scris de o versiune mai nouă: nici nu se citește, nici nu se suprascrie', () {
    final a = run(
      remote: RemoteSnapshot(
        plan: planDoc(otherPlan, version: codecs.planVersion + 1),
        schedule: scheduleDoc(otherSchedule),
      ),
      base: const SyncBase(plan: 'vechi', schedule: 'vechi'),
    );
    expect(a.conflict, isNull);
    expect(a.uploadPlan, isNull);
    expect(a.uploadSchedule, isNull);
    expect(a.restorePlan, isNull);
    expect(a.base, const SyncBase(plan: 'vechi', schedule: 'vechi'));
  });

  test('programul: schimbat doar în cont se aduce; schimbat pe ambele câștigă telefonul', () {
    final remote = RemoteSnapshot(plan: planDoc(phonePlan), schedule: scheduleDoc(otherSchedule));
    final pulled = run(remote: remote, base: SyncBase(plan: planPrint(phonePlan), schedule: schedulePrint(schedule)));
    expect(pulled.restoreSchedule, otherSchedule);
    expect(pulled.uploadSchedule, isNull);
    expect(pulled.base.schedule, schedulePrint(otherSchedule));

    final both = run(remote: remote, base: SyncBase(plan: planPrint(phonePlan), schedule: 'vechi'));
    expect(both.restoreSchedule, isNull);
    expect(both.uploadSchedule, isNotNull);
    expect(both.base.schedule, schedulePrint(schedule));
  });

  group('PlanUsage', () {
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 2), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'a'),
      workoutOn(DateTime(2026, 12, 9), [exerciseLog(ExerciseId.legPress, weightKg: 45)], id: 'b'),
      workoutOn(DateTime(2026, 12, 15), [exerciseLog(ExerciseId.legPress, weightKg: 50)], id: 'c'),
      workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress)], id: 'open', open: true),
    ]);

    test('antrenamentele terminate, recordurile și ultimul antrenament de la începutul planului', () {
      final usage = PlanUsage.of(otherPlan, history);
      expect(usage.workouts, 3);
      expect(usage.records, 2);
      expect(usage.lastWorkout, DateTime(2026, 12, 15));
      final fresh = PlanUsage.of(designSavedPlan(startedOn: DateTime(2026, 12, 18)), history);
      expect(fresh.workouts, 0, reason: 'antrenamentul deschis nu contează');
      expect(fresh.lastWorkout, isNull);
    });

    test('implicit: planul cu mai multe antrenamente; la egalitate, cel de pe telefon', () {
      const none = PlanUsage(workouts: 0, records: 0);
      const some = PlanUsage(workouts: 9, records: 3);
      expect(PlanUsage.preferAccount(some, none), isTrue);
      expect(PlanUsage.preferAccount(none, some), isFalse);
      expect(PlanUsage.preferAccount(some, some), isFalse);
    });
  });
}
