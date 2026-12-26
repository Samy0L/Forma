import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/account/presentation/account_widgets.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/data/moderation_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_notices.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/group_request.dart';
import 'package:forma/features/community/domain/moderation.dart';
import 'package:forma/features/community/presentation/group_request_view.dart';
import 'package:forma/core/widgets/widgets.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/plan_fixtures.dart';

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

/// Stările noi din Comunitatea pe server (Etapa 5, pasul 10), pe ecranul mic și cu text mare.
void main() {
  setUpAll(loadAppFonts);

  const adult = CommunitySettings(age: AgeAnswer.atLeast18);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);

  FakeAccountRepository signedIn({DateTime? localityChangedAt}) {
    final account = FakeAccountRepository()
      ..emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
    final p = account.profile;
    account.profile = AccountProfile(
      firstName: p.firstName,
      lastName: p.lastName,
      phone: p.phone,
      email: p.email,
      locality: p.locality,
      avatar: p.avatar,
      memberSince: DateTime(2026, 10, 1),
      ageGroup: AgeGroup.atLeast18,
      communityStartedAt: DateTime(2026, 10, 1),
      communityChangedAt: localityChangedAt,
    );
    addTearDown(account.dispose);
    return account;
  }

  for (final locale in AppLocales.supported) {
    final ro = locale == AppLocales.ro;
    for (final (name, size, textScale) in [
      ('320×568', smallScreen, 1.0),
      ('390×844 · text 1,3×', designScreen, 1.3),
      ('320×568 · text 1,3×', smallScreen, 1.3),
    ]) {
      final tag = '${locale.languageCode} · $name';

      Future<void> open(
        WidgetTester tester, {
        String route = AppRoutes.community,
        CommunitySettings community = inChat,
        FakeAccountRepository? account,
        ChatRepository? chat,
        CommunityDirectory? directory,
        GroupRequestRepository? requests,
        ModerationRepository? moderation,
      }) => pumpForma(
        tester,
        route: route,
        size: size,
        textScale: textScale,
        locale: locale,
        savedPlan: designSavedPlan(),
        community: community,
        accountRepository: account,
        chatRepository: chat,
        communityDirectory: directory,
        groupRequestRepository: requests,
        moderationRepository: moderation,
      );

      testWidgets('grupul localității și schimbarea localității · $tag', (tester) async {
        await open(tester, community: adult, account: signedIn());
        await _scrollAndCheck(tester, 'grupul localității, cu cont');
        // Regula „Fii respectuos” și „Deschide Termenii” (Etapa 6) lungesc ecranul: butonul poate fi deasupra.
        await tapVisible(tester, find.text(ro ? 'Schimbă localitatea' : 'Change town'));
        expect(find.byType(LocalitySearchSheet), findsOneWidget);
        await _scrollAndCheck(tester, 'căutarea localității');
        await _closeSheet(tester);

        await open(tester, account: signedIn(localityChangedAt: DateTime(2026, 12, 13, 10)));
        await tester.tap(find.bySemanticsLabel(ro ? 'Detalii grup' : 'Group details'));
        await tester.pumpAndSettle();
        await _scrollAndCheck(tester, 'ⓘ cu localitatea');
        await tester.tap(find.text(ro ? 'Schimbă' : 'Change'));
        await tester.pumpAndSettle();
        expect(find.textContaining('2027'), findsOneWidget);
        await _scrollAndCheck(tester, 'localitatea blocată');
      });

      testWidgets('mesajul ascuns, refuzul serverului · $tag', (tester) async {
        final chat = InMemoryChatRepository(
          now: () => designNow,
          hides: (text) => text.contains('cuvânt'),
          rejects: (text) =>
              text == 'multe' ? ChatSendException(ChatSendFailure.rateLimited, DateTime(2026, 12, 18, 10, 12)) : null,
        );
        await open(tester, chat: chat);
        await tester.enterText(find.byType(EditableText), 'Un cuvânt ascuns');
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(ro ? 'Trimite' : 'Send'));
        await tester.pumpAndSettle();
        final what = find.text(ro ? 'Ce înseamnă?' : 'What does this mean?');
        expect(what, findsOneWidget);
        await _scrollAndCheck(tester, 'mesajul ascuns');
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
        await tester.tap(what);
        await tester.pumpAndSettle();
        await _scrollAndCheck(tester, 'foaia „Mesaj ascuns”');
        await _closeSheet(tester);

        await tester.enterText(find.byType(EditableText), 'multe');
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(ro ? 'Trimite' : 'Send'));
        await tester.pumpAndSettle();
        expect(find.textContaining('10:12'), findsOneWidget);
        await _scrollAndCheck(tester, 'refuzul serverului');
      });

      testWidgets('grupul sau mesajele nu se încarcă · $tag', (tester) async {
        await open(tester, community: adult, directory: _FailingDirectory());
        expect(find.text(ro ? 'Încearcă din nou' : 'Try again'), findsOneWidget);
        await _scrollAndCheck(tester, 'grupul nu se încarcă');

        await open(tester, chat: _FailingChat(now: () => designNow));
        expect(find.text(ro ? 'Încearcă din nou' : 'Try again'), findsOneWidget);
        await _scrollAndCheck(tester, 'mesajele nu se încarcă');
      });

      testWidgets('cererea de grup · $tag', (tester) async {
        const empty = CommunityZone(id: 'f', city: 'Florești', members: null, groups: []);
        final requests = InMemoryGroupRequestRepository(
          now: () => designNow,
          state: GroupRequestState(
            hasGroups: false,
            pendingByOther: false,
            mine: GroupRequest(
              id: 'r0',
              status: GroupRequestStatus.rejected,
              wantsModerator: false,
              createdAt: designNow,
              decidedAt: DateTime.now(),
              reason: 'Localitatea are deja un grup apropiat, la mai puțin de 5 km.',
              seen: true,
            ),
          ),
        );
        await open(
          tester,
          community: adult,
          account: signedIn(),
          directory: TestCommunityDirectory(empty),
          requests: requests,
        );
        expect(find.byType(GroupAnswerCard), findsOneWidget);
        await _scrollAndCheck(tester, 'CerereGrup, cu respingerea de dinainte');

        final checkbox = find.byType(AccountCheckbox);
        await tester.ensureVisible(checkbox);
        await tester.pumpAndSettle();
        await tester.tap(checkbox);
        await tester.pumpAndSettle();
        await tester.tap(find.text(ro ? 'Cere grupul Florești' : 'Request the Florești group'));
        await tester.pumpAndSettle();
        expect(requests.calls, ['request:true']);
        await _scrollAndCheck(tester, 'CerereTrimisa');

        final withdraw = find.text(ro ? 'Retrage cererea' : 'Withdraw request');
        await tester.ensureVisible(withdraw);
        await tester.pumpAndSettle();
        await tester.tap(withdraw);
        await tester.pumpAndSettle();
        await _scrollAndCheck(tester, 'confirmarea retragerii');
        await _closeSheet(tester);

        requests.state = const GroupRequestState(hasGroups: false, pendingByOther: true);
        await open(
          tester,
          community: adult,
          account: signedIn(),
          directory: TestCommunityDirectory(empty),
          requests: requests,
        );
        await _scrollAndCheck(tester, 'În curs de aprobare');

        requests.state = GroupRequestState(
          hasGroups: true,
          pendingByOther: false,
          mine: GroupRequest(
            id: 'r1',
            status: GroupRequestStatus.approved,
            wantsModerator: true,
            createdAt: designNow,
            decidedAt: designNow,
          ),
        );
        await open(tester, account: signedIn(), requests: requests);
        expect(find.byType(AppBottomSheet), findsOneWidget);
        await _scrollAndCheck(tester, 'foaia cu aprobarea');
      });

      testWidgets('moderarea · $tag', (tester) async {
        ModerationCase item(String id, ModerationStatus status, {String? author = 'Ana P.'}) => ModerationCase(
          messageId: id,
          groupKind: GroupKind.home,
          areaName: 'Cluj-Napoca',
          createdAt: designNow.subtract(const Duration(days: 2)),
          status: status,
          text: 'Un mesaj destul de lung, raportat de mai mulți membri ai grupului, care trebuie să încapă pe două rânduri.',
          authorName: author,
          openReports: status == ModerationStatus.hiddenByModerator ? 0 : 3,
          reasons: const [ReportReason.harassment, ReportReason.inappropriate, ReportReason.dangerousAdvice],
          filtered: status == ModerationStatus.autoHidden,
        );
        final moderation = InMemoryModerationRepository(
          summary: const ModerationSummary(
            areas: [ModerationArea(id: '1', name: 'Cluj-Napoca', county: 'Cluj')],
            open: 0,
          ),
          open: [item('m1', ModerationStatus.inReview), item('m2', ModerationStatus.autoHidden, author: null)],
          hidden: [item('m3', ModerationStatus.hiddenByModerator)],
        );
        await open(tester, moderation: moderation);
        await tester.tap(find.bySemanticsLabel(ro ? 'Detalii grup' : 'Group details'));
        await tester.pumpAndSettle();
        await _scrollAndCheck(tester, 'ⓘ cu „Moderare”');
        final row = find.text(ro ? 'Moderare' : 'Moderation');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
        await _scrollAndCheck(tester, 'ecranul „Moderare”');

        final first = find.textContaining('Un mesaj destul de lung').first;
        await tester.ensureVisible(first);
        await tester.pumpAndSettle();
        await tester.tap(first);
        await tester.pumpAndSettle();
        expect(find.byType(AppBottomSheet), findsOneWidget);
        await _scrollAndCheck(tester, 'foaia cazului');
      });

      testWidgets('suspendarea și anunțul · $tag', (tester) async {
        final suspended = TestCommunityDirectory()
          ..activeSuspension = CommunitySuspension(
            reason:
                'Mesaje jignitoare repetate în grupul Începători, după mai multe avertismente din partea moderatorului '
                'local.',
            startsAt: DateTime(2026, 12, 17),
            endsAt: DateTime(2026, 12, 25, 14),
          );
        await open(tester, directory: suspended);
        expect(find.byType(DarkInfoCard), findsOneWidget);
        await _scrollAndCheck(tester, 'suspendarea');

        final announced = TestCommunityDirectory()
          ..activeAnnouncements = [
            CommunityAnnouncement(
              id: '1',
              title: 'Întâlnire în Parcul Central',
              body:
                  'Sâmbătă la ora 10 ne vedem la intrarea dinspre Someș pentru un antrenament ușor în aer liber. '
                  'Aduceți apă, un prosop și haine potrivite pentru vreme.',
              startsAt: designNow,
            ),
          ];
        await open(tester, directory: announced);
        expect(find.byType(Callout), findsOneWidget);
        await _scrollAndCheck(tester, 'chatul cu anunțul');
        await tester.tap(find.textContaining('Întâlnire în Parcul Central', findRichText: true));
        await tester.pumpAndSettle();
        expect(find.byType(AppBottomSheet), findsOneWidget);
        await _scrollAndCheck(tester, 'anunțul întreg');
      });

      testWidgets('punctul de pe tab · $tag', (tester) async {
        final chat = InMemoryChatRepository(now: () => designNow);
        await open(tester, route: AppRoutes.today, chat: chat);
        chat.receive(
          ChatMessage(
            id: 'nou',
            groupId: CommunityTestData.designGroupId,
            author: CommunityTestData.ioana,
            sentAt: designNow.add(const Duration(minutes: 1)),
            text: 'Salut',
          ),
        );
        await tester.pump();
        expect(find.byKey(const ValueKey('tab-unread-dot')), findsOneWidget);
        await _scrollAndCheck(tester, 'Azi, cu punctul');
      });
    }
  }
}

/// Mesajele nu se încarcă (de ex. fără internet).
class _FailingChat extends InMemoryChatRepository {
  _FailingChat({super.now});

  @override
  Stream<List<ChatItem>> watch(String groupId) => Stream.error(const ChatSendException(ChatSendFailure.network));
}

/// Comunitatea nu se încarcă (de ex. fără internet).
class _FailingDirectory implements CommunityDirectory {
  @override
  Future<MyCommunities?> communities() async => throw const ChatSendException(ChatSendFailure.network);

  @override
  Future<CommunitySuspension?> suspension() async => throw const ChatSendException(ChatSendFailure.network);

  @override
  Future<List<CommunityAnnouncement>> announcements() async => const [];
  @override
  Future<void> join(int siruta) async => throw const CommunityChangeException(CommunityChangeFailure.network);

  @override
  Future<void> leave(String areaId) async => throw const CommunityChangeException(CommunityChangeFailure.network);

  @override
  Future<List<CommunityAreaResult>> search(String query) async => const [];
}
