import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/zone_code.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';
import '../support/touch_targets.dart';
import 'today/today_summary_test.dart' show designHistory;

/// Derulează fiecare listă vizibilă până jos și verifică că nimic nu depășește ecranul.
Future<void> _scrollAndCheck(WidgetTester tester, String reason) async {
  expect(tester.takeException(), isNull, reason: '$reason (la deschidere)');
  for (final scroll in find.byType(Scrollable).evaluate().toList()) {
    final finder = find.byElementPredicate((e) => e == scroll);
    if (finder.hitTestable().evaluate().isEmpty) continue;
    await tester.drag(finder, const Offset(0, -3000), warnIfMissed: false);
  }
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: reason);
}

Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(10, 10));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  final inChat = CommunitySettings(
    age: AgeAnswer.atLeast18,
    zone: ZoneCode.parse('u82f1'),
    zoneSource: ZoneSource.location,
    rulesAccepted: CommunityRules.version,
  );

  group('Comunitatea încape', () {
    for (final locale in AppLocales.supported) {
      final ro = locale == AppLocales.ro;
      for (final (sizeName, size) in [
        ('390×844', designScreen),
        ('360×640', const Size(360, 640)),
        ('320×568', smallScreen),
      ]) {
        final tag = '${locale.languageCode} · $sizeName';

        testWidgets('vârsta, tabul închis, zona și foile lor · $tag', (tester) async {
          Future<void> open(CommunitySettings community) => pumpForma(
            tester,
            route: AppRoutes.community,
            size: size,
            locale: locale,
            savedPlan: designSavedPlan(),
            community: community,
          );

          await open(CommunitySettings.initial);
          await _scrollAndCheck(tester, 'vârsta');
          await tapVisible(tester, find.text(ro ? 'Alege anul' : 'Choose the year'));
          await _scrollAndCheck(tester, 'anul nașterii');

          await open(const CommunitySettings(age: AgeAnswer.under16));
          await _scrollAndCheck(tester, 'tabul închis');

          await open(const CommunitySettings(age: AgeAnswer.atLeast18));
          await _scrollAndCheck(tester, 'zona');
          await tapVisible(tester, find.text(ro ? 'Aleg orașul' : "I'll choose the city"));
          await _scrollAndCheck(tester, 'lista orașelor');
        });

        testWidgets('chatul, ⓘ, raportarea, partajarea, tastatura · $tag', (tester) async {
          await pumpForma(
            tester,
            route: AppRoutes.community,
            size: size,
            locale: locale,
            savedPlan: designSavedPlan(),
            history: designHistory(),
            community: inChat,
          );
          expect(tester.takeException(), isNull);
          // Lista conversației (verticală); pastilele grupurilor sunt o listă orizontală.
          final list = find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.vertical);
          checkTouchTargets(tester, list, {});
          await _scrollAndCheck(tester, 'chatul');

          await tester.tap(
            find.bySemanticsLabel(ro ? 'Detalii grup și setări locație' : 'Group details and location settings'),
          );
          await tester.pumpAndSettle();
          await _scrollAndCheck(tester, 'ⓘ');
          await _closeSheet(tester);

          await tester.tap(find.bySemanticsLabel(ro ? 'Atașează' : 'Attach'));
          await tester.pumpAndSettle();
          await _scrollAndCheck(tester, 'partajarea');
          await _closeSheet(tester);

          // Mesajele de test sunt în română în ambele limbi; cel mai vechi e sus.
          await tester.drag(list, const Offset(0, 3000));
          await tester.pumpAndSettle();
          await tester.longPress(find.textContaining('presa de picioare'));
          await tester.pumpAndSettle();
          await _scrollAndCheck(tester, 'raportarea');
          await _closeSheet(tester);

          tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'cu tastatura deschisă');
          final send = tester.getRect(find.bySemanticsLabel(ro ? 'Trimite' : 'Send'));
          expect(send.bottom, lessThanOrEqualTo(size.height - 300 + 0.01));
          // Conversația rămâne vizibilă cât scrii (pe ecranele mici, fără titlu și notă).
          expect(tester.getRect(list).height, greaterThanOrEqualTo(120));
          final title = find.text(ro ? 'COMUNITATE' : 'COMMUNITY');
          expect(title, size.height - 300 < 480 ? findsNothing : findsOneWidget);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(title, findsOneWidget, reason: 'titlul revine când se închide tastatura');
        });
      }
    }
  });

  group('text mare (1,3×) · 390×844', () {
    for (final locale in AppLocales.supported) {
      final tag = locale.languageCode;

      testWidgets('tabul fiecărui ecran principal · $tag', (tester) async {
        for (final route in [AppRoutes.today, AppRoutes.plan, AppRoutes.progress, AppRoutes.profile]) {
          await pumpForma(
            tester,
            route: route,
            locale: locale,
            textScale: 1.3,
            savedPlan: designSavedPlan(),
            history: designHistory(),
          );
          await _scrollAndCheck(tester, route);
          expect(find.byType(AppTabBar), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });

      testWidgets('Comunitatea și Comparatorul · $tag', (tester) async {
        await pumpForma(
          tester,
          route: AppRoutes.community,
          locale: locale,
          textScale: 1.3,
          savedPlan: designSavedPlan(),
          history: designHistory(),
          community: inChat,
        );
        await _scrollAndCheck(tester, 'chatul');
        await pumpForma(
          tester,
          route: AppRoutes.comparator,
          locale: locale,
          textScale: 1.3,
          savedPlan: designSavedPlan(),
        );
        await _scrollAndCheck(tester, 'Comparatorul');
      });

      testWidgets('Chestionarul și Ghidat · $tag', (tester) async {
        await pumpForma(tester, route: AppRoutes.goal, locale: locale, textScale: 1.3);
        await _scrollAndCheck(tester, 'Chestionar');
        await pumpForma(
          tester,
          route: '/workout?day=friday',
          locale: locale,
          textScale: 1.3,
          savedPlan: designSavedPlan(),
          history: designHistory(),
        );
        await _scrollAndCheck(tester, 'Ghidat, încălzirea');
      });
    }
  });
}
