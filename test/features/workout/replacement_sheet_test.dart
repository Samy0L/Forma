import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/plan_l10n.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Ghidat, la presa de piept (primul exercițiu de vineri), cu foaia deschisă.
Future<ProviderContainer> _openFromWorkout(WidgetTester tester, {bool oneSet = false, Locale? locale}) async {
  final c = await pumpForma(
    tester,
    savedPlan: designSavedPlan(),
    route: '/workout?day=friday',
    locale: locale ?? AppLocales.ro,
  );
  await _tap(tester, locale == AppLocales.en ? 'Skip' : 'Sari peste');
  if (oneSet) await _tap(tester, 'Am terminat seria');
  await _tap(tester, locale == AppLocales.en ? 'Machine taken?' : 'Aparat ocupat?');
  return c;
}

void main() {
  setUpAll(loadAppFonts);

  group('din Ghidat', () {
    testWidgets('foaia din Inlocuire.dc.html: motivul, 3 variante, „Doar azi”', (tester) async {
      await _openFromWorkout(tester);
      expect(find.text('ÎNLOCUIEȘTE EXERCIȚIUL'), findsOneWidget);
      expect(find.text('Aceiași mușchi, doar cu echipamentul din profilul Sală.'), findsOneWidget);
      expect(find.text('DE CE?'), findsOneWidget);
      expect(find.text('Împins cu gantere pe bancă'), findsOneWidget);
      expect(find.text('CEA MAI APROPIATĂ'), findsOneWidget);
      expect(find.text('Gantere · 2 × 6 kg'), findsOneWidget);
      expect(find.text('Doar azi'), findsOneWidget);
      expect(find.text('Permanent în plan'), findsOneWidget);
      expect(find.text('Înlocuiește cu împins cu gantere'), findsOneWidget);
    });

    testWidgets('„Doar azi”: exercițiul se schimbă doar în antrenamentul ăsta', (tester) async {
      final c = await _openFromWorkout(tester);
      await _tap(tester, 'Înlocuiește cu împins cu gantere');

      expect(find.text('ÎNLOCUIEȘTE EXERCIȚIUL'), findsNothing);
      expect(find.text('ÎMPINS CU GANTERE PE BANCĂ'), findsOneWidget);
      expect(find.text('SERIA 1 DIN 3'), findsOneWidget);
      final log = c.read(workoutHistoryProvider).open!.exercises.first;
      expect(log.exercise, ExerciseId.dumbbellBenchPress);
      expect(log.replacedFrom, ExerciseId.machineChestPress);
      expect(c.read(savedPlanProvider)!.replacements.isEmpty, isTrue);
    });

    testWidgets('„Permanent în plan”: și planul păstrează înlocuirea', (tester) async {
      final c = await _openFromWorkout(tester);
      await _tap(tester, 'Permanent în plan');
      await _tap(tester, 'Înlocuiește cu împins cu gantere');
      expect(c.read(savedPlanProvider)!.replacements.permanent, {
        ExerciseId.machineChestPress: ExerciseId.dumbbellBenchPress,
      });
    });

    testWidgets('seriile deja făcute rămân în istoric la exercițiul vechi', (tester) async {
      final c = await _openFromWorkout(tester, oneSet: true);
      await _tap(tester, 'Înlocuiește cu împins cu gantere');
      final open = c.read(workoutHistoryProvider).open!;
      expect(open.abandoned.single.exercise, ExerciseId.machineChestPress);
      expect(open.abandoned.single.sets, hasLength(1));
      expect(open.exercises.first.sets, isEmpty);
    });

    testWidgets('alt motiv schimbă variantele', (tester) async {
      await _openFromWorkout(tester);
      await _tap(tester, 'Simt disconfort');
      final l10n = lookupAppLocalizations(AppLocales.ro);
      final plan = designSavedPlan().generate();
      final expected = ReplacementFinder.find(
        current: ExerciseId.machineChestPress,
        inSession: {for (final e in plan.sessions[2].exercises) e.exercise.id},
        equipment: designGym,
        injuries: const {},
        reason: ReplacementReason.discomfort,
      );
      if (expected.isEmpty) {
        expect(find.text('Nu am găsit altă variantă pentru acești mușchi cu echipamentul tău.'), findsOneWidget);
      } else {
        for (final option in expected) {
          expect(find.text(option.exercise.id.name(l10n)), findsOneWidget);
        }
      }
    });

    testWidgets('„Închide” lasă exercițiul neschimbat', (tester) async {
      final c = await _openFromWorkout(tester);
      await tester.tap(find.bySemanticsLabel('Închide'));
      await tester.pumpAndSettle();
      expect(find.text('PRESĂ PIEPT LA APARAT'), findsOneWidget);
      expect(c.read(workoutHistoryProvider).open!.exercises.first.exercise, ExerciseId.machineChestPress);
    });

    testWidgets('în engleză', (tester) async {
      await _openFromWorkout(tester, locale: AppLocales.en);
      expect(find.text('REPLACE EXERCISE'), findsOneWidget);
      expect(find.text('Same muscles, only with equipment from your Gym profile.'), findsOneWidget);
      expect(find.text('Replace with dumbbell press'), findsOneWidget);
      expect(find.text('Today only'), findsOneWidget);
    });
  });

  group('din Exercițiu', () {
    testWidgets('din tabul Plan (luni): „Doar data viitoare” pentru sesiunea respectivă', (tester) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.plan);
      await tapVisible(tester, find.text('Presă piept la aparat').first);
      await tapVisible(tester, find.text('Înlocuiește'));
      expect(find.text('Doar data viitoare'), findsOneWidget);

      await _tap(tester, 'Înlocuiește cu împins cu gantere');
      expect(c.read(savedPlanProvider)!.replacements.nextTime, {
        fullBodyA: {ExerciseId.machineChestPress: ExerciseId.dumbbellBenchPress},
      });
      // Pagina arată acum înlocuirea, pe același loc din sesiune.
      expect(find.text('ÎMPINS CU GANTERE PE BANCĂ'), findsOneWidget);
      expect(find.text('01 / 06'), findsOneWidget);
    });

    testWidgets('sesiunea de azi, încă nefăcută: „Doar azi”', (tester) async {
      await pumpForma(tester, savedPlan: designSavedPlan());
      await tapVisible(tester, find.text('Vezi exercițiile'));
      await tapVisible(tester, find.text('Înlocuiește'));
      expect(find.text('Doar azi'), findsOneWidget);
    });

    testWidgets('sesiunea de azi deja făcută: „Doar data viitoare”', (tester) async {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]),
      ]);
      await pumpForma(tester, savedPlan: designSavedPlan(), history: history, route: '/exercise/legPress?day=friday');
      await tapVisible(tester, find.text('Înlocuiește'));
      expect(find.text('Doar data viitoare'), findsOneWidget);
    });
  });
}
