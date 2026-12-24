import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/plan_fixtures.dart';
import '../support/workout_fixtures.dart';

/// Auditul de accesibilitate al ecranelor principale (Etapa 8, pasul 8C):
/// - fiecare element apăsabil are o etichetă pentru TalkBack / VoiceOver;
/// - contrastul textului față de fundalul de sub el (WCAG AA: 4,5:1, 3:1 la textul mare), din
///   culorile din cod, nu din pixeli (marginile netezite ale literelor dau valori false);
/// - textul mărit la 1,3× încape pe ecranul din design și pe cel mic, în ambele limbi.
///
/// Zonele de atingere (cel puțin 44×44, fără suprapuneri) le verifică `checkTouchTargets` în
/// testele fiecărui ecran.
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

  /// Ecranele și stările auditate; fiecare pornește aplicația cu [size], [locale] și [textScale].
  final screens = <String, Future<void> Function(WidgetTester, Size, Locale, double)>{
    'Bun venit': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.welcome, size: size, locale: locale, textScale: scale),
    'Chestionar': (t, size, locale, scale) =>
        pumpForma(t, route: AppRoutes.goal, size: size, locale: locale, textScale: scale),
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
        ).then(
          (_) => expect(
            find.text(
              locale == AppLocales.ro ? 'Sincronizarea datelor de sănătate e oprită' : 'Health data sync is off',
            ),
            findsOneWidget,
          ),
        ),
    'Ghidat, încălzirea': (t, size, locale, scale) => pumpForma(
      t,
      route: '/workout?day=friday',
      size: size,
      locale: locale,
      textScale: scale,
      savedPlan: designSavedPlan(),
    ),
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
  };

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
