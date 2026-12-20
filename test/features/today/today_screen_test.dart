import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/workout/data/workout_history_repository.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';
import 'today_summary_test.dart' show designHistory;

/// Ruta curentă, inclusiv cele deschise cu `push`.
String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('ecranul din design: data, salutul, seria, săptămâna, cardul, statisticile, pozele', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), history: designHistory());

    expect(find.text('Vineri, 18 decembrie'), findsOneWidget);
    expect(find.text('SALUT!'), findsOneWidget);
    expect(find.text('4 săpt. la rând'), findsOneWidget);
    expect(find.bySemanticsLabel('Luni, făcut'), findsOneWidget);
    expect(find.bySemanticsLabel('Miercuri, făcut'), findsOneWidget);
    expect(find.bySemanticsLabel('Vineri, azi'), findsOneWidget);
    expect(find.bySemanticsLabel('Marți'), findsOneWidget);

    expect(find.text('AZI · 45 MIN · SALĂ'), findsOneWidget);
    expect(find.text('CORP ÎNTREG\u00A0A'), findsOneWidget);
    expect(find.text('Picioare, spate'), findsOneWidget);
    expect(find.text('6 exerciții + încălzire'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Mușchii lucrați azi: picioare, spate')), findsOneWidget);
    expect(find.text('Începe antrenamentul'), findsOneWidget);
    expect(find.text('Vezi exercițiile'), findsOneWidget);

    expect(find.text('Recorduri în decembrie'), findsOneWidget);
    expect(find.text('ultimul: presă piept 20 kg'), findsOneWidget);
    expect(find.text('în ultimele 4 săptămâni'), findsOneWidget);
    expect(find.text('Pozele lunare, peste 14 zile'), findsOneWidget);
    expect(find.text('1 ianuarie · doar tu le vezi'), findsOneWidget);
  });

  testWidgets('fără istoric: fără serie, fără recorduri, 0 / 12', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan());
    expect(find.textContaining('la rând'), findsNothing);
    expect(find.text('încă niciunul'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 / 12'), findsOneWidget);
  });

  testWidgets('reminderul lunar oprit → fără cardul pozelor', (tester) async {
    final saved = designSavedPlan();
    final off = SavedPlan(input: saved.input, variant: 0, startedOn: saved.startedOn, monthlyReminder: false);
    await pumpForma(tester, savedPlan: off);
    expect(find.textContaining('Pozele lunare'), findsNothing);
  });

  testWidgets('zi de pauză: cardul arată sesiunea următoare', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), clock: () => DateTime(2026, 12, 19, 10));
    expect(find.text('LUNI · 45 MIN · SALĂ'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Mușchii lucrați: ')), findsOneWidget);
    await pumpForma(tester, savedPlan: designSavedPlan(), clock: () => DateTime(2026, 12, 20, 10));
    expect(find.text('MÂINE · 45 MIN · SALĂ'), findsOneWidget);
  });

  testWidgets('în engleză', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), history: designHistory(), locale: AppLocales.en);
    expect(find.text('Friday, December 18'), findsOneWidget);
    expect(find.text('HI!'), findsOneWidget);
    expect(find.text('TODAY · 45 MIN · GYM'), findsOneWidget);
    expect(find.text('latest: chest press 20 kg'), findsOneWidget);
    expect(find.text('Monthly photos in 14 days'), findsOneWidget);
  });

  group('navigare', () {
    testWidgets('„Începe antrenamentul” deschide Ghidat cu sesiunea de azi', (tester) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan());
      await tapVisible(tester, find.text('Începe antrenamentul'));
      expect(_path(c), '/workout?day=friday');
    });

    testWidgets('„Vezi exercițiile” deschide primul exercițiu al sesiunii', (tester) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan());
      await tapVisible(tester, find.text('Vezi exercițiile'));
      expect(_path(c), '/exercise/machineChestPress?day=friday');
    });

    testWidgets('recordurile și antrenamentele duc la Progres', (tester) async {
      for (final label in ['Recorduri în decembrie', 'Antrenamente']) {
        final c = await pumpForma(tester, savedPlan: designSavedPlan());
        await tapVisible(tester, find.text(label));
        expect(_path(c), AppRoutes.progress, reason: label);
      }
    });

    testWidgets('cardul pozelor lunare duce la Comparator', (tester) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan());
      await tapVisible(tester, find.text('Pozele lunare, peste 14 zile'));
      expect(_path(c), AppRoutes.comparator);
    });
  });

  group('antrenament neterminat', () {
    final open = workoutOn(DateTime(2026, 12, 17), [
      exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
      exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: const []),
    ], open: true);

    testWidgets('„Continuă antrenamentul” până la „Încheie”', (tester) async {
      final repository = InMemoryWorkoutHistoryRepository();
      final c = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        history: designHistory().upsert(open),
        historyRepository: repository,
      );
      expect(find.text('IERI · 45 MIN · SALĂ'), findsOneWidget);
      expect(find.text('1 din 2 exerciții făcute'), findsOneWidget);
      expect(find.text('Continuă antrenamentul'), findsOneWidget);

      await tapVisible(tester, find.text('Încheie antrenamentul'));
      expect(find.text('Începe antrenamentul'), findsOneWidget);
      expect(c.read(workoutHistoryProvider).open, isNull);
      final saved = await repository.load();
      expect(saved!.byId(open.id)!.finishedAt, designNow);
      expect(find.bySemanticsLabel('Joi, făcut'), findsOneWidget, reason: 'cu o serie, ziua devine bifată');
    });

    testWidgets('„Continuă” deschide Ghidat fără zi (reia antrenamentul deschis)', (tester) async {
      final c = await pumpForma(tester, savedPlan: designSavedPlan(), history: designHistory().upsert(open));
      await tapVisible(tester, find.text('Continuă antrenamentul'));
      expect(_path(c), AppRoutes.workout);
    });
  });

  testWidgets('istoricul pierdut: mesajul apare o dată, pe Azi', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), dataLoss: true);
    const message = 'Nu am putut citi istoricul antrenamentelor, așa că a pornit de la zero.';
    expect(find.text(message), findsOneWidget);

    await tapVisible(tester, find.bySemanticsLabel('Plan'));
    await tapVisible(tester, find.bySemanticsLabel('Azi'));
    expect(find.text(message), findsOneWidget, reason: 'tabul își păstrează starea');

    c.read(routerProvider).go(AppRoutes.welcome);
    await tester.pumpAndSettle();
    expect(find.textContaining('Nu am putut citi'), findsNothing, reason: 'nu se repetă');
  });

  testWidgets('pe ecranul mic, totul încape fără erori', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), history: designHistory(), size: smallScreen);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Pozele lunare, peste 14 zile'), 200);
    expect(tester.takeException(), isNull);
  });
}
