import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_notices.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/today/presentation/today_screen.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  // Fonturile reale: cu fontul de test, conversația nu mai încape și lista nu o construiește.
  setUpAll(loadAppFonts);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);

  Future<ProviderContainer> open(
    WidgetTester tester, {
    CommunitySettings community = CommunitySettings.initial,
    TestServices? services,
    WorkoutHistory? history,
    ChatRepository? chat,
  }) => pumpForma(
    tester,
    route: AppRoutes.community,
    savedPlan: designSavedPlan(),
    community: community,
    services: services,
    history: history,
    chatRepository: chat,
  );

  CommunitySettings settings(ProviderContainer c) => c.read(communitySettingsProvider);

  Future<void> pickYear(WidgetTester tester, int year) async {
    await tester.tap(find.text('Alege anul'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('$year'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('$year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuă'));
    await tester.pumpAndSettle();
  }

  group('vârsta', () {
    testWidgets('anul nașterii cu 16+ duce la explicație și reguli; anul nu se păstrează', (tester) async {
      final c = await open(tester);
      expect(find.text('Anul nașterii'), findsOneWidget);
      expect(find.textContaining('16'), findsNothing, reason: 'pragul nu se afișează');
      await pickYear(tester, 1995);
      expect(settings(c).age, AgeAnswer.atLeast18);
      expect(find.text('Intră în grup'), findsOneWidget);
      expect(find.text('Regulile grupului'), findsOneWidget);
    });

    testWidgets('sub 16: tabul închis, o singură corectură din Profil', (tester) async {
      final c = await open(tester);
      await pickYear(tester, 2015);
      expect(find.textContaining('Comunitatea nu e încă pentru tine'), findsOneWidget);
      expect(find.textContaining('o dată din Profil'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Am greșit anul nașterii'));
      await tester.pumpAndSettle();
      expect(
        find.text('Poți face asta o singură dată. Comunitatea îți va cere din nou anul nașterii.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Corectează anul'));
      await tester.pumpAndSettle();
      expect(find.text('Alege anul'), findsOneWidget, reason: 'înapoi la Comunitate, cu întrebarea');

      await pickYear(tester, 2014);
      expect(settings(c).step, CommunityStep.closed);
      expect(find.textContaining('o dată din Profil'), findsNothing);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Am greșit anul nașterii'), findsNothing);
    });

    testWidgets('cu cont: categoria se salvează în profil; fără internet, eroarea și același ecran', (tester) async {
      final account = FakeAccountRepository()
        ..emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
      addTearDown(account.dispose);
      final c = await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        accountRepository: account,
      );
      account.failNext = AccountFailure.network;
      await pickYear(tester, 2009);
      expect(find.text('Nu ne putem conecta. Verifică internetul și încearcă din nou.'), findsOneWidget);
      expect(find.text('Anul nașterii'), findsOneWidget);
      expect(account.profile.ageGroup, isNull);

      await tester.tap(find.text('Continuă'));
      await tester.pumpAndSettle();
      expect(account.calls, contains('updateProfile:age=16_17'));
      expect(account.profile.ageGroup, AgeGroup.from16to17);
      expect(settings(c).age, AgeAnswer.from16to17);
      expect(find.text('Anul nașterii'), findsNothing);
    });

    testWidgets('restul aplicației merge cu tabul închis', (tester) async {
      await open(tester, community: const CommunitySettings(age: AgeAnswer.under16));
      await tester.tap(find.text('Azi'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.textContaining('Comunitatea nu e încă pentru tine'), findsNothing);
    });
  });

  group('grupul localității', () {
    const adult = CommunitySettings(age: AgeAnswer.atLeast18);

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

    testWidgets('o singură dată: localitatea, ce văd ceilalți, regulile, apoi „Intră în grup”', (tester) async {
      final services = TestServices();
      final c = await open(tester, community: adult, services: services);
      expect(find.text('GRUPUL LOCALITĂȚII TALE'), findsOneWidget);
      expect(find.text('Cluj-Napoca'), findsOneWidget);
      expect(find.text('128 de membri'), findsOneWidget);
      expect(find.textContaining('Nu folosim locația telefonului'), findsOneWidget);
      expect(find.textContaining('niciodată emailul sau telefonul'), findsOneWidget);
      expect(find.text('Regulile grupului'), findsOneWidget);
      expect(find.text('Schimbă localitatea'), findsNothing, reason: 'fără server nu există profil');

      await tapVisible(tester, find.text('Intră în grup'));
      expect(settings(c).joined, isTrue);
      expect(services.location.requests, 0, reason: 'locația telefonului nu se mai folosește');
      expect(find.textContaining('Cluj-Napoca  · 128 de membri', findRichText: true), findsOneWidget);
      expect(find.text('Grupul localității din profilul tău.'), findsOneWidget);
      expect(find.textContaining('Grup moderat.', findRichText: true), findsOneWidget);
    });

    testWidgets('fără grupuri în zonă: cererea de grup, fără „Intră în grup”', (tester) async {
      final directory = TestCommunityDirectory(
        const CommunityZone(id: 'x', city: 'București', district: 'Sectorul 3', members: 4, groups: []),
      );
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        communityDirectory: directory,
      );
      expect(find.text('ÎNCĂ NU EXISTĂ UN GRUP ÎN BUCUREȘTI · SECTORUL 3'), findsOneWidget);
      expect(find.text('Cere grupul București · Sectorul 3'), findsOneWidget);
      expect(find.text('Intră în grup'), findsNothing);
    });

    testWidgets('fără internet: mesajul și „Încearcă din nou”', (tester) async {
      final directory = TestCommunityDirectory(null);
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: adult,
        communityDirectory: directory,
      );
      expect(find.textContaining('Nu am putut încărca grupul'), findsOneWidget);
      directory.zone = CommunityTestData.zone;
      await tapVisible(tester, find.text('Încearcă din nou'));
      expect(find.text('Intră în grup'), findsOneWidget);
    });

    testWidgets('eroare la încărcare (Riverpod reîncearcă singur): tot „Încearcă din nou”', (tester) async {
      final directory = _FailingDirectory();
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        communityDirectory: directory,
      );
      expect(find.textContaining('Nu am putut încărca grupul'), findsOneWidget);
      directory.failing = false;
      await tapVisible(tester, find.text('Încearcă din nou'));
      expect(find.textContaining('Fabricii'), findsOneWidget);
    });

    testWidgets('cu cont: „Schimbă localitatea” salvează în profil, cu limita de 30 de zile', (tester) async {
      final account = signedIn();
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: adult,
        accountRepository: account,
      );
      await tapVisible(tester, find.text('Schimbă localitatea'));
      expect(find.text('Stabilește grupul tău din Comunitate. Se poate schimba o dată la 30 de zile.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Flor');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Florești'));
      await tester.pumpAndSettle();
      expect(account.profile.locality.siruta, 57706);
      expect(find.byType(LocalitySearchSheet), findsNothing);
    });

    testWidgets('schimbată acum 5 zile: foaia arată data de la care se poate schimba din nou', (tester) async {
      final account = signedIn(localityChangedAt: DateTime(2026, 12, 13, 10));
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        accountRepository: account,
      );
      await tester.tap(find.bySemanticsLabel('Detalii grup'));
      await tester.pumpAndSettle();
      expect(find.text('Localitatea: Cluj-Napoca'), findsOneWidget);
      await tester.tap(find.text('Schimbă'));
      await tester.pumpAndSettle();
      expect(find.text('Poți schimba localitatea din nou de pe 12 ianuarie 2027.'), findsOneWidget);
      expect(find.byType(LocalitySearchSheet), findsNothing);
      expect(account.calls, isNot(contains('updateProfile')));
    });

    testWidgets('serverul refuză schimbarea: aceeași foaie, cu data de la server', (tester) async {
      final account = signedIn();
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: adult,
        accountRepository: account,
      );
      await tapVisible(tester, find.text('Schimbă localitatea'));
      await tester.enterText(find.byType(EditableText), 'Flor');
      await tester.pump(LocalitySearchSheet.debounce);
      await tester.pumpAndSettle();
      account.failNextException = AccountException(AccountFailure.localityTooSoon, null, DateTime(2027, 1, 3, 12));
      await tester.tap(find.text('Florești'));
      await tester.pumpAndSettle();
      expect(find.text('Poți schimba localitatea din nou de pe 3 ianuarie 2027.'), findsOneWidget);
      expect(account.profile.locality.siruta, 54984);
    });
  });

  group('chatul', () {
    testWidgets('conversația din design', (tester) async {
      await open(tester, community: inChat);
      expect(find.text('COMUNITATE'), findsOneWidget);
      expect(find.text('MENTOR'), findsNothing, reason: 'insigna rămâne ascunsă până la criterii');
      expect(find.text('08:24'), findsOneWidget);
      expect(find.textContaining('Văzut'), findsNothing);
      expect(find.text('Începători'), findsOneWidget);
      expect(find.text('Mara a terminat Corp întreg A'), findsOneWidget);
      expect(find.text('6 exerciții · 2 recorduri noi'), findsOneWidget);
      expect(find.text('Bravo · 12'), findsOneWidget);
    });

    testWidgets('sus în listă vin mesajele mai vechi, o pagină odată', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow, pageSize: 10);
      const group = CommunityTestData.designGroupId;
      chat.seedOlder(group, [
        for (var i = 0; i < 60; i++)
          ChatMessage(
            id: 'old-$i',
            groupId: group,
            author: CommunityTestData.radu,
            sentAt: DateTime(2026, 12, 10, 8).add(Duration(minutes: i)),
            text: 'Mesaj vechi $i',
          ),
      ]);
      final c = await open(tester, community: inChat, chat: chat);
      int loaded() => c.read(chatItemsProvider(group)).value!.length;
      final first = loaded();
      expect(first, lessThan(64), reason: 'la început, doar paginile care umplu ecranul');
      expect(find.text('Mesaj vechi 0'), findsNothing);
      for (var i = 0; i < 40 && find.text('Mesaj vechi 0').evaluate().isEmpty; i++) {
        // Chatul e ultima listă de pe ecran.
        await tester.drag(find.byType(ListView).last, const Offset(0, 600));
        await tester.pumpAndSettle();
      }
      expect(find.text('Mesaj vechi 0'), findsOneWidget);
      expect(loaded(), 64, reason: 'cele 4 din design + 60 mai vechi, fiecare o dată');
      expect(await chat.loadOlder(group), isFalse, reason: 'nu mai sunt mesaje mai vechi');
    });

    testWidgets('primul mesaj cere regulile; după acceptare, mesajul apare', (tester) async {
      final c = await open(tester, community: const CommunitySettings(age: AgeAnswer.atLeast18, joined: true));
      final send = find.bySemanticsLabel('Trimite');
      await tester.enterText(find.byType(EditableText), '  Vin și eu sâmbătă!  ');
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Înainte de primul mesaj, citește regulile și acceptă-le.'), findsOneWidget);
      await tester.tap(find.text('Accept regulile'));
      await tester.pumpAndSettle();
      expect(settings(c).canPost, isTrue);
      expect(find.text('Vin și eu sâmbătă!'), findsOneWidget);
      expect(find.text('Vin și eu sâmbătă!'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'Al doilea');
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Al doilea'), findsOneWidget, reason: 'fără foaia regulilor a doua oară');
    });

    testWidgets('regulile refuzate: mesajul nu pleacă', (tester) async {
      await open(tester, community: const CommunitySettings(age: AgeAnswer.atLeast18, joined: true));
      await tester.enterText(find.byType(EditableText), 'Salut');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Trimite'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Renunță'));
      await tester.pumpAndSettle();
      expect(find.text('Salut'), findsOneWidget, reason: 'doar în câmp');
      expect(find.byType(EditableText), findsOneWidget);
    });

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Trimite'));
      await tester.pumpAndSettle();
    }

    testWidgets('mesajul refuzat de server: motivul sub bară, textul rămâne în câmp', (tester) async {
      final chat = InMemoryChatRepository(
        now: () => designNow,
        rejects: (text) => switch (text) {
          'multe' => ChatSendException(ChatSendFailure.rateLimited, DateTime(2026, 12, 18, 10, 12)),
          'link' => const ChatSendException(ChatSendFailure.linksNotAllowed),
          'iar' => const ChatSendException(ChatSendFailure.duplicate),
          'fără net' => const ChatSendException(ChatSendFailure.network),
          _ => null,
        },
      );
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        chatRepository: chat,
      );
      await type(tester, 'multe');
      expect(find.text('Ai trimis multe mesaje în ultima oră. Poți scrie din nou de la 10:12.'), findsOneWidget);
      expect(find.text('multe'), findsOneWidget, reason: 'doar în câmp');

      await type(tester, 'link');
      expect(find.textContaining('Poți scrie din nou'), findsNothing, reason: 'un text nou șterge motivul vechi');
      expect(find.text('În primele 7 zile de la crearea contului, mesajele nu pot avea linkuri.'), findsOneWidget);
      await type(tester, 'iar');
      expect(find.text('Ai trimis deja același mesaj în ultimele 24 de ore.'), findsOneWidget);
      await type(tester, 'fără net');
      expect(find.text('Mesajul n-a plecat. Verifică internetul și încearcă din nou.'), findsOneWidget);

      await type(tester, 'Merge acum');
      expect(find.textContaining('n-a plecat'), findsNothing);
      expect(find.text('Merge acum'), findsOneWidget, reason: 'în conversație');
    });

    testWidgets('mesajul tău ascuns: „Ascuns până la verificare” și „Ce înseamnă?”', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow, hides: (text) => text.contains('cuvânt'));
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        chatRepository: chat,
      );
      expect(find.text('Ascuns până la verificare'), findsNothing);
      await type(tester, 'un cuvânt filtrat');
      expect(find.text('un cuvânt filtrat'), findsOneWidget);
      expect(find.text('Ascuns până la verificare'), findsOneWidget);
      final link = find.ancestor(of: find.text('Ce înseamnă?'), matching: find.byType(GhostLink));
      expect(tester.getSize(link).height, greaterThanOrEqualTo(44));
      await tester.tap(find.text('Ce înseamnă?'));
      await tester.pumpAndSettle();
      expect(
        find.text('Un moderator verifică mesajul. Dacă respectă regulile, devine vizibil pentru toți.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Am înțeles'));
      await tester.pumpAndSettle();
      expect(find.text('Mesaj ascuns'.toUpperCase()), findsNothing);
    });

    testWidgets('mesajele nu se încarcă: mesajul și „Încearcă din nou”', (tester) async {
      final chat = _FailingChat(now: () => designNow);
      await pumpForma(
        tester,
        route: AppRoutes.community,
        savedPlan: designSavedPlan(),
        community: inChat,
        chatRepository: chat,
      );
      expect(find.textContaining('Nu am putut încărca grupul'), findsOneWidget);
      chat.failing = false;
      await tester.tap(find.text('Încearcă din nou'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Fabricii'), findsOneWidget);
    });

    testWidgets('„Trimite” e dezactivat fără text', (tester) async {
      await open(tester, community: inChat);
      final semantics = tester.getSemantics(find.bySemanticsLabel('Trimite'));
      expect(semantics.flagsCollection.isEnabled, Tristate.isFalse);
    });

    testWidgets('raportarea: motivul, apoi mesajul dispare doar pentru tine', (tester) async {
      final c = await open(tester, community: inChat);
      await tester.longPress(find.textContaining('Fabricii'));
      await tester.pumpAndSettle();
      expect(find.text('Mesajul dispare din conversația ta.'), findsOneWidget);
      await tester.tap(find.text('Spam sau reclamă'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Raportează'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Fabricii'), findsNothing);
      expect(find.text('Radu T.'), findsNothing);
      expect(settings(c).reported, hasLength(1));
    });

    testWidgets('blocarea din foaia de raportare, cu confirmare; deblocarea din ⓘ', (tester) async {
      final c = await open(tester, community: inChat);
      await tester.longPress(find.textContaining('presa de picioare'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blochează pe Ioana M.'));
      await tester.pumpAndSettle();
      expect(find.text('BLOCHEZI PE IOANA M.?'), findsOneWidget);
      expect(find.textContaining('Mesajul ajunge și la moderatori.'), findsOneWidget);
      await tester.tap(find.text('Blochează'));
      await tester.pumpAndSettle();
      expect(find.text('Ioana M.'), findsNothing);
      expect(settings(c).blockedIds, {'ioana'});
      final chat = c.read(chatRepositoryProvider) as InMemoryChatRepository;
      expect(chat.blocked, {'ioana'});
      expect(chat.blockReports, hasLength(1), reason: 'mesajul din care a pornit blocarea ajunge la moderare');
      expect(chat.reports, isEmpty, reason: 'nu ca raportare obișnuită');

      await tester.tap(find.bySemanticsLabel('Detalii grup'));
      await tester.pumpAndSettle();
      expect(find.text('Ioana M.'), findsOneWidget, reason: 'în rândul „Persoane blocate”');
      await tester.tap(find.text('Persoane blocate'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Deblochează pe Ioana M.'));
      await tester.pumpAndSettle();
      expect(find.text('Nu ai blocat pe nimeni.'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Închide'));
      await tester.pumpAndSettle();
      expect(find.text('Ioana M.'), findsOneWidget, reason: 'mesajele ei revin');
    });

    testWidgets('„Bravo” se dă și se retrage', (tester) async {
      await open(tester, community: inChat);
      await tester.tap(find.text('Bravo · 12'));
      await tester.pumpAndSettle();
      expect(find.text('Bravo · 13'), findsOneWidget);
      await tester.tap(find.text('Bravo · 13'));
      await tester.pumpAndSettle();
      expect(find.text('Bravo · 12'), findsOneWidget);
    });

    testWidgets('alt grup: fără mesaje încă', (tester) async {
      await open(tester, community: inChat);
      await tester.tap(find.text('Antrenament acasă'));
      await tester.pumpAndSettle();
      expect(find.text('Niciun mesaj încă. Scrie primul.'), findsOneWidget);
      expect(find.textContaining('Fabricii'), findsNothing);
    });

    testWidgets('„+” partajează doar ultimul antrenament: numele, exercițiile, recordurile', (tester) async {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 14), [
          exerciseLog(ExerciseId.legPress, weightKg: 40),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
        ], id: 'a'),
        workoutOn(
          DateTime(2026, 12, 16),
          [exerciseLog(ExerciseId.legPress, weightKg: 45)],
          session: fullBodyB,
          id: 'b',
        ),
      ]);
      await open(tester, community: inChat, history: history);
      await tester.tap(find.bySemanticsLabel('Atașează'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Fără poze, fără locație.'), findsOneWidget);
      expect(find.text('Ai terminat Corp întreg B'), findsOneWidget);
      expect(find.text('1 exercițiu · 1 record nou'), findsOneWidget);
      await tester.tap(find.text('Partajează în Cluj-Napoca'));
      await tester.pumpAndSettle();
      expect(find.text('Ai terminat Corp întreg B'), findsOneWidget);
      expect(find.text('Bravo · 0'), findsOneWidget);
    });

    testWidgets('fără antrenamente nu e nimic de partajat', (tester) async {
      await open(tester, community: inChat);
      await tester.tap(find.bySemanticsLabel('Atașează'));
      await tester.pumpAndSettle();
      expect(find.text('Termină un antrenament ca să-l poți partaja.'), findsOneWidget);
      expect(find.textContaining('Partajează în'), findsNothing);
    });

    testWidgets('ⓘ fără server: localitatea, fără „Schimbă”', (tester) async {
      await open(tester, community: inChat);
      await tester.tap(find.bySemanticsLabel('Detalii grup'));
      await tester.pumpAndSettle();
      expect(find.text('Localitatea: Cluj-Napoca'), findsOneWidget);
      expect(find.text('Schimbă'), findsNothing);
      expect(find.text('Oprește locația'), findsNothing);
    });

    testWidgets('cu tastatura deschisă, bara de taburi se ascunde', (tester) async {
      await open(tester, community: inChat);
      expect(find.text('Profil'), findsOneWidget);
      tester.view.viewInsets = FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(find.text('Profil'), findsNothing);
      final composer = tester.getRect(find.bySemanticsLabel('Trimite'));
      expect(composer.bottom, lessThanOrEqualTo(844 - 300));
    });
  });

  group('punctul de pe tab', () {
    final dot = find.byKey(const ValueKey('tab-unread-dot'));
    var next = 0;
    ChatMessage fromIoana(DateTime at) => ChatMessage(
      id: 'nou-${next++}',
      groupId: CommunityTestData.designGroupId,
      author: CommunityTestData.ioana,
      sentAt: at,
      text: 'Cine vine mâine la sală?',
    );

    Future<ProviderContainer> start(WidgetTester tester, InMemoryChatRepository chat, {String? route}) => pumpForma(
      tester,
      route: route ?? AppRoutes.today,
      savedPlan: designSavedPlan(),
      community: inChat,
      chatRepository: chat,
    );

    testWidgets('un mesaj nou de la alții pune punctul pe Comunitate; tabul deschis îl șterge', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow);
      final c = await start(tester, chat);
      expect(dot, findsNothing);
      expect(find.bySemanticsLabel('Comunitate, mesaje noi'), findsNothing);

      final first = designNow.add(const Duration(minutes: 1));
      chat.receive(fromIoana(first));
      await tester.pump();
      expect(dot, findsOneWidget);
      expect(tester.getSize(dot), const Size(11, 11), reason: '8 px + conturul de 1,5 px');
      final decoration = tester.widget<Container>(dot).decoration! as BoxDecoration;
      expect(decoration.color, AppColors.ink);
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.border, Border.all(color: AppColors.volt, width: 1.5));
      final icon = tester.getRect(
        find.descendant(of: find.bySemanticsLabel('Comunitate, mesaje noi'), matching: find.byType(AppIcon)),
      );
      expect(tester.getRect(dot).center.dy, lessThan(icon.center.dy), reason: 'în colțul de sus al iconiței');
      expect(tester.getRect(dot).center.dx, greaterThan(icon.center.dx));

      await tester.tap(find.bySemanticsLabel('Comunitate, mesaje noi'));
      await tester.pumpAndSettle();
      expect(dot, findsNothing);
      expect(settings(c).lastSeen, first.toUtc());

      await tester.tap(find.text('Azi'));
      await tester.pumpAndSettle();
      expect(dot, findsNothing, reason: 'mesajul a fost văzut');
      expect(find.bySemanticsLabel('Comunitate'), findsOneWidget);

      chat.receive(fromIoana(first.add(const Duration(minutes: 5))));
      await tester.pump();
      expect(dot, findsOneWidget);
    });

    testWidgets('pe tabul Comunității, mesajele care sosesc sunt văzute pe loc', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow);
      final c = await start(tester, chat, route: AppRoutes.community);
      final at = designNow.add(const Duration(minutes: 2));
      chat.receive(fromIoana(at));
      await tester.pump();
      expect(dot, findsNothing);
      expect(settings(c).lastSeen, at.toUtc());

      await tester.tap(find.text('Azi'));
      await tester.pumpAndSettle();
      expect(dot, findsNothing);
    });

    testWidgets('mesajele tale nu pun punctul', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow);
      await start(tester, chat);
      await chat.send(CommunityTestData.designGroupId, 'Am terminat antrenamentul');
      await tester.pump();
      expect(dot, findsNothing);
    });

    testWidgets('fără chat (vârsta, ecranul localității) nu apare punctul', (tester) async {
      final chat = InMemoryChatRepository(now: () => designNow);
      for (final community in [CommunitySettings.initial, const CommunitySettings(age: AgeAnswer.atLeast18)]) {
        await pumpForma(
          tester,
          route: AppRoutes.today,
          savedPlan: designSavedPlan(),
          community: community,
          chatRepository: chat,
        );
        chat.receive(fromIoana(designNow.add(const Duration(minutes: 3))));
        await tester.pump();
        expect(dot, findsNothing, reason: '${community.step}');
      }
    });
  });

  testWidgets('după resetarea fișierului, anunțul apare o dată', (tester) async {
    final c = await open(tester, community: CommunitySettings.afterReset);
    expect(
      find.text('Setările comunității au fost resetate. Persoanele blocate anterior trebuie blocate din nou.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Am înțeles'));
    await tester.pumpAndSettle();
    expect(settings(c).resetNotice, isFalse);
    expect(find.text('Alege anul'), findsOneWidget);
  });
}

/// Mesajele nu se încarcă (de ex. fără internet) cât timp [failing].
class _FailingChat extends InMemoryChatRepository {
  _FailingChat({super.now});

  bool failing = true;

  @override
  Stream<List<ChatItem>> watch(String groupId) =>
      failing ? Stream.error(const ChatSendException(ChatSendFailure.network)) : super.watch(groupId);
}

/// Comunitatea nu se încarcă (de ex. fără internet) cât timp [failing].
class _FailingDirectory implements CommunityDirectory {
  bool failing = true;

  @override
  Future<MyCommunities?> communities() async => failing
      ? throw const ChatSendException(ChatSendFailure.network)
      : const MyCommunities(
          communities: [CommunityMembership(zone: CommunityTestData.zone, home: true)],
          home: CommunityTestData.zone,
          homeSiruta: CommunityTestData.homeSiruta,
        );

  @override
  Future<CommunitySuspension?> suspension() async =>
      failing ? throw const ChatSendException(ChatSendFailure.network) : null;

  @override
  Future<List<CommunityAnnouncement>> announcements() async => const [];
  @override
  Future<void> join(int siruta) async => throw const CommunityChangeException(CommunityChangeFailure.network);

  @override
  Future<void> leave(String areaId) async => throw const CommunityChangeException(CommunityChangeFailure.network);

  @override
  Future<List<CommunityAreaResult>> search(String query) async => const [];
}
