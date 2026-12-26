import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/communities_screens.dart';
import 'package:forma/features/community/presentation/community_chat_view.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/community/presentation/community_screen.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

/// Etapa 14, pas 14C: comutatorul pe Comunitate, Comunitățile tale (două, una, în așteptare), A doua
/// comunitate (căutarea, nota cu regula, intrarea, cererea de grup), ieșirea cu confirmare și tabul fără
/// nicio comunitate. Regulile le aplică depozitul de test, ca serverul.
void main() {
  setUpAll(loadAppFonts);

  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);
  final now = DateTime(2026, 12, 25, 9);
  DateTime clock() => now;

  /// Contul din datele de test: Cluj-Napoca „Acasă”, în afara perioadei libere; cu [second], și Baia de Criș.
  TestCommunityDirectory directory({bool second = false, DateTime? startedAt, DateTime? changedAt}) {
    final d = TestCommunityDirectory(CommunityTestData.zone, clock)
      ..startedAt = startedAt ?? DateTime(2026, 9, 1)
      ..changedAt = changedAt;
    if (second) {
      d.memberships = [
        ...d.memberships,
        CommunityMembership(zone: CommunityTestData.baiaDeCris, home: false, joinedAt: DateTime(2026, 11, 20)),
      ];
    }
    return d;
  }

  Future<void> open(
    WidgetTester tester,
    TestCommunityDirectory d, {
    String route = AppRoutes.community,
    Locale locale = AppLocales.ro,
    Size size = designScreen,
    double textScale = 1,
    CommunitySettings community = inChat,
    GroupRequestRepository? requests,
  }) => pumpForma(
    tester,
    route: route,
    size: size,
    textScale: textScale,
    locale: locale,
    clock: clock,
    savedPlan: designSavedPlan(),
    community: community,
    communityDirectory: d,
    groupRequestRepository: requests,
  );

  AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(ScreenLayout).last));

  group('comutatorul pe Comunitate', () {
    testWidgets('cu o singură comunitate nu apare; cu două, „Acasă” și „Unde studiezi”', (tester) async {
      await open(tester, directory());
      expect(find.byType(CommunitySwitcher), findsNothing);
      expect(find.text('Cluj-Napoca'), findsWidgets);

      await open(tester, directory(second: true));
      expect(find.byType(CommunitySwitcher), findsOneWidget);
      expect(find.bySemanticsLabel('Acasă, Cluj-Napoca'), findsOneWidget);
      expect(find.bySemanticsLabel('Unde studiezi, Baia de Criș'), findsOneWidget);
      expect(find.text('Cluj · 128 de membri · zonă aproximativă'), findsOneWidget);
      expect(find.bySemanticsLabel('Comunitățile tale și detaliile grupului'), findsOneWidget);
    });

    testWidgets('alegerea schimbă grupurile și mesajele și se ține minte', (tester) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.community,
        clock: clock,
        savedPlan: designSavedPlan(),
        community: inChat,
        communityDirectory: directory(second: true),
      );
      expect(find.bySemanticsLabel('Grupuri din Cluj-Napoca'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Unde studiezi, Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Grupuri din Baia de Criș'), findsOneWidget);
      expect(find.text('Hunedoara · 41 de membri · zonă aproximativă'), findsOneWidget);
      expect(container.read(communitySettingsProvider).selectedArea, 'baia-de-cris');
      // Mesajele din Cluj-Napoca nu apar în Baia de Criș.
      expect(find.text('Ioana M.'), findsNothing);
    });

    testWidgets('comunitatea aleasă se redeschide; una din care a ieșit, nu', (tester) async {
      await open(tester, directory(second: true), community: inChat.selectArea('baia-de-cris'));
      expect(find.bySemanticsLabel('Grupuri din Baia de Criș'), findsOneWidget);

      await open(tester, directory(), community: inChat.selectArea('baia-de-cris'));
      expect(find.byType(CommunitySwitcher), findsNothing);
      expect(find.bySemanticsLabel('Grupuri din Cluj-Napoca'), findsOneWidget);
    });

    testWidgets('ⓘ are „Comunitățile tale · 2 din 2” și duce acolo', (tester) async {
      await open(tester, directory(second: true));
      await tester.tap(find.bySemanticsLabel('Comunitățile tale și detaliile grupului'));
      await tester.pumpAndSettle();
      expect(find.text('2 din 2'), findsOneWidget);
      await tester.tap(find.text('Comunitățile tale'));
      await tester.pumpAndSettle();
      expect(find.byType(CommunitiesScreen), findsOneWidget);
    });
  });

  group('Comunitățile tale', () {
    testWidgets('două: cardurile cu „Ieși”, fără loc gol; cele 4 reguli', (tester) async {
      await open(tester, directory(second: true), route: AppRoutes.communityCommunities);
      expect(find.text('ACASĂ · LOCALITATEA CONTULUI'), findsOneWidget);
      expect(find.text('UNDE STUDIEZI SAU LUCREZI'), findsOneWidget);
      expect(find.text('Hunedoara · 3 grupuri · din 20 nov.'), findsOneWidget);
      expect(find.bySemanticsLabel('Ieși din Cluj-Napoca'), findsOneWidget);
      expect(find.bySemanticsLabel('Ieși din Baia de Criș'), findsOneWidget);
      expect(find.textContaining('Adaugă a doua comunitate'), findsNothing);
      for (final rule in [
        'Ieși oricând dintr-o comunitate, fără nicio așteptare.',
        'Regula de 30 de zile se aplică și când schimbi localitatea contului.',
        'O suspendare se aplică în ambele comunități.',
      ]) {
        expect(find.text(rule), findsOneWidget);
      }
    });

    testWidgets('ieșirea cere confirmare, cu data; apoi cardul de așteptare', (tester) async {
      final d = directory(second: true);
      await open(tester, d, route: AppRoutes.communityCommunities);
      await tester.tap(find.bySemanticsLabel('Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.text('IEȘI DIN BAIA DE CRIȘ?'), findsOneWidget);
      expect(find.text('Vei putea intra într-o comunitate nouă de pe 24 ianuarie.'), findsOneWidget);

      // „Anulează” nu iese.
      await tester.tap(find.text('Renunță'));
      await tester.pumpAndSettle();
      expect(d.calls, isEmpty);

      await tester.tap(find.bySemanticsLabel('Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(d.calls, ['leave:baia-de-cris']);
      expect(find.text('A doua comunitate, de pe 24 ian.'), findsOneWidget);
      expect(find.text('Ai ieșit din Baia de Criș pe 25 dec. Mai sunt 30 de zile.'), findsOneWidget);
      expect(find.textContaining('Adaugă a doua comunitate'), findsNothing);
    });

    testWidgets('în primele 7 zile: confirmarea fără dată și locul liber imediat', (tester) async {
      final d = directory(second: true, startedAt: DateTime(2026, 12, 22));
      await open(tester, d, route: AppRoutes.communityCommunities);
      await tester.tap(find.bySemanticsLabel('Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.text('IEȘI DIN BAIA DE CRIȘ?'), findsOneWidget);
      expect(find.textContaining('Vei putea intra'), findsNothing);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.text('Adaugă a doua comunitate'), findsOneWidget);
      expect(find.textContaining('A doua comunitate, de pe'), findsNothing);
    });

    testWidgets('așteptarea după o schimbare de pe alt telefon: „Ultima schimbare”', (tester) async {
      await open(tester, directory(changedAt: DateTime(2026, 12, 10, 9)), route: AppRoutes.communityCommunities);
      expect(find.text('A doua comunitate, de pe 9 ian.'), findsOneWidget);
      expect(find.text('Ultima schimbare: 10 dec. Mai sunt 15 zile.'), findsOneWidget);
    });

    testWidgets('a ieșit și din „Acasă”: tabul trimite la Comunitățile tale, cu „Intră din nou”', (tester) async {
      final d = directory(startedAt: DateTime(2026, 12, 22))..memberships = [];
      await open(tester, d);
      expect(find.byType(CommunityNoneView), findsOneWidget);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Comunitățile tale'));
      await tester.pumpAndSettle();
      expect(find.text('Intră din nou în Cluj-Napoca'), findsOneWidget);
      expect(find.text('Adaugă a doua comunitate'), findsOneWidget);

      await tester.tap(find.text('Intră din nou în Cluj-Napoca'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ești în primele 7 zile'), findsOneWidget);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Intră în comunitatea din Cluj-Napoca'));
      await tester.pumpAndSettle();
      expect(d.calls, ['join:${CommunityTestData.homeSiruta}']);
      expect(find.text('ACASĂ · LOCALITATEA CONTULUI'), findsOneWidget);
    });

    testWidgets('un refuz al serverului se vede pe ecran', (tester) async {
      final d = directory(second: true)
        ..failNext = const CommunityChangeException(CommunityChangeFailure.network);
      await open(tester, d, route: AppRoutes.communityCommunities);
      await tester.tap(find.bySemanticsLabel('Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'Ieși din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.text('Fără internet. Încearcă din nou.'), findsOneWidget);
      expect(find.bySemanticsLabel('Ieși din Baia de Criș'), findsOneWidget);
    });
  });

  group('A doua comunitate', () {
    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump(SecondCommunityScreen.debounce);
      await tester.pumpAndSettle();
    }

    testWidgets('caută, alege din listă și intră; pe tab se deschide comunitatea nouă', (tester) async {
      final d = directory();
      await open(tester, d, route: AppRoutes.communityCommunities);
      await tester.tap(find.text('Adaugă a doua comunitate'));
      await tester.pumpAndSettle();
      expect(find.byType(SecondCommunityScreen), findsOneWidget);
      expect(find.text('După ce intri, următoarea comunitate nouă o poți alege de pe 24 ianuarie. Poți ieși oricând.'),
          findsOneWidget);
      await search(tester, 'Baia');
      expect(find.text('jud. Hunedoara · 3 grupuri · 41 de membri'), findsOneWidget);
      await tester.tap(find.widgetWithText(PrimaryButton, 'Intră în comunitatea din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(d.calls, ['join:87754']);
      expect(find.byType(CommunitySwitcher), findsOneWidget);
      expect(find.bySemanticsLabel('Grupuri din Baia de Criș'), findsOneWidget);
    });

    testWidgets('fără GPS: nicio legătură spre locație, doar căutarea', (tester) async {
      await open(tester, directory(), route: AppRoutes.communitySecond);
      expect(find.textContaining('locația'), findsOneWidget); // „nu folosim locația telefonului”
      expect(find.textContaining('aproximativă'), findsNothing);
    });

    testWidgets('rezultatele sunt radio; comunitățile în care e deja nu apar', (tester) async {
      await open(tester, directory(), route: AppRoutes.communitySecond);
      await search(tester, 'Cluj');
      // Cluj-Napoca e „Acasă”: nu se mai propune.
      expect(find.text('Cluj-Napoca'), findsNothing);
      await search(tester, 'a');
      await search(tester, 'pa');
      expect(find.text('Apahida'), findsOneWidget);
      expect(find.text('jud. Cluj · fără grup încă, îl poți cere'), findsWidgets);
      await search(tester, 'zzz');
      expect(find.text('Nu am găsit nicio localitate.'), findsOneWidget);
    });

    testWidgets('în primele 7 zile, nota cu perioada liberă', (tester) async {
      await open(tester, directory(startedAt: DateTime(2026, 12, 22)), route: AppRoutes.communitySecond);
      expect(
        find.text('Ești în primele 7 zile: până pe 29 decembrie poți schimba liber. După aceea, o schimbare la 30 de zile.'),
        findsOneWidget,
      );
    });

    testWidgets('înainte de 30 de zile: data, iar serverul refuză intrarea', (tester) async {
      final d = directory(changedAt: DateTime(2026, 12, 10, 9));
      await open(tester, d, route: AppRoutes.communitySecond);
      expect(find.text('Poți intra într-o comunitate nouă de pe 9 ianuarie. Poți ieși oricând.'), findsOneWidget);
      await search(tester, 'Baia');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Intră în comunitatea din Baia de Criș'));
      await tester.pumpAndSettle();
      expect(find.text('Poți intra într-o comunitate nouă de pe 9 ianuarie.'), findsOneWidget);
      expect(d.memberships, hasLength(1));
    });

    testWidgets('o localitate fără grup: „Cere un grup pentru …”, fără bifa de moderator', (tester) async {
      final requests = InMemoryGroupRequestRepository(now: clock);
      final d = directory();
      await open(tester, d, route: AppRoutes.communitySecond, requests: requests);
      await search(tester, 'Flore');
      await tester.tap(find.widgetWithText(PrimaryButton, 'Cere un grup pentru Florești'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Înapoi la A doua comunitate'), findsOneWidget);
      expect(find.text('Florești, jud. Cluj'), findsOneWidget);
      expect(find.textContaining('moderator'), findsNothing);
      expect(find.text('Schimbă localitatea'), findsNothing);
      await tapVisible(tester, find.byType(PrimaryButton));
      expect(requests.calls, ['request:false:57706']);
      // Cererea nu consumă schimbarea.
      expect(d.changedAt, isNull);
      expect(d.calls, isEmpty);
    });
  });

  group('aranjarea, ținte de 48 și text mărit', () {
    for (final locale in AppLocales.supported) {
      for (final (name, size, textScale) in [
        ('390×844 · text 1,3×', designScreen, 1.3),
        ('320×568', smallScreen, 1.0),
        ('320×568 · text 1,3×', smallScreen, 1.3),
      ]) {
        final tag = '${locale.languageCode} · $name';

        Future<void> check(WidgetTester tester, String what) async {
          expect(tester.takeException(), isNull, reason: '$what (la deschidere)');
          // Lista verticală cea mai mare (chatul e întors, de jos în sus), ca în accessibility_audit_test.
          final vertical =
              find.byType(Scrollable).evaluate().where((e) => (e.widget as Scrollable).axisDirection.index.isEven).toList()
                ..sort((a, b) => (b.size!.width * b.size!.height).compareTo(a.size!.width * a.size!.height));
          final list = vertical.isEmpty
              ? find.byType(ScreenLayout).last
              : find.byElementPredicate((e) => e == vertical.first);
          final seen = <RenderMinTouchTarget>{};
          checkTouchTargets(tester, list, seen);
          if (vertical.isNotEmpty) {
            final state = tester.state<ScrollableState>(list);
            while (state.position.pixels < state.position.maxScrollExtent) {
              state.position.jumpTo((state.position.pixels + 300).clamp(0, state.position.maxScrollExtent));
              await tester.pump();
              checkTouchTargets(tester, list, seen);
            }
          }
          expect(tester.takeException(), isNull, reason: what);
        }

        Future<void> openAt(WidgetTester tester, TestCommunityDirectory d, String route) =>
            open(tester, d, route: route, locale: locale, size: size, textScale: textScale);

        testWidgets('comutatorul · $tag', (tester) async {
          await openAt(tester, directory(second: true), AppRoutes.community);
          expect(find.byType(CommunitySwitcher), findsOneWidget);
          final tabs = find.descendant(of: find.byType(CommunitySwitcher), matching: find.byType(Pressable));
          for (final tab in tabs.evaluate()) {
            expect(tab.size!.height, greaterThanOrEqualTo(52));
          }
          await check(tester, 'comutatorul');
        });

        testWidgets('Comunitățile tale, cele trei stări · $tag', (tester) async {
          await openAt(tester, directory(second: true), AppRoutes.communityCommunities);
          await check(tester, 'două');
          await openAt(tester, directory(), AppRoutes.communityCommunities);
          expect(find.text(l10n(tester).communitiesAdd), findsOneWidget);
          await check(tester, 'una');
          await openAt(tester, directory(changedAt: DateTime(2026, 12, 20)), AppRoutes.communityCommunities);
          expect(find.textContaining(l10n(tester).communitiesWaitingTitle('').trim()), findsOneWidget);
          await check(tester, 'în așteptare');
        });

        testWidgets('A doua comunitate, cu rezultate · $tag', (tester) async {
          await openAt(tester, directory(), AppRoutes.communitySecond);
          await tester.enterText(find.byType(EditableText), 'Flore');
          await tester.pump(SecondCommunityScreen.debounce);
          await tester.pumpAndSettle();
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          await check(tester, 'rezultatele');
        });

        testWidgets('confirmarea ieșirii · $tag', (tester) async {
          await openAt(tester, directory(second: true), AppRoutes.communityCommunities);
          await tapVisible(tester, find.bySemanticsLabel(l10n(tester).communitiesLeaveName('Baia de Criș')));
          expect(find.byType(AppBottomSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
          checkTouchTargets(tester, find.byType(AppBottomSheet), {}, within: find.byType(AppBottomSheet));
        });
      }
    }
  });
}
