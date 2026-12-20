import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../support/app_harness.dart';
import '../support/plan_fixtures.dart';
import 'today/today_summary_test.dart' show designHistory;

String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String label) =>
    _tap(tester, find.descendant(of: find.byType(AppTabBar), matching: find.text(label)));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Azi → antrenamentul de vineri până la capăt → Progres → Comunitate: îl partajezi în grupul zonei', (
    tester,
  ) async {
    final services = TestServices();
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), history: designHistory(), services: services);

    // Ghidat: toate seriile, cu pauzele dintre ele.
    await tapVisible(tester, find.text('Începe antrenamentul'));
    await _tap(tester, find.text('Sari peste'));
    for (var guard = 0; guard < 40; guard++) {
      final set = find.text('Am terminat seria');
      final next = find.text('Următorul exercițiu');
      if (set.evaluate().isNotEmpty) {
        await _tap(tester, set);
      } else if (next.evaluate().isNotEmpty) {
        await _tap(tester, next);
      } else {
        break;
      }
    }
    expect(services.rest.schedules, 0, reason: 'aplicația a stat deschisă: doar vibrația');
    await tapVisible(tester, find.text('Încheie antrenamentul'));
    expect(_path(c), startsWith('/workout-summary/'));
    expect(find.text('ANTRENAMENT TERMINAT'), findsOneWidget);
    final friday = c.read(workoutHistoryProvider).workouts.last;
    expect((friday.isOpen, friday.exercises.every((e) => e.isDone)), (false, true));

    // Azi: vinerea e bifată. Progres: ziua deschide rezumatul ei.
    await tapVisible(tester, find.text('Gata'));
    expect(_path(c), AppRoutes.today);
    expect(find.bySemanticsLabel('Vineri, azi, făcut'), findsOneWidget);
    await _tab(tester, 'Progres');
    await tapVisible(tester, find.bySemanticsLabel('Vineri, 18 decembrie, azi, antrenament făcut'));
    expect(_path(c), '${AppRoutes.workoutSummaryOf(friday.id)}?from=progress');
    await tapVisible(tester, find.text('Gata'));
    expect(_path(c), AppRoutes.progress);

    // Comunitate: anul nașterii, locația aproximativă, apoi partajarea cere regulile.
    await _tab(tester, 'Comunitate');
    await _tap(tester, find.text('Alege anul'));
    await tester.scrollUntilVisible(find.text('1995'), 200, scrollable: find.byType(Scrollable).last);
    await _tap(tester, find.text('1995'));
    await _tap(tester, find.text('Continuă'));
    await tapVisible(tester, find.text('Folosește locația aproximativă'));
    expect(find.textContaining('Cluj-Napoca · Mărăști', findRichText: true), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('Atașează'));
    expect(find.text('Ai terminat Corp întreg A'), findsOneWidget);
    await _tap(tester, find.text('Partajează în Mărăști'));
    expect(find.text('Înainte de primul mesaj, citește regulile și acceptă-le.'), findsOneWidget);
    await _tap(tester, find.text('Accept regulile'));
    expect(c.read(communitySettingsProvider).rulesAccepted, CommunityRules.version);
    expect(find.text('Ai terminat Corp întreg A'), findsOneWidget);
    expect(find.text('Bravo · 0'), findsOneWidget);
    expect(c.read(communitySettingsProvider).age, AgeAnswer.atLeast16);
  });
}
