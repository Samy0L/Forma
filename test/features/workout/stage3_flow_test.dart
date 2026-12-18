import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart' show AppBackButton;
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _sets(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await _tap(tester, 'Am terminat seria');
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'Azi → Exercițiu → „Începe seria” → Ghidat → X → „Continuă” → „Încheie” de pe Azi',
    (tester) async {
      final services = TestServices();
      final c = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);

      // Exercițiu: glisăm până la împinsul de umeri.
      await tapVisible(tester, find.text('Vezi exercițiile'));
      expect(find.text('01 / 06'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
        await tester.pumpAndSettle();
      }
      expect(find.text('05 / 06'), findsOneWidget);
      await tapVisible(tester, find.text('Începe seria'));
      expect(_path(c), '/workout?day=friday&start=4');

      // Ghidat: încălzirea, setul de test, seriile, apoi plank-ul.
      await _tap(tester, 'Am terminat încălzirea');
      expect(find.text('SET DE TEST'), findsOneWidget);
      await _sets(tester, 4);
      expect(find.text('EXERCIȚIU TERMINAT'), findsOneWidget);
      await _tap(tester, 'Următorul exercițiu');
      expect(find.text('Corp întreg A · exercițiul 6 din 6'), findsOneWidget);
      await _sets(tester, 3);
      await _tap(tester, 'Următorul exercițiu');
      // Apoi primul exercițiu neterminat, de la început.
      expect(find.text('Corp întreg A · exercițiul 1 din 6'), findsOneWidget);

      // X: înapoi pe Exercițiu, apoi pe Azi, cu antrenamentul deschis.
      await tester.tap(find.bySemanticsLabel('Închide antrenamentul'));
      await tester.pumpAndSettle();
      expect(services.screen.enabled, isFalse);
      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(_path(c), AppRoutes.today);
      expect(find.text('Continuă antrenamentul'), findsOneWidget);
      expect(find.text('2 din 6 exerciții făcute'), findsOneWidget);

      // „Continuă” deschide primul exercițiu neterminat, fără încălzire.
      await _tap(tester, 'Continuă antrenamentul');
      expect(find.text('Corp întreg A · exercițiul 1 din 6'), findsOneWidget);
      expect(find.text('SERIA 1 DIN 3'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Închide antrenamentul'));
      await tester.pumpAndSettle();

      // „Încheie” de pe Azi: ziua e bifată, antrenamentul e în istoric.
      await tapVisible(tester, find.text('Încheie antrenamentul'));
      expect(find.text('Continuă antrenamentul'), findsNothing);
      expect(find.bySemanticsLabel('Vineri, azi, făcut'), findsOneWidget);
      final done = c.read(workoutHistoryProvider).workouts.single;
      expect(done.isOpen, isFalse);
      expect(done.exercises.where((e) => e.isDone), hasLength(2));
    },
  );

  testWidgets('Plan → Înlocuiește permanent → antrenamentul de azi pornește cu exercițiul nou', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.plan);
    await tapVisible(tester, find.text('Presă piept la aparat').first);
    await tapVisible(tester, find.text('Înlocuiește'));
    await _tap(tester, 'Permanent în plan');
    await _tap(tester, 'Înlocuiește cu împins cu gantere');
    expect(c.read(savedPlanProvider)!.replacements.permanent, {
      ExerciseId.machineChestPress: ExerciseId.dumbbellBenchPress,
    });

    c.read(routerProvider).go(AppRoutes.today);
    await tester.pumpAndSettle();
    await _tap(tester, 'Începe antrenamentul');
    await _tap(tester, 'Sari peste');
    expect(find.text('ÎMPINS CU GANTERE PE BANCĂ'), findsOneWidget);
    expect(find.text('Corp întreg A · exercițiul 1 din 6'), findsOneWidget);
  });
}
