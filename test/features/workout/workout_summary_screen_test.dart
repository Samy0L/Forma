import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';
import '../today/today_summary_test.dart' show designHistory;
import 'workout_summary_test.dart' show friday, fridayWorkout;

String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

final String _summary = AppRoutes.workoutSummaryOf('friday');

/// Toate cele 6 exerciții de vineri au fost făcute înainte cu mai puțin: 6 recorduri.
WorkoutHistory _allRecords() => WorkoutHistory([
  workoutOn(DateTime(2026, 12, 11), [
    exerciseLog(ExerciseId.machineChestPress, weightKg: 15),
    exerciseLog(ExerciseId.seatedCableRow, targetAmount: 12, weightKg: 20),
    exerciseLog(ExerciseId.legPress, weightKg: 50),
    exerciseLog(ExerciseId.dumbbellLunge, targetSets: 2, targetAmount: 8, weightKg: 4),
    exerciseLog(ExerciseId.dumbbellShoulderPress, weightKg: 4),
    exerciseLog(ExerciseId.plank, targetAmount: 20),
  ]),
  fridayWorkout(),
]);

/// Un antrenament lung și greu, fără istoric: cifre mari, niciun record.
WorkoutHistory _bigNumbers() => WorkoutHistory([
  workoutOn(friday, [
    exerciseLog(ExerciseId.legPress, weightKg: 250, amounts: [12, 12, 12, 12], targetSets: 4, targetAmount: 12),
    exerciseLog(ExerciseId.machineChestPress, weightKg: 30),
  ], id: 'friday').copyWith(activeTime: const Duration(hours: 2, minutes: 5)),
]);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  WorkoutHistory? history,
  Locale locale = AppLocales.ro,
  Size size = designScreen,
}) => pumpForma(
  tester,
  route: _summary,
  savedPlan: designSavedPlan(),
  history: history ?? designHistory().upsert(fridayWorkout()),
  locale: locale,
  size: size,
);

/// Derulează până jos și verifică că nimic nu iese din ecran și că „Gata” se vede.
Future<void> _scrollAndCheck(WidgetTester tester, String reason, {required String done}) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000), warnIfMissed: false);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: reason);
  expect(find.text(done).hitTestable(), findsOneWidget, reason: reason);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('vineri: durata, seriile, volumul, recordurile și antrenamentul de luni', (tester) async {
    await _pump(tester);
    expect(find.text('CORP ÎNTREG A · VINERI, 18 DECEMBRIE'), findsOneWidget);
    expect(find.text('ANTRENAMENT TERMINAT'), findsOneWidget);
    expect(find.bySemanticsLabel('ANTRENAMENT TERMINAT'), findsOneWidget);

    expect(find.text('45 min', findRichText: true), findsWidgets);
    expect(find.text('durată'), findsOneWidget);
    expect(find.text('17', findRichText: true), findsOneWidget);
    expect(find.text('serii'), findsOneWidget);
    expect(find.text('4.269 kg', findRichText: true), findsOneWidget);
    expect(find.text('volum total'), findsOneWidget);

    expect(find.text('Recorduri noi'), findsOneWidget);
    expect(find.text('Presă piept'), findsOneWidget);
    expect(find.text('înainte: 20 kg'), findsOneWidget);
    expect(find.text('22,5 kg'), findsOneWidget);
    expect(find.text('+2,5 kg'), findsOneWidget);
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('înainte: 35 s'), findsOneWidget);
    expect(find.text('40 s'), findsOneWidget);
    expect(find.text('+5 s'), findsOneWidget);
    // Prima dată (ramat) și aceeași greutate (presa de picioare) nu sunt recorduri.
    expect(find.text('Ramat la scripete'), findsNothing);
    expect(find.text('Presă picioare'), findsNothing);

    expect(find.text('Următorul antrenament'), findsOneWidget);
    expect(find.text('Luni'), findsOneWidget);
    expect(find.text('Corp întreg A'), findsOneWidget);
  });

  testWidgets('în engleză', (tester) async {
    await _pump(tester, locale: AppLocales.en);
    expect(find.text('WORKOUT COMPLETE'), findsOneWidget);
    expect(find.text('4,269 kg', findRichText: true), findsOneWidget);
    expect(find.text('total volume'), findsOneWidget);
    expect(find.text('New records'), findsOneWidget);
    expect(find.text('before: 20 kg'), findsOneWidget);
    expect(find.text('+2.5 kg'), findsOneWidget);
    expect(find.text('Next workout'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('fără recorduri: secțiunea lipsește; 2 h 5 min se arată în minute', (tester) async {
    await _pump(tester, history: _bigNumbers());
    expect(find.text('Recorduri noi'), findsNothing);
    expect(find.text('125 min', findRichText: true), findsOneWidget);
    expect(find.text('12.900 kg', findRichText: true), findsOneWidget);
    expect(find.text('Următorul antrenament'), findsOneWidget);
  });

  testWidgets('la greutatea corpului delta e în repetări', (tester) async {
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.pushUp, amounts: [8, 8, 8])]),
      workoutOn(friday, [exerciseLog(ExerciseId.pushUp, amounts: [10, 9, 8])], id: 'friday'),
    ]);
    await _pump(tester, history: history);
    expect(find.text('înainte: 8 rep.'), findsOneWidget);
    expect(find.text('10 rep.'), findsOneWidget);
    expect(find.text('+2 rep.'), findsOneWidget);
  });

  testWidgets('„Gata” duce la Azi, unde vinerea e bifată', (tester) async {
    final c = await _pump(tester);
    await tester.tap(find.text('Gata'));
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.today);
    expect(find.bySemanticsLabel('Vineri, azi, făcut'), findsOneWidget);
  });

  testWidgets('gestul de întoarcere duce la Azi, nu înapoi în antrenament', (tester) async {
    final c = await _pump(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.today);
  });

  testWidgets('un antrenament necunoscut sau încă deschis n-are rezumat: Azi', (tester) async {
    var c = await pumpForma(tester, route: AppRoutes.workoutSummaryOf('nope'), savedPlan: designSavedPlan());
    expect(_path(c), AppRoutes.today);
    await tester.pumpWidget(const SizedBox.shrink());

    final open = workoutOn(friday, [exerciseLog(ExerciseId.legPress, weightKg: 60)], open: true, id: 'friday');
    c = await pumpForma(tester, route: _summary, savedPlan: designSavedPlan(), history: WorkoutHistory([open]));
    expect(_path(c), AppRoutes.today);
  });

  group('layout', () {
    for (final locale in AppLocales.supported) {
      final done = locale == AppLocales.ro ? 'Gata' : 'Done';
      for (final (sizeName, size) in [('390×844', designScreen), ('320×568', smallScreen)]) {
        final tag = '${locale.languageCode} · $sizeName';

        testWidgets('rezumatul încape: vineri, 6 recorduri, cifre mari · $tag', (tester) async {
          final cases = {
            'vineri': designHistory().upsert(fridayWorkout()),
            '6 recorduri': _allRecords(),
            'cifre mari': _bigNumbers(),
          };
          for (final MapEntry(key: name, value: history) in cases.entries) {
            await _pump(tester, history: history, locale: locale, size: size);
            await _scrollAndCheck(tester, '$name · $tag', done: done);
            await tester.pumpWidget(const SizedBox.shrink());
          }
        });
      }
    }
  });
}
