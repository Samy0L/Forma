import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/community/data/moderation_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/moderation.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

/// Punctul pentru moderatori pe tabul Comunitate (Etapa 12C, TabBar.dc.html, TabBarModerator.dc.html,
/// DESIGN-ajustari.md §4).
void main() {
  setUpAll(loadAppFonts);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);
  const cluj = ModerationSummary(areas: [ModerationArea(id: '1', name: 'Cluj-Napoca', county: 'Cluj')], open: 0);

  ModerationCase report(String id) => ModerationCase(
    messageId: id,
    groupKind: GroupKind.beginners,
    areaName: 'Cluj-Napoca',
    createdAt: designNow,
    status: ModerationStatus.inReview,
    text: 'Cumpărați suplimente aici',
    authorName: 'Ana P.',
    openReports: 2,
    reasons: const [ReportReason.spam],
  );

  final dot = find.byKey(const ValueKey('tab-moderation-dot'));
  Finder tab(String label) => find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

  Future<void> pump(WidgetTester tester, InMemoryModerationRepository moderation, {String? route, double textScale = 1}) =>
      pumpForma(
        tester,
        route: route,
        savedPlan: designSavedPlan(),
        community: inChat,
        moderationRepository: moderation,
        textScale: textScale,
      );

  BoxDecoration decoration(WidgetTester tester) =>
      tester.widget<Container>(dot).decoration! as BoxDecoration;

  testWidgets('fără rol de moderator: fără punct, numele tabului e „Comunitate”', (tester) async {
    await pump(tester, InMemoryModerationRepository());
    expect(dot, findsNothing);
    expect(find.bySemanticsLabel('Comunitate'), findsOneWidget);
  });

  testWidgets('moderator fără raportări deschise: fără punct', (tester) async {
    await pump(tester, InMemoryModerationRepository(summary: cluj));
    expect(dot, findsNothing);
  });

  testWidgets('moderator cu raportări deschise: punctul portocaliu de 10 px, cu inel de 2 px în culoarea fundalului', (
    tester,
  ) async {
    await pump(tester, InMemoryModerationRepository(summary: cluj, open: [report('m1')]));
    expect(dot, findsOneWidget);
    expect(tester.getSize(dot), const Size(14, 14));
    final box = decoration(tester);
    expect(box.color, AppColors.muscle);
    expect(box.shape, BoxShape.circle);
    expect((box.border! as Border).top.width, 2);
    expect((box.border! as Border).top.color, AppColors.bg, reason: 'pe un tab inactiv, inelul e fundalul barei');
    // Sus-dreapta în pastila de 52 × 30: la 1 de sus și 9 de dreapta.
    final pill = tester.getRect(
      find.ancestor(of: dot, matching: find.byType(Stack)).first,
    );
    final rect = tester.getRect(dot);
    expect(rect.top - pill.top, 1);
    expect(pill.right - rect.right, 9);
    expect(find.bySemanticsLabel('Comunitate, raportări noi de verificat'), findsOneWidget);
  });

  testWidgets('deschiderea tabului nu șterge punctul; pe tabul activ inelul e lime', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [report('m1')]);
    await pump(tester, moderation);
    await tester.tap(tab('Comunitate'));
    await tester.pumpAndSettle();
    expect(dot, findsOneWidget);
    expect((decoration(tester).border! as Border).top.color, AppColors.volt);
    await tester.tap(tab('Azi'));
    await tester.pumpAndSettle();
    expect(dot, findsOneWidget);
  });

  testWidgets('dispare după ultima decizie din „Moderare”', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [report('m1')]);
    await pump(tester, moderation, route: AppRoutes.community);
    expect(dot, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Detalii grup'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Moderare'));
    await tester.tap(find.text('Moderare'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cumpărați suplimente aici'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ascunde mesajul'));
    await tester.pumpAndSettle();
    expect(moderation.calls, ['hide:m1']);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(dot, findsNothing);
  });

  testWidgets('se reîmprospătează la revenirea în aplicație și la atingerea tabului', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [report('m1')]);
    await pump(tester, moderation);
    expect(dot, findsOneWidget);

    // Alt moderator a închis raportarea între timp.
    moderation.open.clear();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(dot, findsNothing);

    moderation.open.add(report('m2'));
    await tester.tap(tab('Comunitate'));
    await tester.pumpAndSettle();
    expect(dot, findsOneWidget);
  });

  testWidgets('are întâietate față de punctul pentru mesaje noi', (tester) async {
    await pump(tester, InMemoryModerationRepository(summary: cluj, open: [report('m1')]));
    expect(find.byKey(const ValueKey('tab-unread-dot')), findsNothing);
    expect(dot, findsOneWidget);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('zonele de 48 în bara cu punct, text $scale×', (tester) async {
      await pump(tester, InMemoryModerationRepository(summary: cluj, open: [report('m1')]), textScale: scale);
      expect(tester.takeException(), isNull);
      expect(dot, findsOneWidget);
      checkTouchTargets(tester, find.byType(AppTabBar), {}, within: find.byType(AppTabBar));
    });
  }
}
