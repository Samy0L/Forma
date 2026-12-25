import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/calendar/data/calendar_gateway.dart';
import 'package:forma/features/calendar/presentation/calendar_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/today/presentation/today_screen.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

/// „Anulează” după „Sari peste” pe Azi (Etapa 12D, AziSarit.dc.html, DESIGN-ajustari.md §1).
/// Planul din design: luni, miercuri, vineri; azi e vineri, 18 decembrie 2026, 09:30.
void checkScreenTargets<T extends Widget>(WidgetTester tester) {
  final screen = find.byType(T);
  checkTouchTargets(tester, find.descendant(of: screen, matching: find.byType(Scrollable)).first, {}, within: screen);
}

void main() {
  setUpAll(loadAppFonts);
  final friday = DateTime(2026, 12, 18);

  Future<void> skipToday(WidgetTester tester) async {
    await tapVisible(tester, find.text('Mută sau sari peste'));
    await tapVisible(tester, find.text('Sari peste'));
  }

  testWidgets('după „Sari peste”: rândul cu „Anulează”, cardul luminos și » în bandă', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    expect(find.text('Ai sărit peste ziua asta'), findsNothing);
    await skipToday(tester);

    expect(find.text('Ai sărit peste ziua asta'), findsOneWidget);
    expect(find.text('Poți anula până la miezul nopții.'), findsOneWidget);
    expect(find.text('Anulează'), findsOneWidget);
    expect(find.text('AZI · ZI LIBERĂ'), findsOneWidget);
    // Vineri sărită: sesiunea trece pe săptămâna viitoare, luni 21.
    expect(find.text('ODIHNEȘTE-TE,\nRELUĂM LUNI'), findsOneWidget);
    expect(find.text('LU'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
    expect(find.textContaining('· 45 min'), findsOneWidget);
    expect(find.text('Seria și progresia rămân neschimbate.'), findsOneWidget);
    expect(find.text('Începe antrenamentul'), findsNothing);
    expect(find.bySemanticsLabel('Vineri, azi, sărit'), findsOneWidget);
    expect(container.read(scheduleChangesProvider).skips, {friday});
    checkScreenTargets<TodayScreen>(tester);
  });

  testWidgets('„Anulează”: sesiunea revine pe azi, cardul negru, mesajul 3 s, apoi dispare', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    final before = container.read(scheduleChangesProvider);
    await skipToday(tester);
    await tester.tap(find.text('Anulează'));
    await tester.pump();
    await tester.pump();

    expect(container.read(scheduleChangesProvider), before, reason: 'programul e exact cel dinainte');
    expect(find.text('Ai sărit peste ziua asta'), findsNothing);
    expect(find.text('AZI · ZI LIBERĂ'), findsNothing);
    expect(find.text('Începe antrenamentul'), findsOneWidget);
    expect(find.text('Mută sau sari peste'), findsOneWidget);
    expect(find.text('Antrenamentul de azi e din nou în plan.'), findsOneWidget);
    final semantics = tester.getSemantics(find.text('Antrenamentul de azi e din nou în plan.'));
    expect(semantics.flagsCollection.isLiveRegion, isTrue, reason: 'role="status"');

    await tester.pump(const Duration(milliseconds: 2900));
    expect(find.text('Antrenamentul de azi e din nou în plan.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Antrenamentul de azi e din nou în plan.'), findsNothing);
  });

  testWidgets('rândul de stare și butonul sunt anunțate (role="status")', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    await pumpForma(tester, savedPlan: designSavedPlan());
    await skipToday(tester);
    final row = tester.getSemantics(find.text('Ai sărit peste ziua asta'));
    expect(row.flagsCollection.isLiveRegion, isTrue);
    expect(find.bySemanticsLabel('Anulează'), findsOneWidget);
    semanticsHandle.dispose();
  });

  testWidgets('după miezul nopții rândul dispare, iar săritura rămâne', (tester) async {
    var now = DateTime(2026, 12, 18, 23, 50);
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), clock: () => now);
    await skipToday(tester);
    expect(find.text('Anulează'), findsOneWidget);

    now = DateTime(2026, 12, 19, 0, 5);
    container.read(currentDayProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.text('Ai sărit peste ziua asta'), findsNothing);
    expect(find.text('AZI · ZI LIBERĂ'), findsNothing);
    expect(container.read(scheduleChangesProvider).skips, {friday});
    expect(await container.read(scheduleChangesProvider.notifier).undoSkip(), isFalse);
    expect(container.read(scheduleChangesProvider).skips, {friday});
  });

  testWidgets('o zi viitoare sărită nu arată rândul azi; „Anulează” apare doar în ziua ei', (tester) async {
    var now = DateTime(2026, 12, 15, 9); // marți
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), clock: () => now);
    final schedule = container.read(currentWeekScheduleProvider)!;
    await container.read(scheduleChangesProvider.notifier).skip(schedule.slotOn(DateTime(2026, 12, 16))!);
    await tester.pumpAndSettle();
    expect(find.text('Ai sărit peste ziua asta'), findsNothing);

    now = DateTime(2026, 12, 16, 9);
    container.read(currentDayProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.text('Ai sărit peste ziua asta'), findsOneWidget);
  });

  testWidgets('anularea pune la loc și evenimentele din calendar', (tester) async {
    final gateway = InMemoryCalendarGateway();
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), calendarGateway: gateway);
    final calendar = container.read(calendarProvider.notifier);
    await calendar.requestAccess();
    await calendar.enable('personal');
    await tester.pumpAndSettle();
    Set<DateTime> dates() => {for (final e in gateway.events.values) e.spec.date};
    final before = dates();
    expect(before, contains(friday));

    await skipToday(tester);
    await tester.pumpAndSettle();
    expect(dates(), isNot(contains(friday)));

    await tapVisible(tester, find.text('Anulează'));
    await tester.pumpAndSettle();
    expect(dates(), before);
  });

  for (final (name, scale, size) in [
    ('390 · text 1×', 1.0, designScreen),
    ('390 · text 1,3×', 1.3, designScreen),
    ('320 · text 1,3×', 1.3, smallScreen),
  ]) {
    for (final locale in AppLocales.supported) {
      testWidgets('încape și are zonele de 48 · $name · ${locale.languageCode}', (tester) async {
        await pumpForma(tester, savedPlan: designSavedPlan(), textScale: scale, size: size, locale: locale);
        await tapVisible(tester, find.text(locale == AppLocales.ro ? 'Mută sau sari peste' : 'Move or skip'));
        await tapVisible(tester, find.text(locale == AppLocales.ro ? 'Sari peste' : 'Skip'));
        expect(tester.takeException(), isNull);
        expect(find.byType(TodayScreen), findsOneWidget);
        // Pe ecranul mic lista a rămas derulată la card: rândul de sus nu e construit până nu urcăm.
        tester
            .state<ScrollableState>(find.descendant(of: find.byType(TodayScreen), matching: find.byType(Scrollable)).first)
            .position
            .jumpTo(0);
        await tester.pumpAndSettle();
        expect(find.text(locale == AppLocales.ro ? 'Ai sărit peste ziua asta' : 'You skipped today'), findsOneWidget);
        checkScreenTargets<TodayScreen>(tester);
        await tapVisible(tester, find.text(locale == AppLocales.ro ? 'Anulează' : 'Undo'));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
