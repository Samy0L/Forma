import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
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
  }) => pumpForma(
    tester,
    route: AppRoutes.community,
    savedPlan: designSavedPlan(),
    community: community,
    services: services,
    history: history,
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
        localityChangedAt: localityChangedAt,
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

    testWidgets('fără grupuri în zonă: mesajul sincer, fără „Intră în grup”', (tester) async {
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
      expect(find.text('București · Sectorul 3'), findsOneWidget);
      expect(find.text('Încă nu există un grup pentru localitatea ta.'), findsOneWidget);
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
      await tester.tap(find.text('Blochează'));
      await tester.pumpAndSettle();
      expect(find.text('Ioana M.'), findsNothing);
      expect(settings(c).blockedIds, {'ioana'});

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
