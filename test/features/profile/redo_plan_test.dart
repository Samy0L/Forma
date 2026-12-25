import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/onboarding/presentation/scan_screen.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/profile/presentation/profile_screen.dart';
import 'package:forma/features/profile/presentation/redo_plan_sheet.dart';
import 'package:forma/features/today/presentation/today_screen.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';

/// „Refă planul” din Profil (Etapa 12E, RefaPlanul.dc.html, Profil.dc.html, DESIGN-ajustari.md §2).
/// Azi e vineri, 18 decembrie 2026; planul din design a pornit luni, 14 decembrie.
void main() {
  setUpAll(loadAppFonts);

  SavedPlan plan() => SavedPlan(
    input: designInput(),
    variant: 0,
    startedOn: DateTime(2026, 12, 14),
    photoReminder: true,
    photoInterval: PhotoInterval.twoWeeks,
    photoDay: Weekday.sunday,
    photosLocalOnly: true,
  );

  WorkoutHistory history() => WorkoutHistory([
    workoutOn(DateTime(2026, 12, 14), [
      exerciseLog(ExerciseId.machineChestPress, weightKg: 25, amounts: [12, 12, 11]),
    ], id: 'w-mon'),
    workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 65)], id: 'w-wed'),
  ]);

  Future<ProviderContainer> openSheet(
    WidgetTester tester, {
    Size size = designScreen,
    double textScale = 1,
    Locale locale = AppLocales.ro,
  }) async {
    final container = await pumpForma(
      tester,
      route: AppRoutes.profile,
      savedPlan: plan(),
      history: history(),
      size: size,
      textScale: textScale,
      locale: locale,
    );
    await tapVisible(tester, find.byKey(const Key('profile-redo-plan')));
    return container;
  }

  testWidgets('rândul din Profil › Antrenament: profilul și data planului', (tester) async {
    await pumpForma(tester, route: AppRoutes.profile, savedPlan: plan());
    expect(find.text('Profil echipament'), findsNothing);
    expect(find.text('Refă planul'), findsOneWidget);
    expect(find.text('Sală · din 14 dec.'), findsOneWidget);
  });

  testWidgets('foaia: ce rămâne și ce se schimbă', (tester) async {
    await openSheet(tester);
    expect(find.byType(RedoPlanSheet), findsOneWidget);
    expect(find.text('PLANUL DE ACUM · DIN 14 DEC.'), findsOneWidget);
    expect(find.text('REFACI PLANUL?'), findsOneWidget);
    expect(
      find.text('Reiei pașii de la echipament: fotografiezi aparatele, verifici greutățile și alegi zilele. '
          'Durează cam 3 minute.'),
      findsOneWidget,
    );
    expect(find.text('RĂMÂN'), findsOneWidget);
    expect(find.text('Istoricul antrenamentelor și recordurile'), findsOneWidget);
    expect(find.text('Greutățile la care ai ajuns, ca punct de plecare'), findsOneWidget);
    expect(find.text('Seria, pozele de progres și setările calendarului'), findsOneWidget);
    expect(find.text('SE SCHIMBĂ'), findsOneWidget);
    expect(
      find.text('Planul de acum se încheie azi. Antrenamentele viitoare din calendar se înlocuiesc cu cele noi.'),
      findsOneWidget,
    );
    expect(find.descendant(of: find.byType(RedoPlanSheet), matching: find.text('Refă planul')), findsOneWidget);
    expect(find.text('Renunță'), findsOneWidget);
  });

  for (final (name, close) in [
    ('X', (WidgetTester t) => t.tap(find.bySemanticsLabel('Închide'))),
    ('Renunță', (WidgetTester t) => t.tap(find.text('Renunță'))),
  ]) {
    testWidgets('„$name” închide foaia fără nicio schimbare', (tester) async {
      final container = await openSheet(tester);
      final before = container.read(savedPlanProvider);
      final onboarding = container.read(onboardingProvider);
      await close(tester);
      await tester.pumpAndSettle();
      expect(find.byType(RedoPlanSheet), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(container.read(savedPlanProvider), same(before));
      expect(container.read(onboardingProvider), same(onboarding));
      expect(container.read(onboardingProvider).redo, isFalse);
    });
  }

  testWidgets('„Refă planul” deschide Scanarea cu aparatele de acum; înapoi la Profil, planul vechi rămâne',
      (tester) async {
    final container = await openSheet(tester);
    final before = container.read(savedPlanProvider);
    await tester.tap(find.byKey(const Key('redo-plan-confirm')));
    await tester.pumpAndSettle();
    expect(find.byType(RedoPlanSheet), findsNothing);
    expect(find.byType(ScanScreen), findsOneWidget);
    expect(find.text('Gata (5)'), findsOneWidget, reason: 'aparatele planului de acum, confirmate');
    final state = container.read(onboardingProvider);
    expect(state.redo, isTrue);
    expect(state.strength[ExerciseId.machineChestPress]?.weightKg, 25);
    expect(state.strength[ExerciseId.machineChestPress]?.reps, 11);

    // Omul iese la jumătate: planul vechi rămâne neatins.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(container.read(savedPlanProvider), same(before));
    expect(await container.read(planRepositoryProvider).load(), before);
  });

  testWidgets('fluxul întreg: planul nou înlocuiește planul de azi; istoricul și setările pozelor rămân',
      (tester) async {
    final container = await openSheet(tester);
    // O săritură azi, pe programul vechi: planul nou nu o mai poartă.
    await container.read(scheduleChangesProvider.notifier).skip(
      container.read(currentWeekScheduleProvider)!.slotOn(DateTime(2026, 12, 18))!,
    );
    await tester.tap(find.byKey(const Key('redo-plan-confirm')));
    await tester.pumpAndSettle();

    // Scanare → Echipament → Forță → Zile → Plan.
    await tester.tap(find.text('Gata (5)'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuă cu 5 aparate'));
    expect(find.text('CE RIDICI ACUM?'), findsOneWidget);
    await tapVisible(tester, find.text('Continuă'));
    expect(find.text('CÂND TE ANTRENEZI?'), findsOneWidget);
    // Altă zi: marți în loc de miercuri.
    await tapVisible(tester, find.byType(DayToggle).at(2));
    await tapVisible(tester, find.byType(DayToggle).at(1));
    await tapVisible(tester, find.text('Construiește planul'));
    await tapVisible(tester, find.text('Salvează și începe'));

    expect(find.byType(TodayScreen), findsOneWidget);
    final saved = container.read(savedPlanProvider)!;
    expect(saved.startedOn, DateTime(2026, 12, 18));
    expect(saved.input.days, {Weekday.monday, Weekday.tuesday, Weekday.friday});
    expect(saved.input.strength[ExerciseId.legPress]?.weightKg, 65);
    expect(saved.photoInterval, PhotoInterval.twoWeeks);
    expect(saved.photoDay, Weekday.sunday);
    expect(saved.photosLocalOnly, isTrue);
    expect(await container.read(planRepositoryProvider).load(), saved);
    expect(container.read(workoutHistoryProvider).workouts.map((w) => w.id), ['w-mon', 'w-wed']);
    expect(container.read(scheduleChangesProvider).skips, isEmpty);
    expect(container.read(onboardingProvider).redo, isFalse, reason: 'starea fluxului se golește');
    expect(find.text('Începe antrenamentul'), findsOneWidget, reason: 'vineri rămâne zi de antrenament');
  });

  for (final (size, scale, locale) in [
    (designScreen, 1.0, AppLocales.ro),
    (designScreen, 1.3, AppLocales.ro),
    (const Size(320, 640), 1.3, AppLocales.ro),
    (const Size(320, 640), 1.3, AppLocales.en),
  ]) {
    testWidgets('zone de 48 și text mărit: ${size.width.toInt()} px, ×$scale, ${locale.languageCode}', (tester) async {
      await openSheet(tester, size: size, textScale: scale, locale: locale);
      expect(tester.takeException(), isNull);
      final sheet = find.byType(RedoPlanSheet);
      checkTouchTargets(tester, find.descendant(of: sheet, matching: find.byType(Scrollable)).first, {}, within: sheet);
      for (final key in [const Key('redo-plan-confirm')]) {
        expect(tester.getSize(find.byKey(key)).height, greaterThanOrEqualTo(48));
      }
      final cancel = find.text(locale == AppLocales.ro ? 'Renunță' : 'Cancel');
      expect(tester.getSize(find.ancestor(of: cancel, matching: find.byType(Pressable)).first).height, 48);
      // Butoanele de jos rămân pe ecran, iar conținutul se derulează.
      final screen = tester.getSize(find.byType(RedoPlanSheet).first);
      expect(tester.getBottomLeft(find.byKey(const Key('redo-plan-confirm'))).dy, lessThanOrEqualTo(size.height));
      expect(screen.height, lessThanOrEqualTo(size.height));
    });
  }
}
