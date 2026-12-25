import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/domain/plan_redo.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/plan_replacements.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

/// „Refă planul” (Etapa 12E, RefaPlanul.dc.html, DESIGN-ajustari.md §2).
void main() {
  final today = DateTime(2026, 12, 18, 9, 30);

  group('PlanRedo.strength', () {
    test('greutățile atinse: ultima serie de lucru din istoric, peste valorile planului', () {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.machineChestPress, weightKg: 22.5, amounts: [10, 10, 9])]),
        workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]),
        workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [12, 12])]),
      ]);
      final strength = PlanRedo.strength(designInput(), history);
      expect(strength[ExerciseId.machineChestPress], const StrengthEntry(weightKg: 22.5, reps: 9));
      expect(strength[ExerciseId.legPress], const StrengthEntry(weightKg: 60, reps: 12));
      // Fără istoric: ce era în plan (inclusiv „Nu știu încă”).
      expect(strength[ExerciseId.seatedCableRow], designStrength[ExerciseId.seatedCableRow]);
      expect(strength[ExerciseId.dumbbellShoulderPress]?.unknown, isTrue);
    });

    test('exercițiile fără greutate nu primesc greutate de start; fără istoric rămâne planul', () {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.plank, targetAmount: 30)]),
      ]);
      final strength = PlanRedo.strength(designInput(), history);
      expect(strength.containsKey(ExerciseId.plank), isFalse);
      expect(PlanRedo.strength(designInput(), WorkoutHistory.empty), designStrength);
    });
  });

  group('PlanRedo.next', () {
    final previous = SavedPlan(
      input: designInput(),
      variant: 2,
      startedOn: DateTime(2026, 11, 2),
      photoReminder: false,
      photoInterval: PhotoInterval.twoWeeks,
      photoDay: Weekday.sunday,
      photosLocalOnly: true,
      replacements: const PlanReplacements(permanent: {ExerciseId.legPress: ExerciseId.gobletSquat}),
      retired: const {},
    );

    test('începe azi; pozele și setările lor rămân; înlocuirile nu trec', () {
      final input = designInput(days: {Weekday.tuesday, Weekday.thursday}, profile: EquipmentProfileKind.home);
      final next = PlanRedo.next(
        previous: previous,
        input: input,
        variant: 1,
        today: today,
        retired: const {ExerciseId.legPress},
      );
      expect(next.startedOn, DateTime(2026, 12, 18));
      expect(next.input, input);
      expect(next.variant, 1);
      expect(next.photoReminder, isFalse);
      expect(next.photoInterval, PhotoInterval.twoWeeks);
      expect(next.photoDay, Weekday.sunday);
      expect(next.photosLocalOnly, isTrue);
      expect(next.replacements, PlanReplacements.none);
      expect(next.retired, {ExerciseId.legPress});
    });

    test('fără zi aleasă pentru poze, rămâne nealeasă (o deduce reminderul)', () {
      final next = PlanRedo.next(
        previous: designSavedPlan(),
        input: designInput(),
        variant: 0,
        today: today,
        retired: const {},
      );
      expect(next.photoDay, isNull);
      expect(next.photoReminder, isTrue);
    });
  });

  group('ScheduleChanges.forNewPlan', () {
    test('mutările dispar; săriturile de azi încolo dispar, cele trecute rămân (seria)', () {
      final changes = ScheduleChanges(
        moves: {DateTime(2026, 12, 21): DateTime(2026, 12, 22)},
        skips: {DateTime(2026, 12, 14), DateTime(2026, 12, 18), DateTime(2026, 12, 23)},
      );
      final next = changes.forNewPlan(today);
      expect(next.moves, isEmpty);
      expect(next.skips, {DateTime(2026, 12, 14)});
    });
  });

  test('ScheduleController.startNewPlan salvează programul curățat', () async {
    final c = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => today),
        planRepositoryProvider.overrideWithValue(InMemoryPlanRepository()),
        initialSavedPlanProvider.overrideWithValue(designSavedPlan()),
        initialScheduleChangesProvider.overrideWithValue(
          ScheduleChanges(skips: {DateTime(2026, 12, 14), DateTime(2026, 12, 18)}),
        ),
      ],
    );
    addTearDown(c.dispose);
    await c.read(scheduleChangesProvider.notifier).startNewPlan();
    expect(c.read(scheduleChangesProvider).skips, {DateTime(2026, 12, 14)});
  });

  group('OnboardingController.startRedo', () {
    test('precompletează răspunsurile planului de acum, cu aparatele confirmate', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final plan = SavedPlan(
        input: designInput(
          goal: Goal.tone,
          level: ExperienceLevel.none,
          sessionLength: SessionLength.min30,
          days: {Weekday.tuesday, Weekday.saturday},
          injuries: {BodyArea.knee},
          sex: Sex.female,
          focus: TrainingFocus.lowerBody,
        ),
        variant: 3,
        startedOn: DateTime(2026, 12, 1),
        photoReminder: false,
        photosLocalOnly: true,
      );
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 70)]),
      ]);
      c.read(onboardingProvider.notifier).startRedo(plan, history);
      final s = c.read(onboardingProvider);
      expect(s.redo, isTrue);
      expect(s.goal, Goal.tone);
      expect(s.level, ExperienceLevel.none);
      expect(s.sessionLength, SessionLength.min30);
      expect(s.days, {Weekday.tuesday, Weekday.saturday});
      expect(s.injuries, {BodyArea.knee});
      expect(s.sex, Sex.female);
      expect(s.focus, TrainingFocus.lowerBody);
      expect(s.activeProfile, EquipmentProfileKind.gym);
      expect(s.items.map((i) => i.type).toSet(), designGym);
      expect(s.items.every((i) => i.isConfirmed), isTrue);
      expect(s.strength[ExerciseId.legPress], const StrengthEntry(weightKg: 70, reps: 10));
      expect(s.photos, isEmpty);
      expect(s.planVariant, 0);
      // Planul se generează din aceleași răspunsuri.
      expect(c.read(planInputProvider).equipment, designGym);
      expect(c.read(planInputProvider).days, {Weekday.tuesday, Weekday.saturday});
    });
  });
}
