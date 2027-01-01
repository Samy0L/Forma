import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/nutrition/domain/food.dart';
import 'package:forma/features/nutrition/domain/nutrition_calculator.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/nutrition/domain/nutrition_profile.dart';
import 'package:forma/features/nutrition/domain/nutrition_settings.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/nutrition/presentation/nutrition_l10n.dart';
import 'package:forma/features/nutrition/presentation/nutrition_widgets.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show Sex;
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';

/// Ecranele de nutriție: configurarea, cardul de pe Azi, jurnalul, adăugarea și comutatorul din Profil.
void main() {
  setUpAll(loadAppFonts);

  final ro = lookupAppLocalizations(AppLocales.ro);
  final today = dateOnly(designNow);
  const card = Key('today-nutrition');
  const profileRow = Key('profile-nutrition');

  SavedPlan planWith(Sex sex) => designSavedPlan(input: designInput(sex: sex));

  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    NutritionSettings? settings,
    NutritionJournal? journal,
    SavedPlan? plan,
    CommunitySettings community = CommunitySettings.initial,
    NutritionBody? draft,
    Clock? clock,
  }) => pumpForma(
    tester,
    route: route,
    savedPlan: plan ?? designSavedPlan(),
    nutrition: settings,
    nutritionJournal: journal,
    community: community,
    clock: clock,
    setup: draft == null ? null : (c) => c.read(nutritionDraftProvider.notifier).set(draft),
  );

  Finder field(int index) => find.byType(EditableText).at(index);

  /// Textul, cu spațiile care nu se rup scrise ca spații obișnuite.
  Finder plain(String text) => find.byWidgetPredicate((w) {
    final value = switch (w) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    return value?.replaceAll('\u00A0', ' ') == text;
  });

  group('configurarea', () {
    testWidgets('oprită implicit: fără card pe Azi; din Profil pornește cu datele, apoi ținta, apoi Azi', (
      tester,
    ) async {
      final c = await open(tester, AppRoutes.today, plan: planWith(Sex.male));
      expect(find.byKey(card), findsNothing);

      await tester.tap(find.text(ro.tabProfile));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(profileRow), matching: find.text(ro.profileNutritionOff)), findsOneWidget);
      await tapVisible(tester, find.byKey(profileRow));
      expect(find.text(ro.nutritionDataTitle.toUpperCase()), findsOneWidget);

      await enterVisible(tester, field(0), '78');
      await enterVisible(tester, field(1), '180');
      await enterVisible(tester, field(2), '24');
      await tapVisible(tester, find.text(ro.nutritionActivitySitting));
      await tapVisible(tester, find.text(ro.actionContinue));

      expect(plain('2 460 kcal'), findsOneWidget);
      expect(find.text(ro.nutritionMaintainLine), findsOneWidget);
      expect(find.text(ro.nutritionEstimateNote), findsOneWidget);
      // Nimic salvat până la „Salvează ținta”.
      expect(c.read(nutritionSettingsProvider), isNull);

      await tapVisible(tester, find.text(ro.nutritionGoalLose));
      expect(plain('2 090 kcal'), findsOneWidget);
      expect(plain('Menținere: 2 460 kcal · ritm estimat: −0,3–0,4 kg pe săptămână'), findsOneWidget);
      await tapVisible(tester, find.text(ro.nutritionGoalGain));
      expect(plain('Menținere: 2 460 kcal · ritm estimat: +0,2–0,3 kg pe săptămână'), findsOneWidget);
      await tapVisible(tester, find.text(ro.nutritionGoalLose));
      await tapVisible(tester, find.text(ro.nutritionSaveTarget));

      await tester.scrollUntilVisible(find.byKey(card), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(card), findsOneWidget);
      final saved = c.read(nutritionSettingsProvider)!;
      expect(saved.enabled, isTrue);
      expect(saved.goal, NutritionGoal.lose);
      expect(saved.body, designNutrition().body);
    });

    testWidgets('„Continuă” cu date lipsă sau în afara limitelor: erorile lângă câmpuri, fără pasul 2', (tester) async {
      await open(tester, AppRoutes.nutritionData, plan: planWith(Sex.male));
      await enterVisible(tester, field(0), '29');
      await enterVisible(tester, field(1), '231');
      await enterVisible(tester, field(2), '15');
      await tapVisible(tester, find.text(ro.actionContinue));
      expect(find.text(ro.nutritionWeightError), findsOneWidget);
      expect(find.text(ro.nutritionHeightError), findsOneWidget);
      expect(find.text(ro.nutritionAgeError), findsOneWidget);
      expect(find.text(ro.nutritionActivityError), findsOneWidget);
      expect(find.text(ro.nutritionGoalTitle.toUpperCase()), findsNothing);
    });

    testWidgets('sexul vine din profil; „Nu specific” apare doar când profilul nu-l spune, cu nota lui', (
      tester,
    ) async {
      await open(tester, AppRoutes.nutritionData, plan: planWith(Sex.female));
      expect(find.text(ro.nutritionSexUnspecified), findsNothing);
      expect(tester.widget<ChoiceSegments<Sex>>(find.byType(ChoiceSegments<Sex>)).value, Sex.female);

      await open(tester, AppRoutes.nutritionData, plan: planWith(Sex.unspecified));
      expect(find.text(ro.nutritionSexUnspecified), findsOneWidget);
      expect(tester.widget<ChoiceSegments<Sex>>(find.byType(ChoiceSegments<Sex>)).value, Sex.unspecified);
      expect(find.text(ro.nutritionSexUnspecifiedNote), findsOneWidget);
    });

    testWidgets('scopul fără datele completate duce la date', (tester) async {
      await open(tester, AppRoutes.nutritionGoal);
      expect(find.text(ro.nutritionDataTitle.toUpperCase()), findsOneWidget);
    });

    testWidgets('sub 18 ani: Slăbirea și Masa musculară se văd, dar nu se pot alege', (tester) async {
      await open(tester, AppRoutes.nutritionGoal, draft: designNutrition(age: 17).body);
      expect(find.text(ro.nutritionRestrictionUnder18), findsOneWidget);
      for (final goal in [ro.nutritionGoalLose, ro.nutritionGoalGain]) {
        await tester.tap(find.text(goal), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text(ro.nutritionMaintainLine), findsOneWidget);
      }
    });

    testWidgets('vârsta de la Comunitate sub 18 ani: la fel, cu nota ei', (tester) async {
      await open(
        tester,
        AppRoutes.nutritionGoal,
        draft: designNutrition().body,
        community: const CommunitySettings(age: AgeAnswer.from16to17),
      );
      expect(find.text(ro.nutritionRestrictionAgeCategory), findsOneWidget);
      await tester.tap(find.text(ro.nutritionGoalLose), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionMaintainLine), findsOneWidget);
    });

    testWidgets('indicele sub 18,5: fără Slăbire, Masa musculară merge', (tester) async {
      await open(tester, AppRoutes.nutritionGoal, draft: designNutrition(weightKg: 55).body);
      expect(find.text(ro.nutritionRestrictionLowBmi), findsOneWidget);
      await tester.tap(find.text(ro.nutritionGoalLose), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionMaintainLine), findsOneWidget);
      await tester.tap(find.text(ro.nutritionGoalGain));
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionMaintainLine), findsNothing);
    });

    testWidgets('„Cum am calculat”: formula, factorul, cifrele și nota despre estimări', (tester) async {
      await open(tester, AppRoutes.nutritionGoal, draft: designNutrition().body);
      await tapVisible(tester, find.text(ro.nutritionHow));
      final sheet = find.byType(AppBottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text(ro.nutritionHowRestingMale('78', 180, 24))),
        findsOneWidget,
      );
      expect(find.descendant(of: sheet, matching: plain('1 790 kcal')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.textContaining('1,375')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: plain('2 460 kcal')), findsNWidgets(2));
      expect(find.descendant(of: sheet, matching: find.text(ro.nutritionEstimateNote)), findsOneWidget);
    });
  });

  group('comutatorul din Profil', () {
    testWidgets('oprește și ascunde tot, păstrează datele; repornit, totul revine', (tester) async {
      final c = await open(tester, AppRoutes.profile, settings: designNutrition(), journal: designJournal());
      await tapVisible(tester, find.byKey(profileRow));
      await tapVisible(tester, find.byType(ToggleSwitch));
      expect(c.read(nutritionEnabledProvider), isFalse);
      // Fără drumuri spre ecranele ascunse.
      expect(find.text(ro.nutritionJournalTitle), findsNothing);
      expect(find.text(ro.nutritionSettingsData), findsNothing);
      await tester.tap(find.bySemanticsLabel(ro.actionClose));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(profileRow), matching: find.text(ro.profileNutritionOff)), findsOneWidget);

      await tester.tap(find.text(ro.tabToday));
      await tester.pumpAndSettle();
      final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
      for (var at = 0.0; at <= list.position.maxScrollExtent; at += 200) {
        list.position.jumpTo(at);
        await tester.pump();
        expect(find.byKey(card), findsNothing);
      }
      for (final route in [AppRoutes.nutritionJournal, AppRoutes.nutritionAdd]) {
        c.read(routerProvider).go(route);
        await tester.pumpAndSettle();
        expect(find.text(ro.nutritionJournalTitle.toUpperCase()), findsNothing);
        expect(c.read(routerProvider).state.uri.path, AppRoutes.today);
      }

      expect(c.read(nutritionJournalProvider).dayOf(today).entries, hasLength(6));
      await c.read(nutritionSettingsProvider.notifier).setEnabled(true);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(card), 200, scrollable: find.byType(Scrollable).first);
      expect(find.descendant(of: find.byKey(card), matching: plain('1 021 din 2 460 kcal')), findsOneWidget);
    });
  });

  group('cardul de pe Azi', () {
    testWidgets('caloriile din țintă, macronutrienții și bara cu valorile reale', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, AppRoutes.today, settings: designNutrition(), journal: designJournal());
      await tester.scrollUntilVisible(find.byKey(card), 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.byKey(card));
      await tester.pumpAndSettle();
      expect(plain('1 021 din 2 460 kcal'), findsOneWidget);
      expect(plain('74 / 125 g'), findsOneWidget);
      final bar = tester.getSemantics(find.byType(CaloriesBar)).getSemanticsData();
      expect((bar.role, bar.value, bar.minValue, bar.maxValue), (SemanticsRole.progressBar, '1021', '0', '2460'));
      semantics.dispose();
    });

    testWidgets('scopul nu mai e permis: ținta pe Menținere, cu nota', (tester) async {
      final c = await open(tester, AppRoutes.today, settings: designNutrition(goal: NutritionGoal.lose, age: 17));
      expect(c.read(nutritionTargetProvider)!.restriction, GoalRestriction.under18);
      await tester.scrollUntilVisible(
        find.text(ro.nutritionMovedToMaintenance),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        plain('0 din ${grouped(c.read(nutritionTargetProvider)!.maintenanceKcal).replaceAll('\u00A0', ' ')} kcal'),
        findsOneWidget,
      );
    });

    testWidgets('„Adaugă masa”: masa după oră, de schimbat în foaie, apoi jurnalul', (tester) async {
      final c = await open(tester, AppRoutes.today, settings: designNutrition());
      await tapVisible(tester, find.text(ro.nutritionAddMeal));
      // 9:30.
      expect(find.text(ro.nutritionAddTo(ro.nutritionMealBreakfast)), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'avocado');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('food-avocado')));
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionSource), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(ro.nutritionLess));
      await tester.pumpAndSettle();
      expect(plain('½ bucată'), findsOneWidget);
      expect(plain('≈ 100 g, fără coajă și sâmbure'), findsOneWidget);
      expect(plain('160'), findsOneWidget);
      await tapVisible(tester, find.text(ro.nutritionMealSnacks));
      await tapVisible(tester, find.text(ro.nutritionAddTo(ro.nutritionMealSnacks)));

      expect(find.text(ro.nutritionJournalTitle.toUpperCase()), findsOneWidget);
      final entry = c.read(nutritionJournalProvider).dayOf(today).entries.single;
      expect((entry.foodId, entry.meal, entry.grams, entry.kcal), ('avocado', Meal.snacks, 100, 160));
      // Înapoi din jurnal: Azi, nu căutarea.
      await tester.tap(find.bySemanticsLabel(ro.actionBack));
      await tester.pumpAndSettle();
      expect(c.read(routerProvider).state.uri.path, AppRoutes.today);
    });
  });

  group('jurnalul', () {
    testWidgets('mesele în ordine, cu sumele lor, starea goală și „mai ai”', (tester) async {
      await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: designJournal());
      expect(find.text('Azi, vineri 18 dec.'), findsOneWidget);
      expect(plain('mai ai 1 439'), findsOneWidget);
      expect(plain('MIC DEJUN · 408 kcal'), findsOneWidget);
      expect(find.text('Piept de pui, la grătar'), findsOneWidget);
      final tops = [
        for (final meal in [
          ro.nutritionMealBreakfast,
          ro.nutritionMealLunch,
          ro.nutritionMealDinner,
          ro.nutritionMealSnacks,
        ])
          tester.getTopLeft(find.bySemanticsLabel(ro.nutritionAddTo(meal))).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.text(ro.nutritionMealEmpty), findsOneWidget);
      // Faza 2: „Poza farfuriei” nu apare.
      expect(find.textContaining('farfuri'), findsNothing);
    });

    testWidgets('zilele trecute se văd cu ținta lor; în viitor nu se poate merge', (tester) async {
      final yesterday = DateTime(2026, 12, 17);
      final journal = designJournal().withDay(
        NutritionDay(
          date: yesterday,
          entries: [foodEntry('banana', Meal.snacks, FoodUnit.piece, 1, at: yesterday)],
          target: DayTarget(kcal: 2090, protein: 125, fat: 63, carbs: 257, savedAt: yesterday),
        ),
      );
      await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: journal);
      AppIconButton next() =>
          tester.widget(find.byWidgetPredicate((w) => w is AppIconButton && w.semanticLabel == ro.nutritionNextDay));
      expect(next().onPressed, isNull);
      await tester.tap(find.bySemanticsLabel(ro.nutritionPreviousDay));
      await tester.pumpAndSettle();
      expect(find.text('Ieri, joi 17 dec.'), findsOneWidget);
      expect(plain('105 din 2 090 kcal'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(ro.nutritionPreviousDay));
      await tester.pumpAndSettle();
      expect(find.text('Miercuri 16 dec.'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(ro.nutritionNextDay));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(ro.nutritionNextDay));
      await tester.pumpAndSettle();
      expect(find.text('Azi, vineri 18 dec.'), findsOneWidget);
      expect(next().onPressed, isNull);
    });

    testWidgets('o zi din viitor cerută printr-un link e azi', (tester) async {
      await open(tester, AppRoutes.nutritionJournalOf(DateTime(2027, 1, 5)), settings: designNutrition());
      expect(find.text('Azi, vineri 18 dec.'), findsOneWidget);
    });

    testWidgets('peste țintă: text neutru, bara rămâne neagră și plină, fără roșu', (tester) async {
      final journal = NutritionJournal.empty.withDay(
        NutritionDay(date: today, entries: [foodEntry('oil-avocado', Meal.lunch, FoodUnit.gram, 300)]),
      );
      await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: journal);
      expect(plain('ai trecut de țintă cu 192 kcal'), findsOneWidget);
      final colors = [
        for (final box in tester.widgetList<ColoredBox>(
          find.descendant(of: find.byType(CaloriesBar), matching: find.byType(ColoredBox)),
        ))
          box.color,
      ];
      expect(colors, [AppColors.track, AppColors.ink]);
      final texts = tester.widgetList<Text>(find.byType(Text));
      expect(texts.any((t) => t.style?.color == AppColors.danger || t.style?.color == AppColors.muscle), isFalse);
    });

    testWidgets('„+” la o masă: se adaugă acolo, fără alegerea mesei, și se întoarce la jurnal', (tester) async {
      final c = await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: designJournal());
      await tapVisible(tester, find.bySemanticsLabel(ro.nutritionAddTo(ro.nutritionMealDinner)));
      await tester.tap(find.byKey(const ValueKey('food-rice-white-boiled')));
      await tester.pumpAndSettle();
      expect(find.byType(AppChip), findsNothing);
      await tester.tap(find.text(ro.nutritionUnitGram));
      await tester.pumpAndSettle();
      // O cană are 158 g: gramele pornesc de la 160.
      expect(tester.widget<EditableText>(find.byType(EditableText).last).controller.text, '160');
      await tester.tap(
        find.descendant(of: find.byType(PrimaryButton), matching: find.text(ro.nutritionAddTo(ro.nutritionMealDinner))),
      );
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionJournalTitle.toUpperCase()), findsOneWidget);
      expect(c.read(nutritionJournalProvider).dayOf(today).kcalOf(Meal.dinner), 208);
    });

    testWidgets('un aliment atins se schimbă (cantitatea, masa) sau se șterge', (tester) async {
      final c = await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: designJournal());
      const row = ValueKey('journal-egg-boiled-breakfast');
      NutritionDay day() => c.read(nutritionJournalProvider).dayOf(today);
      await tapVisible(tester, find.byKey(row));
      await tester.tap(find.bySemanticsLabel(ro.nutritionMore));
      await tester.pumpAndSettle();
      expect(plain('2 ½ bucăți'), findsOneWidget);
      await tapVisible(tester, find.byWidgetPredicate((w) => w is AppChip && w.label == ro.nutritionMealDinner));
      await tapVisible(tester, find.text(ro.nutritionSaveEntry));
      expect(day().entriesOf(Meal.dinner).single.amount, 2.5);

      await tapVisible(tester, find.byKey(row));
      await tapVisible(tester, find.text(ro.nutritionDeleteEntry));
      expect(day().entriesOf(Meal.dinner), isEmpty);
      expect(find.byKey(row), findsNothing);
    });

    testWidgets('un aliment care nu e în lista aplicației: se poate muta sau șterge, nu recalcula', (tester) async {
      final egg = foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 2);
      final unknown = JournalEntry(
        id: 'x',
        foodId: 'din-viitor',
        meal: egg.meal,
        unit: egg.unit,
        amount: egg.amount,
        grams: egg.grams,
        nutrients: egg.nutrients,
        addedAt: egg.addedAt,
        updatedAt: egg.updatedAt,
      );
      final c = await open(
        tester,
        AppRoutes.nutritionJournal,
        settings: designNutrition(),
        journal: NutritionJournal.empty.withDay(NutritionDay(date: today, entries: [unknown])),
      );
      await tapVisible(tester, find.text(ro.nutritionUnknownFood));
      expect(find.bySemanticsLabel(ro.nutritionMore), findsNothing);
      await tapVisible(tester, find.byWidgetPredicate((w) => w is AppChip && w.label == ro.nutritionMealLunch));
      await tapVisible(tester, find.text(ro.nutritionSaveEntry));
      final moved = c.read(nutritionJournalProvider).dayOf(today).entries.single;
      expect((moved.meal, moved.kcal), (Meal.lunch, egg.kcal));
    });
  });

  group('gramele scrise de mână', () {
    Finder gramsField() => find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(EditableText));
    String shown(WidgetTester tester) => tester.widget<EditableText>(gramsField()).controller.text;

    Future<ProviderContainer> openGrams(WidgetTester tester, {Size size = designScreen, double textScale = 1}) async {
      final c = await pumpForma(
        tester,
        route: AppRoutes.nutritionAdd,
        size: size,
        textScale: textScale,
        savedPlan: designSavedPlan(),
        nutrition: designNutrition(),
      );
      await tapVisible(tester, find.byKey(const ValueKey('food-egg-boiled')));
      expect(gramsField(), findsNothing, reason: 'la bucăți rămân doar − și +');
      await tapVisible(tester, find.text(ro.nutritionUnitGram));
      return c;
    }

    testWidgets('tastatură numerică; caloriile urmează cifra; se adaugă exact cât s-a scris', (tester) async {
      final c = await openGrams(tester);
      final field = tester.widget<EditableText>(gramsField());
      expect(field.keyboardType, TextInputType.number);
      await tester.enterText(gramsField(), '247');
      await tester.pumpAndSettle();
      expect(plain('383'), findsOneWidget);
      await tester.tap(find.text(ro.nutritionAddTo(ro.nutritionMealBreakfast)).last);
      await tester.pumpAndSettle();
      final entry = c.read(nutritionJournalProvider).dayOf(today).entries.single;
      expect((entry.unit, entry.amount, entry.grams, entry.kcal), (FoodUnit.gram, 247, 247, 383));
    });

    testWidgets('− și + rămân pentru pași mici și scriu în câmp', (tester) async {
      await openGrams(tester);
      await tester.enterText(gramsField(), '247');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(ro.nutritionMore));
      await tester.pumpAndSettle();
      expect(shown(tester), '250');
      await tester.tap(find.bySemanticsLabel(ro.nutritionLess));
      await tester.pumpAndSettle();
      expect(shown(tester), '240');
    });

    testWidgets('gol, 0 sau peste 2000: eroarea lângă câmp și nimic adăugat', (tester) async {
      final c = await openGrams(tester);
      final add = find.text(ro.nutritionAddTo(ro.nutritionMealBreakfast)).last;
      await tester.enterText(gramsField(), '');
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionGramsError), findsNothing, reason: 'încă scrie');
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text(ro.nutritionGramsError), findsOneWidget);
      for (final bad in ['0', '2001']) {
        await tester.enterText(gramsField(), bad);
        await tester.pumpAndSettle();
        expect(find.text(ro.nutritionGramsError), findsOneWidget, reason: bad);
        await tester.tap(add);
        await tester.pumpAndSettle();
      }
      expect(c.read(nutritionJournalProvider).isEmpty, isTrue);
      await tester.enterText(gramsField(), '12a');
      await tester.pumpAndSettle();
      expect(shown(tester), '12', reason: 'doar cifre');
      expect(find.text(ro.nutritionGramsError), findsNothing);
    });

    testWidgets('un aliment din jurnal: câmpul pornește de la gramele lui', (tester) async {
      final c = await open(tester, AppRoutes.nutritionJournal, settings: designNutrition(), journal: designJournal());
      await tapVisible(tester, find.byKey(const ValueKey('journal-avocado-breakfast')));
      expect(shown(tester), '70');
      await tester.enterText(gramsField(), '85');
      await tapVisible(tester, find.text(ro.nutritionSaveEntry));
      final entry = c.read(nutritionJournalProvider).dayOf(today).entries.firstWhere((e) => e.foodId == 'avocado');
      expect((entry.grams, entry.kcal), (85, 136));
    });

    for (final (name, size, scale) in [('390', designScreen, 1.3), ('320', smallScreen, 1.3)]) {
      testWidgets('cu tastatura deschisă, pe $name și text mărit: câmpul și butonul se văd', (tester) async {
        await openGrams(tester, size: size, textScale: scale);
        const keyboard = 260.0;
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        await tester.tap(gramsField());
        await tester.pumpAndSettle();
        final free = size.height - keyboard;
        expect(tester.getRect(find.byType(PrimaryButton).last).bottom, lessThanOrEqualTo(free));
        final field = tester.getRect(gramsField());
        expect(field.bottom, lessThanOrEqualTo(tester.getRect(find.byType(PrimaryButton).last).top));
        expect(field.top, greaterThan(0));
      });
    }
  });

  testWidgets('căutarea fără rezultat o spune', (tester) async {
    await open(tester, AppRoutes.nutritionAdd, settings: designNutrition());
    await tester.enterText(find.byType(EditableText), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(ro.nutritionNoResults('xyz')), findsOneWidget);
  });

  group('textele', () {
    final en = lookupAppLocalizations(AppLocales.en);
    String flat(String text) => text.replaceAll('\u00A0', ' ');

    test('cu spațiu la mii', () {
      expect(
        [
          for (final n in [0, 950, 2450, 12345]) flat(grouped(n)),
        ],
        ['0', '950', '2 450', '12 345'],
      );
    });

    test('cantitățile în română', () {
      String piece(double n) => flat(amountLabel(ro, FoodUnit.piece, n));
      expect([0.5, 1.0, 1.5, 2.0, 19.5, 20.0].map(piece), [
        '½ bucată',
        '1 bucată',
        '1 ½ bucăți',
        '2 bucăți',
        '19 ½ bucăți',
        '20 de bucăți',
      ]);
      expect(flat(amountLabel(ro, FoodUnit.tablespoon, 1)), '1 lingură');
      expect(flat(amountLabel(ro, FoodUnit.gram, 1500)), '1 500 g');
    });

    test('cantitățile și numerele în engleză', () {
      expect(flat(amountLabel(en, FoodUnit.piece, 1.5)), '1 ½ pieces');
      expect(flat(amountLabel(en, FoodUnit.cup, 0.5)), '½ cup');
      expect(decimal(en, 78.5), '78.5');
      expect(decimal(ro, 78.5), '78,5');
      expect(journalDayLabel(en, today, today), 'Today, Friday, Dec 18');
    });
  });
}
