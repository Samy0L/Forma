import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/nutrition/domain/nutrition_profile.dart';
import 'package:forma/features/nutrition/domain/nutrition_settings.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show Sex;
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/nutrition_fixtures.dart';
import '../support/plan_fixtures.dart';
import '../support/touch_targets.dart';
import '../support/workout_fixtures.dart';

/// Auditul de accesibilitate al ecranelor principale (Etapa 8, pasul 8C):
/// - fiecare element apăsabil are o etichetă pentru TalkBack / VoiceOver;
/// - contrastul textului față de fundalul de sub el (WCAG AA: 4,5:1, 3:1 la textul mare), din
///   culorile din cod, nu din pixeli (marginile netezite ale literelor dau valori false);
/// - textul mărit la 1,3× încape pe ecranul din design și pe cel mic, în ambele limbi;
/// - zonele de atingere și dreptunghiurile citite de TalkBack / VoiceOver au 48×48, fără suprapuneri,
///   pe ecrane și pe foile deschise de pe ele (Etapa 9); excepțiile sunt numite în [_narrowTargets].
void main() {
  setUpAll(loadAppFonts);

  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);
  const signedIn = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);
  final done = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1');

  FakeAccountRepository account({Set<ConsentKind> outdated = const {}}) => FakeAccountRepository()
    ..consents = ConsentState({
      ConsentKind.terms: true,
      ConsentKind.privacy: true,
      ConsentKind.healthData: true,
      ConsentKind.analytics: true,
      ConsentKind.marketing: true,
    }, outdated: outdated)
    ..emitUser(signedIn);

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Un ecran de nutriție, cu ziua din design. [draft]: datele scrise pe NutritieDate (pentru NutritieScop).
  Future<void> nutrition(
    WidgetTester t,
    String route,
    Size size,
    Locale locale,
    double scale, {
    NutritionSettings? settings,
    NutritionSettings? draft,
  }) => pumpForma(
    t,
    route: route,
    size: size,
    locale: locale,
    textScale: scale,
    savedPlan: designSavedPlan(),
    nutrition: settings ?? designNutrition(),
    nutritionJournal: designJournal(),
    setup: draft == null ? null : (c) => c.read(nutritionDraftProvider.notifier).set(draft.body),
  );

  /// Ecranele și stările auditate; fiecare pornește aplicația cu [size], [locale] și [textScale].
  final screens = <String, Future<void> Function(WidgetTester, Size, Locale, double)>{
    'Bun venit': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.welcome, size: size, locale: locale, textScale: scale),
    'Chestionar': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.goal, size: size, locale: locale, textScale: scale),
    'Autentificare': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.accountSignIn,
      size: size,
      locale: locale,
      textScale: scale,
      accountRepository: FakeAccountRepository(),
    ),
    'Echipament': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.equipment, size: size, locale: locale, textScale: scale),
    'Forță': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.strength, size: size, locale: locale, textScale: scale),
    'Zile': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.days, size: size, locale: locale, textScale: scale),
    'Planul tău': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.onboardingPlan, size: size, locale: locale, textScale: scale),
    'Azi': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.today,
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
      history: WorkoutHistory([done]),
    ),
    'Azi, cu acorduri de reînnoit': (t, size, locale, scale) =>
        pumpForma(
          t,
          route: AppRoutes.today,
          size: size,
          locale: locale,
          textScale: scale,
          savedPlan: designSavedPlan(),
          accountRepository: account(outdated: {ConsentKind.healthData, ConsentKind.analytics, ConsentKind.marketing}),
        ).then((_) => expect(find.text(lookupAppLocalizations(locale).consentRenewalBannerTitle(3)), findsOneWidget)),
    // Din bannerul de pe Azi (ruta cere contul încărcat).
    'Acordurile tale, cu text nou': (t, size, locale, scale) async {
      await pumpForma(
        t,
        route: AppRoutes.today,
        size: size,
        locale: locale,
        textScale: scale,
        savedPlan: designSavedPlan(),
        accountRepository: account(outdated: {ConsentKind.healthData, ConsentKind.analytics}),
      );
      await tapVisible(t, find.byKey(const Key('today-consent-renewals')));
      expect(find.text(lookupAppLocalizations(locale).consentsChangedGroup.toUpperCase()), findsOneWidget);
    },
    'Ghidat, încălzirea': (t, size, locale, scale) => pumpForma(
      t,
      route: '/workout?day=friday',
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
    ),
    'Ghidat, altă variantă de încălzire': (t, size, locale, scale) async {
      await pumpForma(
        t,
        route: '/workout?day=friday',
        size: size,
        locale: locale,
        textScale: scale,
        savedPlan: designSavedPlan(),
      );
      await tapVisible(t, find.text(lookupAppLocalizations(locale).extraOtherVariant));
    },
    'Ghidat, seria': (t, size, locale, scale) async {
      await pumpForma(
        t,
        route: '/workout?day=friday',
        size: size,
        locale: locale,
        textScale: scale,
        savedPlan: designSavedPlan(),
      );
      await tap(t, locale == AppLocales.ro ? 'Sari peste' : 'Skip');
    },
    'Ghidat, pauza': (t, size, locale, scale) async {
      await pumpForma(
        t,
        route: '/workout?day=friday',
        size: size,
        locale: locale,
        textScale: scale,
        savedPlan: designSavedPlan(),
      );
      await tap(t, locale == AppLocales.ro ? 'Sari peste' : 'Skip');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -3000), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 400));
      await tap(t, locale == AppLocales.ro ? 'Am terminat seria' : 'Set done');
    },
    'Sumarul antrenamentului': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.workoutSummaryOf('w1'),
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
      history: WorkoutHistory([done]),
    ),
    'Progres': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.progress,
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
      history: WorkoutHistory([done]),
    ),
    'Comunitate': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.community,
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
      community: inChat,
    ),
    'Profil': (t, size, locale, scale) => pumpForma(
      t,
      route: AppRoutes.profile,
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
      accountRepository: account(outdated: {ConsentKind.healthData}),
    ),
    'Nutriție, datele': (t, size, locale, scale) =>
        nutrition(t, AppRoutes.nutritionData, size, locale, scale),
    'Nutriție, datele fără sex în profil și cu erori': (t, size, locale, scale) async {
      await nutrition(
        t,
        AppRoutes.nutritionData,
        size,
        locale,
        scale,
        settings: designNutrition(sex: Sex.unspecified),
      );
      await enterVisible(t, find.byType(EditableText).first, '20');
      await tapVisible(t, find.text(lookupAppLocalizations(locale).actionContinue));
      await t.scrollUntilVisible(
        find.text(lookupAppLocalizations(locale).nutritionWeightError),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
    },
    'Nutriție, scopul': (t, size, locale, scale) => nutrition(
      t,
      AppRoutes.nutritionGoal,
      size,
      locale,
      scale,
      settings: designNutrition(goal: NutritionGoal.lose),
      draft: designNutrition(),
    ),
    'Nutriție, scopul sub 18 ani': (t, size, locale, scale) => nutrition(
      t,
      AppRoutes.nutritionGoal,
      size,
      locale,
      scale,
      settings: designNutrition(goal: NutritionGoal.lose),
      draft: designNutrition(age: 17),
    ),
    'Azi, cu nutriția': (t, size, locale, scale) => nutrition(t, AppRoutes.today, size, locale, scale),
    'Jurnalul zilei': (t, size, locale, scale) =>
        nutrition(t, AppRoutes.nutritionJournal, size, locale, scale),
    'Adaugă aliment': (t, size, locale, scale) => nutrition(t, AppRoutes.nutritionAdd, size, locale, scale),
  };

  /// Foile deschise de pe ecranele principale.
  final sheets = <String, Future<void> Function(WidgetTester, Size, Locale)>{
    'Chestionar, Accidentări': (t, size, locale) async {
      await screens['Chestionar']!(t, size, locale, 1);
      final text = find.text(lookupAppLocalizations(locale).injuriesAdd);
      await t.scrollUntilVisible(text, 200, scrollable: find.byType(Scrollable).first);
      await tap(t, lookupAppLocalizations(locale).injuriesAdd);
    },
    'Azi, Mută sau sari peste': (t, size, locale) async {
      await screens['Azi']!(t, size, locale, 1);
      final text = find.text(lookupAppLocalizations(locale).todayOptionsLink);
      await t.scrollUntilVisible(text, 200, scrollable: find.byType(Scrollable).first);
      await tap(t, lookupAppLocalizations(locale).todayOptionsLink);
    },
    'Ghidat, Aparat ocupat?': (t, size, locale) async {
      await screens['Ghidat, seria']!(t, size, locale, 1);
      final text = find.text(lookupAppLocalizations(locale).workoutMachineBusy);
      await t.scrollUntilVisible(text, 200, scrollable: find.byType(Scrollable).first);
      await tap(t, lookupAppLocalizations(locale).workoutMachineBusy);
    },
    'Acordurile tale, textul nou': (t, size, locale) async {
      await screens['Acordurile tale, cu text nou']!(t, size, locale, 1);
      await t.tap(find.text(lookupAppLocalizations(locale).consentsRenewalRead).first);
      await t.pump(const Duration(milliseconds: 400));
    },
    'Nutriție, Cum am calculat': (t, size, locale) async {
      await screens['Nutriție, scopul']!(t, size, locale, 1);
      await tapVisible(t, find.text(lookupAppLocalizations(locale).nutritionHow));
    },
    'Aliment nou': (t, size, locale) async {
      await screens['Adaugă aliment']!(t, size, locale, 1);
      await tapVisible(t, find.byKey(const ValueKey('food-egg-boiled')));
    },
    'Aliment nou, gramele cu eroare': (t, size, locale) async {
      await screens['Adaugă aliment']!(t, size, locale, 1);
      await tapVisible(t, find.byKey(const ValueKey('food-egg-boiled')));
      await tapVisible(t, find.text(lookupAppLocalizations(locale).nutritionUnitGram));
      await t.enterText(find.byType(EditableText).last, '0');
      await t.pumpAndSettle();
      expect(find.text(lookupAppLocalizations(locale).nutritionGramsError), findsOneWidget);
    },
    'Aliment din jurnal': (t, size, locale) async {
      await screens['Jurnalul zilei']!(t, size, locale, 1);
      await tapVisible(t, find.byKey(const ValueKey('journal-egg-boiled-breakfast')));
    },
    'Profil, Nutriție': (t, size, locale) async {
      await nutrition(t, AppRoutes.profile, size, locale, 1);
      await tapVisible(t, find.byKey(const Key('profile-nutrition')));
    },
    'Profil, Șterge datele de nutriție': (t, size, locale) async {
      await nutrition(t, AppRoutes.profile, size, locale, 1);
      await tapVisible(t, find.byKey(const Key('profile-nutrition')));
      await tapVisible(t, find.text(lookupAppLocalizations(locale).nutritionDelete));
    },
    'Comunitate, Detalii grup': (t, size, locale) async {
      await pumpForma(
        t,
        route: AppRoutes.community,
        size: size,
        locale: locale,
        savedPlan: designSavedPlan(),
        community: inChat,
      );
      await t.tap(find.bySemanticsLabel(lookupAppLocalizations(locale).communityInfo));
      await t.pump(const Duration(milliseconds: 400));
    },
  };

  group('zone de atingere de 48', () {
    for (final locale in AppLocales.supported) {
      for (final (sizeName, size) in [('390×844', designScreen), ('320×568', smallScreen)]) {
        testWidgets('ecranele și foile · ${locale.languageCode} · $sizeName', (tester) async {
          final semantics = tester.ensureSemantics();
          final narrow = <String>{};
          final states = <String, Future<void> Function()>{
            for (final MapEntry(key: name, value: open) in screens.entries) name: () => open(tester, size, locale, 1),
            for (final MapEntry(key: name, value: open) in sheets.entries) name: () => open(tester, size, locale),
          };
          // Pe 320, zilele din „Zile” sunt pe 4 coloane (Zile320.dc.html), deci au 48 × 48 ca restul.
          const belowMinimum = <String>{};
          for (final MapEntry(key: name, value: open) in states.entries) {
            try {
              await open();
            } catch (e) {
              fail('$name: nu s-a deschis: $e');
            }
            final sheet = find.byType(AppBottomSheet);
            // Cea de deasupra, când o foaie deschide altă foaie.
            final within = sheet.evaluate().isEmpty ? null : sheet.last;
            final scrollables = within == null
                ? find.byType(Scrollable)
                : find.descendant(of: within, matching: find.byType(Scrollable));
            // Lista verticală cea mai mare (Comunitatea are și rândul orizontal al grupurilor); o foaie
            // fără listă se verifică întreagă.
            final vertical =
                scrollables.evaluate().where((e) => (e.widget as Scrollable).axisDirection.index.isEven).toList()
                  ..sort((a, b) => (b.size!.width * b.size!.height).compareTo(a.size!.width * a.size!.height));
            final list = vertical.isEmpty ? sheet : find.byElementPredicate((e) => e == vertical.first);
            Future<void> check() async {
              try {
                checkTouchTargets(tester, list, {}, within: within, belowMinimum: belowMinimum);
              } on TestFailure catch (e) {
                fail('$name: $e');
              }
              narrow.addAll(_expectSemanticZones(tester, name, within: within, belowMinimum: belowMinimum));
            }

            await check();
            final state = vertical.isEmpty ? null : tester.state<ScrollableState>(list);
            while (state != null &&
                state.position.axis == Axis.vertical &&
                state.position.pixels < state.position.maxScrollExtent) {
              state.position.jumpTo((state.position.pixels + 300).clamp(0, state.position.maxScrollExtent));
              await tester.pump(const Duration(milliseconds: 400));
              await check();
            }
            await tester.pumpWidget(const SizedBox.shrink());
          }
          // Doar excepțiile știute rămân sub 48 pe o latură (vezi [_narrowTargets]).
          expect(narrow.difference(_narrowTargets), isEmpty);
          semantics.dispose();
        });
      }
    }
  });

  group('verificarea contrastului', () {
    Widget onVolt(Color text) => Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.volt,
        child: Center(
          child: Text('Azi', style: TextStyle(fontSize: 14, color: text)),
        ),
      ),
    );

    testWidgets('textul închis pe lime trece', (tester) async {
      await tester.pumpWidget(onVolt(AppColors.ink3));
      expect(_expectReadableText(tester, 'lime'), 1);
    });

    testWidgets('textul deschis pe lime e prins', (tester) async {
      await tester.pumpWidget(onVolt(AppColors.onDark));
      expect(() => _expectReadableText(tester, 'lime'), throwsA(isA<TestFailure>()));
    });
  });

  group('etichete și contrast', () {
    for (final MapEntry(key: name, value: open) in screens.entries) {
      testWidgets(name, (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, designScreen, AppLocales.ro, 1);
        await _forEachScrollPosition(tester, () async {
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          expect(_expectReadableText(tester, name), greaterThan(0), reason: name);
        });
        semantics.dispose();
      });
    }
  });

  group('text mărit 1,3×', () {
    for (final locale in AppLocales.supported) {
      for (final (sizeName, size) in [('390×844', designScreen), ('320×568', smallScreen)]) {
        testWidgets('toate ecranele · ${locale.languageCode} · $sizeName', (tester) async {
          for (final MapEntry(key: name, value: open) in screens.entries) {
            await open(tester, size, locale, 1.3);
            expect(tester.takeException(), isNull, reason: '$name (la deschidere)');
            await _forEachScrollPosition(tester, () async {
              expect(tester.takeException(), isNull, reason: name);
            });
            await tester.pumpWidget(const SizedBox.shrink());
          }
        });
      }
    }
  });
}

/// Rulează [check] pe ecranul de acum și după ce fiecare listă vizibilă e derulată până jos.
Future<void> _forEachScrollPosition(WidgetTester tester, Future<void> Function() check) async {
  await check();
  var scrolled = false;
  for (final scroll in find.byType(Scrollable).evaluate().toList()) {
    final finder = find.byElementPredicate((e) => e == scroll);
    if (finder.hitTestable().evaluate().isEmpty) continue;
    final state = tester.state<ScrollableState>(finder);
    if (state.position.maxScrollExtent <= 0 || state.position.axis != Axis.vertical) continue;
    await tester.drag(finder, const Offset(0, -3000), warnIfMissed: false);
    scrolled = true;
  }
  if (!scrolled) return;
  await tester.pump(const Duration(milliseconds: 400));
  await check();
}

/// Fiecare text vizibil are contrast WCAG AA față de fundalul de sub el. Textele estompate ale
/// elementelor dezactivate (opacitate sub 0,5) sunt scutite, ca în WCAG. Întoarce câte texte a verificat.
int _expectReadableText(WidgetTester tester, String screen) {
  var checked = 0;
  final view = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
  final problems = <String>[];
  for (final element in find.byType(RichText).evaluate()) {
    final box = element.renderObject;
    if (box is! RenderParagraph || !box.attached || !box.hasSize || box.size.isEmpty) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (!view.overlaps(rect)) continue;
    final (background, opacity) = _backgroundOf(element);
    if (background == null || opacity < 0.5) continue;
    final widget = element.widget as RichText;
    _visitSpans(widget.text, null, (text, style) {
      final color = style?.color;
      if (color == null || color.a == 0) return;
      final fg = Color.alphaBlend(color.withValues(alpha: color.a * opacity), background);
      final ratio = _contrast(fg, background);
      checked++;
      final size = style?.fontSize ?? 14;
      final bold = (style?.fontWeight?.value ?? 400) >= 700;
      final large = size >= 24 || (bold && size >= 18.66);
      final minimum = large ? 3.0 : 4.5;
      if (ratio < minimum) {
        problems.add('„$text” ${ratio.toStringAsFixed(2)}:1 (minim $minimum) · text $fg pe $background');
      }
    });
  }
  expect(problems, isEmpty, reason: '$screen:\n${problems.join('\n')}');
  return checked;
}

void _visitSpans(InlineSpan span, TextStyle? inherited, void Function(String text, TextStyle? style) visit) {
  final style = inherited == null ? span.style : inherited.merge(span.style);
  if (span is TextSpan) {
    final text = span.text?.trim() ?? '';
    if (text.isNotEmpty) visit(text, style);
    for (final child in span.children ?? const <InlineSpan>[]) {
      _visitSpans(child, style, visit);
    }
  }
}

/// Fundalul opac de sub [element] (cu straturile semitransparente de deasupra lui amestecate) și
/// opacitatea cu care e desenat textul. `null` peste o imagine sau un gradient (nu se poate ști).
(Color?, double) _backgroundOf(Element element) {
  final layers = <Color>[];
  Color? base;
  var opacity = 1.0;
  var unknown = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    Color? color;
    switch (widget) {
      case Opacity(opacity: final value):
        opacity *= value;
      case AnimatedOpacity(opacity: final value):
        opacity *= value;
      case FadeTransition(opacity: final animation):
        opacity *= animation.value;
      case ColoredBox():
        color = widget.color;
      case DecoratedBox(:final BoxDecoration decoration):
        if (decoration.gradient != null || decoration.image != null) {
          unknown = true;
          return false;
        }
        color = decoration.color;
      case Image() || RawImage():
        unknown = true;
        return false;
    }
    if (color == null || color.a == 0) return true;
    if (color.a >= 1) {
      base = color;
      return false;
    }
    layers.add(color);
    return true;
  });
  if (unknown) return (null, opacity);
  var background = base ?? AppColors.bg;
  for (final layer in layers.reversed) {
    background = Color.alphaBlend(layer, background);
  }
  return (background, opacity);
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

/// Elementele cu zona cerută explicit „cât locul din layout” pe o latură (44 în loc de 48), din
/// lipsă de loc fără o schimbare de design:
/// - zilele din calendar, în lățime, pe ecranele sub ~350 px (hotărârea din 24.12.2026);
/// - zilele din „Zile”, în lățime, pe ecranele între 360 și ~380 px (sub 360 trec pe 4 coloane, cu 48 × 48).
const _narrowTargets = {'Pressable ← _DayCell ← Expanded', 'Pressable ← DayToggle ← Expanded'};

/// Fiecare nod apăsabil vizibil are cel puțin 48×48 (44 pe latura pe care zona lui e cerută
/// „cât locul din layout”). Întoarce creatorii zonelor mai înguste de 48.
Set<String> _expectSemanticZones(
  WidgetTester tester,
  String screen, {
  Finder? within,
  Set<String> belowMinimum = const {},
}) {
  final dpr = tester.view.devicePixelRatio;
  final view = Offset.zero & tester.view.physicalSize / dpr;
  final layer = within == null ? null : tester.renderObject(within);
  final zones = <(RenderMinTouchTarget, Rect)>[
    for (final box in tester.allRenderObjects.whereType<RenderMinTouchTarget>().toSet())
      if (box.attached && box.hasSize) (box, box.localToGlobal(box.touchRect.topLeft) & box.touchRect.size),
  ];
  final narrow = <String>{};
  final problems = <String>[];
  final root = tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
  void visit(SemanticsNode node, Matrix4 parent) {
    final transform = parent.clone();
    if (node.transform != null) transform.multiply(node.transform!);
    final data = node.getSemanticsData();
    if (!node.isInvisible &&
        !node.isMergedIntoParent &&
        (data.hasAction(SemanticsAction.tap) || data.hasAction(SemanticsAction.longPress))) {
      final r = MatrixUtils.transformRect(transform, node.rect);
      final rect = Rect.fromLTRB(r.left / dpr, r.top / dpr, r.right / dpr, r.bottom / dpr);
      // Doar nodurile întregi pe ecran (cele tăiate de marginea listei se verifică după derulare).
      if (view.intersect(rect) == rect && rect.top > 0.5) {
        RenderMinTouchTarget? owner;
        for (final (box, zone) in zones) {
          if (zone.contains(rect.center) && (owner == null || zone.width * zone.height < _area(owner))) owner = box;
        }
        final inLayer = layer == null || owner == null || _isUnder(layer, owner);
        if (inLayer && (owner == null || _wholeInViewport(owner))) {
          final name = owner?.debugCreator.toString().split(' ← ').skip(1).take(3).join(' ← ') ?? 'fără MinTouchTarget';
          final exempt = belowMinimum.any(name.contains);
          final layoutOnly = exempt ? 0.0 : AppSizes.minTouchTarget;
          final minWidth = owner?.zone.width == 0 ? layoutOnly : AppSizes.touchZone;
          final minHeight = owner?.zone.height == 0 ? layoutOnly : AppSizes.touchZone;
          if (rect.width < minWidth - 0.01 || rect.height < minHeight - 0.01) {
            problems.add('„${data.label}” ($name): ${rect.size}');
          } else if (rect.width < AppSizes.touchZone - 0.01 || rect.height < AppSizes.touchZone - 0.01) {
            narrow.add(name);
          }
        }
      }
    }
    node.visitChildren((child) {
      visit(child, transform);
      return true;
    });
  }

  visit(root, Matrix4.identity());
  expect(problems, isEmpty, reason: '$screen:\n${problems.join('\n')}');
  return narrow;
}

double _area(RenderMinTouchTarget box) => box.touchRect.width * box.touchRect.height;

bool _isUnder(RenderObject ancestor, RenderObject node) {
  for (RenderObject? r = node.parent; r != null; r = r.parent) {
    if (identical(r, ancestor)) return true;
  }
  return false;
}

/// Zona lui [box] e întreagă în lista (sau foaia derulabilă) care îl conține.
bool _wholeInViewport(RenderMinTouchTarget box) {
  final zone = box.localToGlobal(box.touchRect.topLeft) & box.touchRect.size;
  for (RenderObject? r = box.parent; r != null; r = r.parent) {
    if (r is RenderAbstractViewport) {
      final viewport = r as RenderBox;
      final bounds = viewport.localToGlobal(Offset.zero) & viewport.size;
      return bounds.intersect(zone) == zone;
    }
  }
  return true;
}
