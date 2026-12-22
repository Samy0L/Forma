import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/calendar/data/calendar_gateway.dart';
import 'package:forma/features/calendar/domain/free_days.dart';
import 'package:forma/features/calendar/presentation/calendar_controller.dart';
import 'package:forma/features/calendar/presentation/calendar_permission_screen.dart';
import 'package:forma/features/calendar/presentation/calendar_settings_screen.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/presentation/move_day_screen.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/today/presentation/session_options_sheet.dart';
import 'package:forma/features/workout/presentation/extra_workout_screen.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';
import 'package:forma/features/workout/presentation/workout_screen.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

void checkScreenTargets<T extends Widget>(WidgetTester tester) {
  final screen = find.byType(T);
  checkTouchTargets(
    tester,
    find.descendant(of: screen, matching: find.byType(Scrollable)).first,
    {},
    within: screen,
  );
}

/// Vineri, 18 decembrie 2026 (designNow); planul are luni, miercuri și vineri.
final friday = DateTime(2026, 12, 18);

void main() {
  setUpAll(loadAppFonts);

  Future<void> openOptions(WidgetTester tester) async {
    await tapVisible(tester, find.text('Mută sau sari peste'));
    expect(find.byType(SessionOptionsSheet), findsOneWidget);
  }

  testWidgets('Azi → opțiunile sesiunii: Mută, Sari peste, nota despre pauză și antrenamentul în plus', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan());
    await openOptions(tester);
    expect(find.text('Mută pe altă zi'), findsOneWidget);
    expect(find.text('Alegi o zi liberă din săptămâna asta.'), findsOneWidget);
    expect(find.text('Sari peste'), findsOneWidget);
    expect(find.textContaining('nu mai încape săptămâna asta. Seria și progresia nu se pierd.'), findsOneWidget);
    expect(find.textContaining('„pauză” o dată la 4 săptămâni'), findsOneWidget);
    expect(find.text('Ai chef de încă o sesiune într-o zi liberă?'), findsOneWidget);
    expect(find.text('Antrenament în plus'), findsOneWidget);
  });

  testWidgets('„Sari peste”: ziua apare sărită, nu ratată, iar cardul trece la sesiunea următoare', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await openOptions(tester);
    await tapVisible(tester, find.text('Sari peste'));
    expect(find.byType(SessionOptionsSheet), findsNothing);
    expect(container.read(scheduleChangesProvider).skips, {friday});
    expect(find.bySemanticsLabel('Vineri, azi, sărit'), findsOneWidget);
    expect(find.textContaining('LUNI'), findsOneWidget, reason: 'cardul arată sesiunea de luni');
  });

  testWidgets('MutaZi fără calendar: azi și zilele libere, „Mută pe sâmbătă”, apoi Azi arată „Mâine”', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await openOptions(tester);
    await tapVisible(tester, find.text('Mută pe altă zi'));
    expect(currentPath(container), AppRoutes.moveDay);
    expect(find.text('CÂND ÎL FACI?'), findsOneWidget);
    expect(find.text('Azi, vineri 18'), findsOneWidget);
    expect(find.text('Sâmbătă 19'), findsOneWidget);
    expect(find.text('Duminică 20'), findsOneWidget);
    expect(find.text('Ziua planificată'), findsOneWidget);
    expect(find.text('Zi fără antrenament'), findsNWidgets(2));
    expect(find.text('RECOMANDAT'), findsNothing, reason: 'fără orele ocupate nu se recomandă nimic');
    expect(find.text('Rămâne azi'), findsOneWidget);
    expect(find.text('Programul rămâne neschimbat.'), findsOneWidget);
    checkScreenTargets<MoveDayScreen>(tester);

    await tapVisible(tester, find.bySemanticsLabel(RegExp('^Sâmbătă 19')));
    expect(find.textContaining('După mutare:'), findsOneWidget);
    await tapVisible(tester, find.text('Mută pe sâmbătă'));
    expect(container.read(scheduleChangesProvider).moves, {friday: DateTime(2026, 12, 19)});
    expect(currentPath(container), AppRoutes.today);
    expect(find.textContaining('MÂINE'), findsOneWidget);
  });

  testWidgets('MutaZi cu orele ocupate: ziua liberă e RECOMANDATĂ, cea ocupată spune când', (tester) async {
    final gateway = InMemoryCalendarGateway(
      accessState: CalendarAccess.granted,
      otherEvents: [TimeRange(DateTime(2026, 12, 20, 17, 30), DateTime(2026, 12, 20, 19))],
    );
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), calendarGateway: gateway);
    await container.read(calendarProvider.notifier).setSuggestFreeDays(true);
    container.read(routerProvider).push(AppRoutes.moveDayOf(friday));
    await tester.pumpAndSettle();
    expect(find.text('RECOMANDAT'), findsOneWidget);
    expect(find.text('Liber toată ziua'), findsOneWidget);
    expect(find.text('Ocupat 17:30–19:00 · liber dimineața'), findsOneWidget);
    expect(find.text('Ziua planificată · liber toată ziua'), findsOneWidget);
    expect(
      find.text('Din calendarul tău citim doar orele ocupate, fără titluri. Nimic nu pleacă de pe telefon.'),
      findsOneWidget,
    );
    expect(find.text('Mută pe sâmbătă'), findsOneWidget, reason: 'ziua recomandată e aleasă implicit');
  });

  testWidgets('Antrenament în plus: de ce, starea mușchilor, „Altă variantă” și „Începe”', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    await openOptions(tester);
    await tapVisible(tester, find.text('Antrenament în plus'));
    expect(currentPath(container), AppRoutes.extraWorkout);
    expect(find.text('CORP ÎNTREG'), findsOneWidget);
    expect(find.text('N-ai lucrat în ultimele 3 zile, așa că azi lucrezi tot corpul.'), findsOneWidget);
    expect(find.bySemanticsLabel('Picioare: odihnit'), findsOneWidget);
    expect(find.text('Programul planificat nu se schimbă.'), findsOneWidget);
    checkScreenTargets<ExtraWorkoutScreen>(tester);

    await tapVisible(tester, find.text('Altă variantă'));
    await tapVisible(tester, find.text('Începe'));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    final open = container.read(workoutHistoryProvider).open;
    expect(open, isNotNull);
    expect(open!.isExtra, isTrue);
    expect(container.read(scheduleChangesProvider), ScheduleChanges.none, reason: 'programul nu se schimbă');
  });

  testWidgets('Plan: ziua de azi are „Mută sau sari peste”; după săritură, „Săptămâna asta: sărit”', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.plan);
    await tapVisible(tester, find.textContaining('Vineri').first);
    expect(find.text('Mută sau sari peste'), findsOneWidget);
    final schedule = container.read(currentWeekScheduleProvider)!;
    await container.read(scheduleChangesProvider.notifier).skip(schedule.slotOn(friday)!);
    await tester.pumpAndSettle();
    expect(find.text('Săptămâna asta: sărit'), findsOneWidget);
    expect(find.text('Mută sau sari peste'), findsNothing);
  });

  testWidgets('Setări calendar: explicația, accesul, calendarul, ora și oprirea (cu nota despre dezinstalare)', (
    tester,
  ) async {
    final gateway = InMemoryCalendarGateway();
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      route: AppRoutes.profile,
      calendarGateway: gateway,
    );
    expect(find.text('Oprit'), findsOneWidget);
    await tapVisible(tester, find.bySemanticsLabel('Calendar, Oprit'));
    expect(currentPath(container), AppRoutes.profileCalendar);
    expect(find.text('Forma · Antrenament'), findsOneWidget);
    checkScreenTargets<CalendarSettingsScreen>(tester);

    // „Nu acum”: nimic nu se cere.
    await tapVisible(tester, find.bySemanticsLabel('Antrenamentele în calendar'));
    expect(find.byType(CalendarPermissionScreen), findsOneWidget);
    expect(find.text('ANTRENAMENTELE, ÎN CALENDARUL TĂU'), findsOneWidget);
    await tapVisible(tester, find.text('Nu acum'));
    expect(gateway.accessState, CalendarAccess.notDetermined);
    expect(container.read(calendarProvider).settings.enabled, isFalse);

    // „Continuă” → dialogul sistemului → sincronizarea pornește în calendarul principal.
    await tapVisible(tester, find.bySemanticsLabel('Antrenamentele în calendar'));
    await tapVisible(tester, find.text('Continuă'));
    expect(gateway.accessState, CalendarAccess.granted);
    expect(container.read(calendarProvider).settings.calendarId, 'personal');
    expect(gateway.events, isNotEmpty);
    expect(find.text('Personal'), findsOneWidget);
    expect(
      find.text(
        'Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.',
      ),
      findsOneWidget,
    );

    await tapVisible(tester, find.bySemanticsLabel('Mai târziu'));
    expect(container.read(calendarProvider).settings.startMinutes, 18 * 60 + 30);
    expect(gateway.events.values.every((e) => e.spec.start.hour == 18 && e.spec.start.minute == 30), isTrue);

    await tapVisible(tester, find.text('Oprește și șterge evenimentele Forma'));
    expect(gateway.events, isEmpty);
    expect(container.read(calendarProvider).settings.enabled, isFalse);
  });

  testWidgets('Setări calendar fără acces: spune de ce și duce la Setări', (tester) async {
    final gateway = InMemoryCalendarGateway(accessState: CalendarAccess.denied);
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      route: AppRoutes.profile,
      calendarGateway: gateway,
    );
    container.read(routerProvider).push(AppRoutes.profileCalendar);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.bySemanticsLabel('Antrenamentele în calendar'));
    expect(find.byType(CalendarPermissionScreen), findsNothing);
    expect(find.text('Forma nu are acces la calendar. Evenimentele puse deja rămân cum erau.'), findsOneWidget);
    expect(find.text('Deschide Setările'), findsOneWidget);
    expect(container.read(calendarProvider).settings.enabled, isFalse);
  });

  test('ruta MutaZi păstrează data', () {
    expect(AppRoutes.moveDayOf(DateTime(2026, 1, 5)), '/schedule/move?day=2026-01-05');
    expect(WeekSchedule.mondayOf(friday), DateTime(2026, 12, 14));
  });

  for (final locale in [AppLocales.ro, AppLocales.en]) {
    testWidgets('ecranele noi încap pe 320×568 cu text 1,3× (${locale.languageCode})', (tester) async {
      final gateway = InMemoryCalendarGateway(
        accessState: CalendarAccess.granted,
        otherEvents: [TimeRange(DateTime(2026, 12, 20, 17, 30), DateTime(2026, 12, 20, 19))],
      );
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        calendarGateway: gateway,
        size: const Size(320, 568),
        textScale: 1.3,
        locale: locale,
      );
      await container.read(calendarProvider.notifier).enable('personal');
      await container.read(calendarProvider.notifier).setSuggestFreeDays(true);
      final router = container.read(routerProvider);
      final schedule = container.read(currentWeekScheduleProvider)!;
      final slot = schedule.slotOn(friday)!;
      final context = tester.element(find.byType(Scrollable).first);
      unawaited(showSessionOptions(context, session: slot.session!, on: friday));
      await tester.pumpAndSettle();
      expect(find.byType(SessionOptionsSheet), findsOneWidget);
      Navigator.of(tester.element(find.byType(SessionOptionsSheet))).pop();
      await tester.pumpAndSettle();
      for (final route in [
        AppRoutes.moveDayOf(friday),
        AppRoutes.extraWorkout,
        AppRoutes.profileCalendar,
        AppRoutes.calendarAccess,
      ]) {
        router.push(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: route);
        router.pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
