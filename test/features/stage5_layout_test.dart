import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';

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
      localityChangedAt: localityChangedAt,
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
      );

      testWidgets('grupul localității și schimbarea localității · $tag', (tester) async {
        await open(tester, community: adult, account: signedIn());
        await _scrollAndCheck(tester, 'grupul localității, cu cont');
        await tester.tap(find.text(ro ? 'Schimbă localitatea' : 'Change town'));
        await tester.pumpAndSettle();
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
  Future<CommunityZone?> mine() async => throw const ChatSendException(ChatSendFailure.network);
}
