import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';
import 'progress_summary_test.dart' show progressHistory;

/// Ruta curentă, inclusiv cele deschise cu `push`.
String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

Finder _tab(String label) => find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

/// O cifră din banda de statistici (aceleași cifre apar și în calendar).
Finder _stat(String value) => find.descendant(of: find.byType(StatStrip), matching: find.text(value));

/// Cu un al patrulea record (plank, +15 s pe 9 decembrie): ramatul de pe 7 iese din primele 3.
WorkoutHistory _fourRecords() => progressHistory()
    .upsert(workoutOn(DateTime(2026, 11, 27), [exerciseLog(ExerciseId.plank, targetAmount: 30)]))
    .upsert(workoutOn(DateTime(2026, 12, 9), [exerciseLog(ExerciseId.plank, targetAmount: 45)]));

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  WorkoutHistory? history,
  Locale locale = AppLocales.ro,
  Size size = designScreen,
  String? route = AppRoutes.progress,
}) => pumpForma(
  tester,
  route: route,
  savedPlan: designSavedPlan(startedOn: DateTime(2026, 11, 23)),
  history: history ?? progressHistory(),
  locale: locale,
  size: size,
);

Future<void> _tap(WidgetTester tester, Finder finder) => tapVisible(tester, finder);

/// Săgețile calendarului sunt sus, în ecran: le apăsăm fără `ensureVisible`, care ar derula
/// pagina (în lunile cu 6 rânduri) și ar scoate titlul lunii din ecran.
Future<void> _arrow(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(label));
  await tester.pumpAndSettle();
}

/// Derulează pagina de sus până jos și verifică toate zonele de atingere (vezi [checkTouchTargets]).
/// Întoarce câte zone a verificat.
Future<int> _checkAllTargets(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(list).position;
  position.jumpTo(0);
  await tester.pumpAndSettle();
  final seen = <RenderMinTouchTarget>{};
  for (var step = 0; step < 20; step++) {
    checkTouchTargets(tester, list, seen);
    final before = position.pixels;
    await tester.drag(list, const Offset(0, -300), kind: PointerDeviceKind.touch);
    await tester.pumpAndSettle();
    if (position.pixels == before) break;
  }
  return seen.length;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('ecranul din design: statisticile, calendarul, recordurile, pozele', (tester) async {
    await _pump(tester);

    expect(find.text('PROGRES'), findsOneWidget);
    expect(find.text('Decembrie 2026'), findsOneWidget);
    expect(_stat('6'), findsOneWidget);
    expect(find.text('antrenamente'), findsOneWidget);
    expect(_stat('4 săpt.'), findsOneWidget);
    expect(_stat('3'), findsOneWidget);
    expect(find.text('serie la rând'), findsOneWidget);
    expect(find.text('recorduri noi'), findsOneWidget);

    expect(find.text('Calendar'), findsOneWidget);
    for (final day in ['Miercuri, 2', 'Vineri, 4', 'Luni, 7', 'Vineri, 11', 'Luni, 14', 'Miercuri, 16']) {
      expect(find.bySemanticsLabel('$day decembrie, antrenament făcut'), findsOneWidget, reason: day);
    }
    expect(find.bySemanticsLabel('Vineri, 18 decembrie, azi'), findsOneWidget);
    for (final day in ['Luni, 21', 'Miercuri, 23', 'Vineri, 25', 'Luni, 28', 'Miercuri, 30']) {
      expect(find.bySemanticsLabel('$day decembrie, planificat'), findsOneWidget, reason: day);
    }
    // Ziua ratată (miercuri, 9) și cele de după azi fără antrenament nu au niciun marcaj.
    expect(find.bySemanticsLabel('Miercuri, 9 decembrie'), findsOneWidget);
    expect(find.bySemanticsLabel('Sâmbătă, 19 decembrie'), findsOneWidget);

    expect(find.text('Recorduri personale'), findsOneWidget);
    expect(find.text('Toate'), findsOneWidget);
    expect(find.text('Presă picioare'), findsOneWidget);
    expect(find.text('Miercuri, 16 dec.'), findsOneWidget);
    expect(find.text('70 kg'), findsOneWidget);
    expect(find.text('+15 kg'), findsOneWidget);
    expect(find.text('Presă piept la aparat'), findsOneWidget);
    expect(find.text('+5 kg'), findsOneWidget);
    expect(find.text('Luni, 7 dec.'), findsOneWidget);
    expect(find.text('+7,5 kg'), findsOneWidget);

    expect(find.text('Compară pozele'), findsOneWidget);
    expect(find.text('Încă nicio poză · privat'), findsOneWidget);
  });

  testWidgets('în engleză', (tester) async {
    await _pump(tester, locale: AppLocales.en);
    expect(find.text('PROGRESS'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('workouts'), findsOneWidget);
    expect(find.bySemanticsLabel('Wednesday, December 16, workout done'), findsOneWidget);
    expect(find.text('Wednesday, Dec 16'), findsOneWidget);
    expect(find.text('+7.5 kg'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
    expect(find.text('No photos yet · private'), findsOneWidget);
  });

  testWidgets('fără istoric: zero, fără recorduri și fără „Toate”', (tester) async {
    await _pump(tester, history: WorkoutHistory.empty);
    expect(_stat('0'), findsNWidgets(2));
    expect(_stat('0 săpt.'), findsOneWidget);
    expect(find.text('Încă niciun record. Primul apare când faci mai mult decât data trecută.'), findsOneWidget);
    expect(find.text('Toate'), findsNothing);
  });

  group('luna din calendar', () {
    testWidgets('săgețile schimbă luna și statisticile ei; seria rămâne cea de azi', (tester) async {
      await _pump(tester);
      await _arrow(tester, 'Luna anterioară');
      expect(find.text('Noiembrie 2026'), findsOneWidget);
      expect(find.text('antrenament'), findsOneWidget, reason: 'un singur antrenament, pe 25');
      expect(find.text('recorduri noi'), findsOneWidget);
      expect(_stat('1'), findsOneWidget);
      expect(_stat('0'), findsOneWidget, reason: 'niciun record în noiembrie: e prima dată la fiecare exercițiu');
      expect(_stat('4 săpt.'), findsOneWidget, reason: 'seria de azi');
      expect(find.bySemanticsLabel('Miercuri, 25 noiembrie, antrenament făcut'), findsOneWidget);

      // Planul a început în noiembrie: nu se poate merge mai înapoi.
      await _arrow(tester, 'Luna anterioară');
      expect(find.text('Noiembrie 2026'), findsOneWidget);

      await _arrow(tester, 'Luna următoare');
      await _arrow(tester, 'Luna următoare');
      expect(find.text('Ianuarie 2027'), findsOneWidget);
      expect(find.bySemanticsLabel('Luni, 4 ianuarie, planificat'), findsOneWidget);

      // Cel mult până la luna de după cea curentă.
      await _arrow(tester, 'Luna următoare');
      expect(find.text('Ianuarie 2027'), findsOneWidget);
    });

    testWidgets('luna aleasă rămâne când schimbi tabul; din Azi, recordurile deschid luna curentă', (tester) async {
      await _pump(tester, route: null);
      await _tap(tester, _tab('Progres'));
      await _arrow(tester, 'Luna anterioară');
      expect(find.text('Noiembrie 2026'), findsOneWidget);

      await _tap(tester, _tab('Plan'));
      await _tap(tester, _tab('Progres'));
      expect(find.text('Noiembrie 2026'), findsOneWidget);

      await _tap(tester, _tab('Azi'));
      await _tap(tester, find.text('Recorduri în decembrie'));
      expect(find.text('Decembrie 2026'), findsOneWidget);
    });
  });

  group('navigare', () {
    testWidgets('o zi făcută deschide rezumatul ei; „Gata” revine în Progres, pe aceeași lună', (tester) async {
      final c = await _pump(tester);
      await _tap(tester, find.bySemanticsLabel('Miercuri, 16 decembrie, antrenament făcut'));
      expect(_path(c), matches(RegExp(r'^/workout-summary/[^/?]+\?from=progress$')));
      expect(find.text('ANTRENAMENT TERMINAT'), findsOneWidget);
      expect(find.text('Recorduri noi'), findsOneWidget);
      expect(find.text('+15 kg'), findsOneWidget);
      expect(find.text('Următorul antrenament'), findsNothing, reason: 'e un antrenament din trecut');

      await _tap(tester, find.text('Gata'));
      expect(_path(c), AppRoutes.progress);
      expect(find.text('Decembrie 2026'), findsOneWidget);
    });

    testWidgets('gestul de întoarcere din rezumat revine în Progres', (tester) async {
      final c = await _pump(tester);
      await _arrow(tester, 'Luna anterioară');
      await _tap(tester, find.bySemanticsLabel('Miercuri, 25 noiembrie, antrenament făcut'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_path(c), AppRoutes.progress);
      // Pagina a rămas derulată până la ziua atinsă, deci titlul poate fi deasupra ecranului.
      expect(find.text('Noiembrie 2026', skipOffstage: false), findsOneWidget);
    });

    testWidgets('zilele nefăcute nu se deschid', (tester) async {
      final c = await _pump(tester);
      await _tap(tester, find.bySemanticsLabel('Vineri, 18 decembrie, azi'));
      await _tap(tester, find.bySemanticsLabel('Luni, 21 decembrie, planificat'));
      expect(_path(c), AppRoutes.progress);
    });

    testWidgets('pe ecran sunt ultimele 3 recorduri; „Toate” le arată pe toate', (tester) async {
      final c = await _pump(tester, history: _fourRecords());
      expect(find.text('Plank'), findsOneWidget);
      expect(find.text('+15 s'), findsOneWidget);
      expect(find.text('Ramat la scripete, șezând'), findsNothing);

      await _tap(tester, find.text('Toate'));
      expect(_path(c), AppRoutes.progressRecords);
      expect(find.byType(AppTabBar), findsNothing);
      for (final name in ['Presă picioare', 'Presă piept la aparat', 'Plank', 'Ramat la scripete, șezând']) {
        expect(find.text(name), findsOneWidget, reason: name);
      }

      await _tap(tester, find.bySemanticsLabel('Înapoi'));
      expect(_path(c), AppRoutes.progress);
    });

    testWidgets('„Compară pozele” deschide Comparatorul, fără bara de taburi', (tester) async {
      final c = await _pump(tester);
      await _tap(tester, find.text('Compară pozele'));
      expect(_path(c), AppRoutes.comparator);
      expect(find.text('Înainte / după'), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Înapoi'));
      expect(_path(c), AppRoutes.progress);
    });

    testWidgets('fără plan salvat, „Toate” și Comparatorul duc la Bun venit', (tester) async {
      for (final route in [AppRoutes.progressRecords, AppRoutes.comparator]) {
        final c = await pumpForma(tester, route: route);
        expect(_path(c), AppRoutes.welcome, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });

  group('layout', () {
    testWidgets('zilele calendarului au rânduri și coloane de 48: zona și nodul unei zile au 48×48', (
      tester,
    ) async {
      await _pump(tester);
      for (final day in ['Miercuri, 2', 'Luni, 14', 'Miercuri, 16']) {
        final zone = tester.getSemantics(find.bySemanticsLabel('$day decembrie, antrenament făcut')).rect;
        expect(zone.width, moreOrLessEquals(48, epsilon: 0.01), reason: day);
        expect(zone.height, moreOrLessEquals(48, epsilon: 0.01), reason: day);
      }
      // Rândurile sunt la 48 px unul de altul (în design 42; hotărârea din 24.12.2026).
      final row1 = tester.getCenter(find.bySemanticsLabel('Miercuri, 2 decembrie, antrenament făcut'));
      final row2 = tester.getCenter(find.bySemanticsLabel('Miercuri, 9 decembrie'));
      expect(row2.dy - row1.dy, 48);
    });

    testWidgets('pe un ecran îngust, coloanele calendarului rămân de cel puțin 44', (tester) async {
      await _pump(tester, size: smallScreen);
      final zone = tester.getSemantics(find.bySemanticsLabel('Luni, 14 decembrie, antrenament făcut')).rect;
      expect(zone.width, greaterThanOrEqualTo(44));
      expect(zone.width, lessThan(48));
      expect(zone.height, moreOrLessEquals(48, epsilon: 0.01));
    });

    // 360 e lățimea obișnuită pe Android; la 320 calendarul intră în marginea paginii.
    for (final size in [designScreen, const Size(360, 740), smallScreen]) {
      final tag = '${size.width.toInt()}×${size.height.toInt()}';
      testWidgets('orice element apăsabil are o zonă de 48×48 (coloanele înguste: 44), fără suprapuneri · $tag', (
        tester,
      ) async {
        await _pump(tester, size: size);
        // 6 zile făcute, 2 săgeți, „Toate”, „Compară pozele” și cele 5 taburi.
        expect(await _checkAllTargets(tester), greaterThanOrEqualTo(15));

        // Noiembrie are 6 rânduri.
        await _checkAllTargets(tester);
        final list = find.byType(Scrollable).first;
        tester.state<ScrollableState>(list).position.jumpTo(0);
        await tester.pumpAndSettle();
        await _arrow(tester, 'Luna anterioară');
        expect(find.text('Noiembrie 2026'), findsOneWidget);
        expect(await _checkAllTargets(tester), greaterThanOrEqualTo(10));
      });
    }

    for (final size in [designScreen, smallScreen]) {
      for (final locale in [AppLocales.ro, AppLocales.en]) {
        final tag = '${locale.languageCode} · ${size.width.toInt()}×${size.height.toInt()}';
        testWidgets('Progres și „Toate” încap · $tag', (tester) async {
          final compare = locale == AppLocales.ro ? 'Compară pozele' : 'Compare photos';
          final all = locale == AppLocales.ro ? 'Toate' : 'See all';
          await _pump(tester, history: _fourRecords(), locale: locale, size: size);
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(find.text(compare).hitTestable(), findsOneWidget, reason: tag);

          await _tap(tester, find.text(all));
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
