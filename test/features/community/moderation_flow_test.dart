import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/presentation/account_widgets.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/data/moderation_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/group_request.dart';
import 'package:forma/features/community/domain/moderation.dart';
import 'package:forma/features/community/presentation/moderation_screen.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Moderatorii locali (Etapa 5, pasul 12): rândul din ⓘ, ecranul „Moderare” și deciziile.
void main() {
  setUpAll(loadAppFonts);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);
  const cluj = ModerationSummary(
    areas: [ModerationArea(id: '1', name: 'Cluj-Napoca', county: 'Cluj')],
    open: 0,
  );

  ModerationCase item(
    String id,
    ModerationStatus status, {
    String text = 'Cumpărați suplimente aici',
    String? author = 'Ana P.',
    bool blocked = false,
  }) => ModerationCase(
    messageId: id,
    groupKind: GroupKind.beginners,
    areaName: 'Cluj-Napoca',
    createdAt: designNow,
    status: status,
    text: text,
    authorName: author,
    openReports: status == ModerationStatus.hiddenByModerator ? 0 : 2,
    reasons: const [ReportReason.spam],
    blocked: blocked,
  );

  Future<void> openModeration(WidgetTester tester, InMemoryModerationRepository moderation) => pumpForma(
    tester,
    route: AppRoutes.communityModeration,
    savedPlan: designSavedPlan(),
    community: inChat,
    moderationRepository: moderation,
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('ⓘ: „Moderare” doar pentru moderatorii locali', (tester) async {
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      moderationRepository: InMemoryModerationRepository(),
    );
    await tester.tap(find.bySemanticsLabel('Detalii grup'));
    await tester.pumpAndSettle();
    expect(find.text('Moderare'), findsNothing);

    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      moderationRepository: InMemoryModerationRepository(
        summary: cluj,
        open: [item('m1', ModerationStatus.inReview), item('m2', ModerationStatus.autoHidden)],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Detalii grup'));
    await tester.pumpAndSettle();
    expect(find.text('Moderare'), findsOneWidget);
    expect(find.text('2 mesaje de verificat'), findsOneWidget);
    await tapVisible(tester, find.text('Moderare'));
    expect(find.byType(ModerationScreen), findsOneWidget);
  });

  testWidgets('lista: starea, autorul, grupul, motivele; fără cine a raportat', (tester) async {
    final moderation = InMemoryModerationRepository(
      summary: cluj,
      open: [
        item('m1', ModerationStatus.inReview),
        item('m2', ModerationStatus.autoHidden, text: 'Alt mesaj', blocked: true),
      ],
    );
    await openModeration(tester, moderation);
    expect(find.text('Moderare'), findsOneWidget);
    expect(find.textContaining('grupurile Cluj-Napoca'), findsOneWidget);
    expect(find.text('ÎN VERIFICARE'), findsOneWidget);
    expect(find.text('ASCUNS AUTOMAT'), findsOneWidget);
    expect(find.text('Ana P. · 09:30 · Începători'), findsNWidgets(2));
    expect(find.text('2 raportări · Spam sau reclamă'), findsOneWidget);
    expect(find.text('2 raportări · Spam sau reclamă, autor blocat'), findsOneWidget, reason: 'și prin „Blochează”');
    expect(find.text('Niciun mesaj ascuns de moderare.'), findsOneWidget);
    expect(find.textContaining('Nu vezi cine a raportat'), findsOneWidget);
  });

  testWidgets('„Ascunde mesajul” mută cazul în „Ascunse de moderare”', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [item('m1', ModerationStatus.inReview)]);
    await openModeration(tester, moderation);
    await tapVisible(tester, find.text('Cumpărați suplimente aici'));
    expect(find.text('MESAJ RAPORTAT'), findsOneWidget);
    expect(find.text('Respinge raportarea'), findsOneWidget);
    await tester.tap(find.text('Ascunde mesajul'));
    await tester.pumpAndSettle();
    expect(moderation.calls, ['hide:m1']);
    expect(find.byType(AppBottomSheet), findsNothing);
    expect(find.text('Nimic de verificat acum.'), findsOneWidget);
    expect(find.text('ASCUNS'), findsOneWidget);

    await tapVisible(tester, find.text('Cumpărați suplimente aici'));
    expect(find.text('MESAJ ASCUNS'), findsOneWidget);
    expect(find.text('Ascunde mesajul'), findsNothing);
    await tester.tap(find.text('Restabilește'));
    await tester.pumpAndSettle();
    expect(moderation.calls, ['hide:m1', 'restore:m1']);
    expect(find.text('Cumpărați suplimente aici'), findsNothing);
  });

  testWidgets('ascuns automat: „Păstrează ascuns” sau „Restabilește”', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [item('m2', ModerationStatus.autoHidden)]);
    await openModeration(tester, moderation);
    await tapVisible(tester, find.text('Cumpărați suplimente aici'));
    expect(find.text('Păstrează ascuns'), findsOneWidget);
    await tester.tap(find.text('Restabilește'));
    await tester.pumpAndSettle();
    expect(moderation.calls, ['restore:m2']);
  });

  testWidgets('contul autorului șters: doar „Ascunde”, cu explicația', (tester) async {
    final moderation = InMemoryModerationRepository(
      summary: cluj,
      open: [item('m3', ModerationStatus.autoHidden, author: null)],
    );
    await openModeration(tester, moderation);
    expect(find.text('Cont șters · 09:30 · Începători'), findsOneWidget);
    await tapVisible(tester, find.text('Cumpărați suplimente aici'));
    expect(find.textContaining('și-a șters contul'), findsOneWidget);
    expect(find.text('Restabilește'), findsNothing);
  });

  testWidgets('refuzul serverului: mesajul în foaie, lista reîncărcată', (tester) async {
    final moderation = InMemoryModerationRepository(summary: cluj, open: [item('m1', ModerationStatus.inReview)])
      ..failNext = const ModerationException(ModerationFailure.stale);
    await openModeration(tester, moderation);
    await tapVisible(tester, find.text('Cumpărați suplimente aici'));
    await tester.tap(find.text('Ascunde mesajul'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cazul s-a schimbat'), findsOneWidget);
    expect(find.byType(AppBottomSheet), findsOneWidget);
  });

  testWidgets('rolul luat între timp: doar explicația', (tester) async {
    await openModeration(tester, InMemoryModerationRepository());
    expect(find.text('Nu mai ești moderator pentru această zonă.'), findsOneWidget);
    expect(find.text('De verificat'), findsNothing);
  });

  testWidgets('CerereGrup: bifa de moderator doar cu 18+', (tester) async {
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: false),
    );
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: const CommunitySettings(age: AgeAnswer.from16to17),
      communityDirectory: TestCommunityDirectory(
        const CommunityZone(id: 'f', city: 'Florești', members: null, groups: []),
      ),
      groupRequestRepository: requests,
    );
    expect(find.byType(AccountCheckbox), findsNothing);
    await tapVisible(tester, find.text('Cere grupul Florești'));
    expect(requests.calls, ['request:false']);
  });
}
