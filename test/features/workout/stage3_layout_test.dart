import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/weekday.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../today/today_summary_test.dart' show designHistory;

/// Derulează până jos (ca să se construiască și butoanele de la bază) și verifică
/// că nimic nu depășește ecranul.
Future<void> _scrollAndCheck(WidgetTester tester, String reason) async {
  for (final scroll in find.byType(Scrollable).evaluate().toList()) {
    final finder = find.byElementPredicate((e) => e == scroll);
    if (finder.hitTestable().evaluate().isEmpty) continue;
    await tester.drag(finder, const Offset(0, -3000), warnIfMissed: false);
  }
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: reason);
}

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocales.supported) {
    final ro = locale == AppLocales.ro;
    for (final (sizeName, size) in [('390×844', designScreen), ('320×568', smallScreen)]) {
      final tag = '${locale.languageCode} · $sizeName';

      testWidgets('Exercițiu încape pentru toate exercițiile · $tag', (tester) async {
        final routes = [
          for (final id in ExerciseId.values) '/exercise/${id.name}',
          for (final e in designSavedPlan().generate().sessions[2].exercises)
            '/exercise/${e.exercise.id.name}?day=friday',
        ];
        for (final route in routes) {
          await pumpForma(tester, route: route, size: size, locale: locale, savedPlan: designSavedPlan());
          await _scrollAndCheck(tester, route);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('Ghidat încape: încălzirea, seriile, pauza, setul de test · $tag', (tester) async {
        for (final day in [Weekday.wednesday, Weekday.friday]) {
          for (var start = 0; start < 6; start++) {
            final route = '/workout?day=${day.name}&start=$start';
            await pumpForma(
              tester,
              route: route,
              size: size,
              locale: locale,
              savedPlan: designSavedPlan(),
              history: designHistory(),
            );
            if (start == 0) await _scrollAndCheck(tester, '$route încălzire');
            await tester.tap(find.text(ro ? 'Sari peste' : 'Skip'));
            await tester.pumpAndSettle();
            await tester.tap(find.text(ro ? 'Am terminat seria' : 'Set done'));
            await tester.pumpAndSettle();
            await _scrollAndCheck(tester, '$route pauză');
            await tester.pumpWidget(const SizedBox.shrink());
          }
        }
      });

      testWidgets('Înlocuire încape, din Ghidat și din Exercițiu · $tag', (tester) async {
        for (var start = 0; start < 6; start++) {
          await pumpForma(
            tester,
            route: '/workout?day=friday&start=$start',
            size: size,
            locale: locale,
            savedPlan: designSavedPlan(),
          );
          await tester.tap(find.text(ro ? 'Sari peste' : 'Skip'));
          await tester.pumpAndSettle();
          final pill = find.text(ro ? 'Aparat ocupat?' : 'Machine taken?');
          await tester.tap(pill.evaluate().isEmpty ? find.text(ro ? 'Înlocuiește' : 'Replace') : pill);
          await tester.pumpAndSettle();
          expect(find.text(ro ? 'ÎNLOCUIEȘTE EXERCIȚIUL' : 'REPLACE EXERCISE'), findsOneWidget);
          await _scrollAndCheck(tester, 'Înlocuire, exercițiul $start');
          await tester.pumpWidget(const SizedBox.shrink());
        }

        await pumpForma(
          tester,
          route: '/exercise/legPress?day=friday',
          size: size,
          locale: locale,
          savedPlan: designSavedPlan(),
        );
        await tapVisible(tester, find.text(ro ? 'Înlocuiește' : 'Replace'));
        await _scrollAndCheck(tester, 'Înlocuire din Exercițiu');
      });
    }
  }
}
