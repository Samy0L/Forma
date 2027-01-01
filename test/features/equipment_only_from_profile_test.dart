import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/features/exercise/presentation/exercise_l10n.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/warmup.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/plan/presentation/plan_l10n.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/domain/extra_workout.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';
import '../support/workout_fixtures.dart';

/// Nimic, fiecare aparat singur, toate fără unul, sala din design, toate.
final List<Set<EquipmentType>> _equipmentSets = [
  {},
  for (final type in EquipmentType.values) {type},
  for (final type in EquipmentType.values) EquipmentType.values.toSet().difference({type}),
  designGym,
  EquipmentType.values.toSet(),
];

final DateTime _now = DateTime(2026, 12, 18, 10);
final DateTime _yesterday = DateTime(2026, 12, 17, 18);

WorkoutHistory _worked(List<ExerciseId> exercises) => WorkoutHistory([
  if (exercises.isNotEmpty)
    workoutOn(_yesterday, [for (final id in exercises) exerciseLog(id, targetSets: 6, at: _yesterday)]),
]);

/// Nimic recent (corp întreg), picioarele obosite (pe grupe), totul obosit (recuperare).
final Map<ExtraWorkoutKind, WorkoutHistory> _histories = {
  ExtraWorkoutKind.fullBody: _worked(const []),
  ExtraWorkoutKind.focused: _worked(const [ExerciseId.legPress]),
  ExtraWorkoutKind.recovery: _worked(const [
    ExerciseId.legPress,
    ExerciseId.seatedCableRow,
    ExerciseId.machineChestPress,
    ExerciseId.machineShoulderPress,
    ExerciseId.cableCurl,
  ]),
};

void main() {
  setUpAll(loadAppFonts);

  /// Exercițiul se poate face cu [equipment], iar aparatul afișat e unul pe care omul îl are.
  void check(Exercise e, Set<EquipmentType> equipment, String where) {
    if (!e.isAvailableWith(equipment)) fail('$where propune ${e.id.name} cu $equipment');
    final gear = e.gearWith(equipment);
    if (gear != null && !equipment.contains(gear)) fail('$where: ${e.id.name} arată $gear cu $equipment');
  }

  void checkSession(PlannedSession s, Set<EquipmentType> equipment, String where) {
    for (final e in s.exercises) {
      check(e.exercise, equipment, where);
    }
    if (!s.warmup.isAvailableWith(equipment)) fail('$where: încălzirea ${s.warmup} cu $equipment');
  }

  for (final profile in EquipmentProfileKind.values) {
    group('niciun exercițiu propus nu cere echipament care lipsește din profil · ${profile.name}', () {
      test('generatorul de plan, cu mobilitatea, și Forța', () {
        for (final equipment in _equipmentSets) {
          for (var days = 1; days <= 7; days++) {
            for (var variant = 0; variant < 4; variant++) {
              final input = designInput(
                profile: profile,
                equipment: equipment,
                days: Weekday.values.take(days).toSet(),
                sessionLength: SessionLength.min60,
              );
              for (final s in PlanGenerator.generate(input, variant: variant).sessions) {
                checkSession(s, equipment, 'planul (${s.kind.name}, $days zile)');
              }
            }
          }
          for (final e in PlanGenerator.keyLifts(equipment: equipment)) {
            check(e, equipment, 'Forța');
          }
        }
      });

      test('antrenamentul în plus și recuperarea', () {
        final kinds = <ExtraWorkoutKind>{};
        for (final equipment in _equipmentSets) {
          final plan = PlanGenerator.generate(designInput(profile: profile, equipment: equipment));
          for (final MapEntry(key: kind, value: history) in _histories.entries) {
            for (var variant = 0; variant < 4; variant++) {
              final extra = ExtraWorkoutPlanner.plan(
                plan: plan,
                history: history,
                now: _now,
                length: SessionLength.min60,
                variant: variant,
              );
              kinds.add(extra.kind);
              checkSession(extra.session, equipment, 'în plus (${kind.name})');
              if (extra.cardio case final cardio?) {
                expect(cardio.onBike, equipment.contains(EquipmentType.exerciseBike), reason: '$equipment');
              }
            }
          }
        }
        expect(kinds, ExtraWorkoutKind.values.toSet());
      });
    });
  }

  test('ReplacementFinder: orice exercițiu, orice motiv', () {
    for (final equipment in _equipmentSets) {
      for (final current in ExerciseId.values) {
        for (final reason in [null, ...ReplacementReason.values]) {
          for (final option in ReplacementFinder.find(
            current: current,
            inSession: {current},
            equipment: equipment,
            injuries: const {},
            reason: reason,
          )) {
            check(option.exercise, equipment, 'înlocuirea lui ${current.name}');
          }
        }
      }
    }
  });

  test('încălzirea: variantele din „Altă variantă”', () {
    for (final equipment in _equipmentSets) {
      final options = WarmupPlanner.options(equipment: equipment);
      expect(options, isNotEmpty);
      expect(options.every((o) => o.isAvailableWith(equipment)), isTrue, reason: '$equipment');
      expect(options.contains(WarmupCardio.exerciseBike), equipment.contains(EquipmentType.exerciseBike));
      expect(options.contains(WarmupCardio.treadmillWalk), equipment.contains(EquipmentType.treadmill));
    }
  });

  test('ghidurile exercițiilor care nu cer bancă sau bara EZ dau și altă soluție', () {
    for (final (code, bench, chair) in [('ro', 'banc', 'scaun'), ('en', 'bench', 'chair')]) {
      final l = lookupAppLocalizations(Locale(code));
      for (final e in ExerciseCatalog.all) {
        final guide = e.id.guide(l);
        final text = guide.steps.join(' ').toLowerCase();
        final needsBench = e.requires.any(
          (g) => g.contains(EquipmentType.adjustableBench) || g.contains(EquipmentType.sitUpBench),
        );
        if (text.contains(bench) && !needsBench) expect(text, contains(chair), reason: '$code ${e.id.name}');
      }
      expect(ExerciseId.barbellCurl.guide(l).steps.first, contains(';'), reason: 'și cu bara dreaptă');
    }
  });

  test('numele aparatului e al celui din profil', () {
    final l = lookupAppLocalizations(const Locale('ro'));
    String label(ExerciseId id, Set<EquipmentType> equipment) => ExerciseCatalog.byId(id).gearLabel(l, equipment);
    expect(label(ExerciseId.seatedCableRow, {EquipmentType.wallCable}), 'Scripete de perete');
    expect(label(ExerciseId.seatedCableRow, designGym), 'Scripete cu cablu');
    expect(label(ExerciseId.gobletSquat, {EquipmentType.adjustableDumbbells}), 'Gantere reglabile');
    expect(label(ExerciseId.plank, const {}), 'Fără aparat');
  });

  group('antrenamentul rămas deschis, când planul primește alt echipament', () {
    final open = WorkoutLog(
      id: 'w1',
      session: const SessionKey(SessionKind.fullBody, SessionVariant.a),
      startedAt: designNow,
      warmup: WarmupStatus.done,
      exercises: [
        exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5, amounts: const [10]),
        exerciseLog(ExerciseId.plank, amounts: const []),
      ],
    );

    Future<WorkoutLog?> afterSaving(WidgetTester tester, Set<EquipmentType> equipment) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan(), history: WorkoutHistory([open]));
      await c.read(savedPlanProvider.notifier).save(designSavedPlan(input: designInput(equipment: equipment)));
      await tester.pumpAndSettle();
      final history = c.read(workoutHistoryProvider);
      expect(history.byId('w1')!.exercises.first.sets, hasLength(1), reason: 'seriile făcute rămân');
      return history.open;
    }

    testWidgets('se încheie dacă îi lipsește un aparat', (tester) async {
      expect(await afterSaving(tester, const {EquipmentType.dumbbells}), isNull);
    });

    testWidgets('rămâne deschis dacă se poate continua', (tester) async {
      expect(await afterSaving(tester, {...designGym, EquipmentType.exerciseBike}), isNotNull);
    });
  });

  testWidgets('Plan, cu sala fără bicicletă: încălzirea spune doar mobilitate', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: '/plan', locale: AppLocales.ro);
    expect(find.textContaining('bicicletă', findRichText: true), findsNothing);
    expect(find.textContaining('mobilitate articulară', findRichText: true), findsOneWidget);
  });
}
