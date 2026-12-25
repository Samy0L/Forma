import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/consent_renewal_banner.dart';
import 'package:forma/features/account/presentation/consents_screen.dart';
import 'package:forma/features/today/presentation/today_screen.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

const _user = AccountUser(id: 'u1', email: 'ana@example.com', emailConfirmed: true);
const _bannerKey = Key('today-consent-renewals');
const _health = Key('consents-renewal-healthData');
const _analytics = Key('consents-renewal-analytics');

void checkScreenTargets<T extends Widget>(WidgetTester tester) {
  final screen = find.byType(T);
  checkTouchTargets(
    tester,
    find.descendant(of: screen, matching: find.byType(Scrollable)).first,
    {},
    within: screen,
  );
}

/// Bannerul unic pentru acordurile cu text nou (AziBannerAcorduri) și Acordurile tale cu grupul „Au
/// text nou” (AcorduriTextNou), din DESIGN-ajustari-2.md §1–2.
void main() {
  setUpAll(loadAppFonts);
  final ro = lookupAppLocalizations(AppLocales.ro);
  final en = lookupAppLocalizations(AppLocales.en);

  group('textul bannerului', () {
    test('un acord: „unui acord” și propoziția doar pentru el', () {
      expect(consentRenewalBannerText(ro, [ConsentKind.healthData]), (
        'Am schimbat textul unui acord',
        'Până alegi, datele de sănătate nu se sincronizează.',
      ));
      expect(consentRenewalBannerText(ro, [ConsentKind.analytics]), (
        'Am schimbat textul unui acord',
        'Până alegi, statisticile sunt oprite.',
      ));
      expect(consentRenewalBannerText(ro, [ConsentKind.marketing]).$2, 'Până alegi, nu primești noutăți.');
    });

    test('două și trei acorduri, ca în design', () {
      expect(consentRenewalBannerText(ro, [ConsentKind.healthData, ConsentKind.analytics]), (
        'Am schimbat textul a 2 acorduri',
        'Până alegi, datele de sănătate nu se sincronizează și statisticile sunt oprite.',
      ));
      expect(consentRenewalBannerText(ro, [ConsentKind.healthData, ConsentKind.analytics, ConsentKind.marketing]), (
        'Am schimbat textul a 3 acorduri',
        'Până alegi, datele de sănătate nu se sincronizează, statisticile sunt oprite și nu primești noutăți.',
      ));
    });

    test('în engleză', () {
      expect(consentRenewalBannerText(en, [ConsentKind.analytics]), (
        'We changed the text of one agreement',
        'Until you choose, statistics are off.',
      ));
      expect(consentRenewalBannerText(en, [ConsentKind.healthData, ConsentKind.analytics]), (
        'We changed the text of 2 agreements',
        "Until you choose, health data doesn't sync and statistics are off.",
      ));
    });
  });

  group('ce se salvează', () {
    const all = ConsentState(
      {
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.healthData: true,
        ConsentKind.analytics: true,
        ConsentKind.marketing: false,
        ConsentKind.equipmentRecognition: true,
      },
      outdated: {ConsentKind.equipmentRecognition, ConsentKind.healthData, ConsentKind.marketing},
    );

    test('acordurile cu text nou, în ordinea de pe ecran; un refuz vechi nu se cere din nou', () {
      expect(all.renewals, [ConsentKind.healthData, ConsentKind.equipmentRecognition]);
      expect(const ConsentState({ConsentKind.analytics: true}).renewals, isEmpty);
    });

    test('fără răspuns nu se scrie nimic; „Nu accept” se scrie, deși acordul era deja oprit', () {
      final saved = all.choices;
      expect(ConsentState.changesWithRenewals(saved, saved, {ConsentKind.healthData: null}), isEmpty);
      expect(
        ConsentState.changesWithRenewals(saved, saved, {ConsentKind.healthData: false, ConsentKind.equipmentRecognition: true}),
        {ConsentKind.healthData: false, ConsentKind.equipmentRecognition: true},
      );
    });

    test('comutatoarele din „Celelalte” se scriu ca până acum, alături de răspunsuri', () {
      final saved = all.choices;
      expect(
        ConsentState.changesWithRenewals(saved, saved.copyWith(marketing: true, analytics: false), {ConsentKind.healthData: null}),
        {ConsentKind.analytics: false, ConsentKind.marketing: true},
      );
    });
  });

  late FakeAccountRepository account;
  setUp(() => account = FakeAccountRepository());
  tearDown(() => account.dispose());

  Future<ProviderContainer> pumpToday(
    WidgetTester tester, {
    Set<ConsentKind> outdated = const {ConsentKind.healthData, ConsentKind.analytics},
    Size size = designScreen,
    double textScale = 1,
    Locale locale = AppLocales.ro,
  }) {
    account
      ..consents = ConsentState({
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.healthData: true,
        ConsentKind.analytics: true,
        ConsentKind.marketing: false,
        ConsentKind.equipmentRecognition: true,
      }, outdated: outdated)
      ..emitUser(_user);
    return pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      size: size,
      textScale: textScale,
      locale: locale,
      accountRepository: account,
    );
  }

  Future<ProviderContainer> pumpConsents(WidgetTester tester, {Size size = designScreen, double textScale = 1, Locale locale = AppLocales.ro}) async {
    final container = await pumpToday(tester, size: size, textScale: textScale, locale: locale);
    await tapVisible(tester, find.byKey(_bannerKey));
    expect(currentPath(container), AppRoutes.profileConsents);
    return container;
  }

  Finder inCard(Key card, String text) => find.descendant(of: find.byKey(card), matching: find.text(text));

  bool selected(WidgetTester tester, Finder finder) =>
      tester.getSemantics(finder).flagsCollection.isSelected == Tristate.isTrue;

  group('bannerul de pe Azi', () {
    testWidgets('un singur banner pentru două acorduri, sub zile, cu iconița document pe volt și „Vezi”', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpToday(tester);
      expect(find.byType(ConsentRenewalBanner), findsOneWidget);
      expect(find.text('Am schimbat textul a 2 acorduri'), findsOneWidget);
      expect(
        find.text('Până alegi, datele de sănătate nu se sincronizează și statisticile sunt oprite.'),
        findsOneWidget,
      );
      expect(find.text('Vezi'), findsOneWidget);
      final icon = tester.widget<AppIcon>(find.descendant(of: find.byKey(_bannerKey), matching: find.byType(AppIcon)).first);
      expect(icon.icon, same(AppIcons.document));
      final tile = tester.widget<Container>(find.ancestor(of: find.byWidget(icon), matching: find.byType(Container)).first);
      expect((tile.decoration! as BoxDecoration).color, AppColors.volt);
      // Locul: imediat sub zilele săptămânii (12 px), deasupra cardului antrenamentului.
      final banner = tester.getRect(find.byKey(_bannerKey));
      final week = tester.getRect(find.bySemanticsLabel('Săptămâna aceasta'));
      expect(banner.top - week.bottom, moreOrLessEquals(12, epsilon: 0.5));
      expect(banner.bottom, lessThan(tester.getRect(find.text('Începe antrenamentul')).top));
      semantics.dispose();
    });

    testWidgets('tot cardul e un buton care duce în Acordurile tale', (tester) async {
      final semantics = tester.ensureSemantics();
      final container = await pumpToday(tester, outdated: {ConsentKind.healthData});
      final node = tester.getSemantics(find.bySemanticsLabel(RegExp('^Am schimbat textul unui acord')));
      expect(node.flagsCollection.isButton, isTrue);
      expect(
        node.label,
        allOf(contains('Am schimbat textul unui acord'), contains('Până alegi, datele de sănătate nu se sincronizează.'), contains('Vezi')),
      );
      await tapVisible(tester, find.text('Până alegi, datele de sănătate nu se sincronizează.'));
      expect(currentPath(container), AppRoutes.profileConsents);
      expect(find.byType(ConsentsScreen), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('fără acorduri cu text nou: fără banner', (tester) async {
      await pumpToday(tester, outdated: const {});
      expect(find.byType(ConsentRenewalBanner), findsNothing);
    });

    testWidgets('recunoașterea cu text nou se cere la Scanare: nu apare pe Azi', (tester) async {
      await pumpToday(tester, outdated: {ConsentKind.equipmentRecognition});
      expect(find.byType(ConsentRenewalBanner), findsNothing);
    });

    for (final (name, scale, size) in [
      ('390 · text 1×', 1.0, designScreen),
      ('390 · text 1,3×', 1.3, designScreen),
      ('320 · text 1,3×', 1.3, smallScreen),
    ]) {
      for (final locale in AppLocales.supported) {
        testWidgets('titlul și textul nu se taie; zonele de 48 · $name · ${locale.languageCode}', (tester) async {
          await pumpToday(
            tester,
            outdated: {ConsentKind.healthData, ConsentKind.analytics, ConsentKind.marketing},
            size: size,
            textScale: scale,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
          final paragraphs = tester.renderObjectList<RenderParagraph>(
            find.descendant(of: find.byKey(_bannerKey), matching: find.byType(RichText)),
          );
          for (final p in paragraphs) {
            expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
            expect(p.maxLines, isNull, reason: 'trece pe mai multe rânduri');
          }
          checkScreenTargets<TodayScreen>(tester);
        });
      }
    }
  });

  group('Acordurile tale cu text nou', () {
    testWidgets('grupul „Au text nou” sus, apoi „Celelalte”: Termenii cu bifă și comutatoarele rămase', (tester) async {
      await pumpConsents(tester);
      expect(find.text('AU TEXT NOU · ALEGE DIN NOU'), findsOneWidget);
      expect(find.text('TEXT NOU'), findsNWidgets(2));
      final health = tester.getRect(find.byKey(_health));
      final analytics = tester.getRect(find.byKey(_analytics));
      expect(analytics.top, greaterThan(health.bottom), reason: 'sănătatea, apoi statisticile');
      expect(inCard(_health, 'Până alegi, aceste date rămân doar pe telefon.'), findsOneWidget);
      expect(inCard(_analytics, 'Până alegi, statisticile sunt oprite.'), findsOneWidget);
      expect(inCard(_health, 'Citește textul nou'), findsOneWidget);

      final others = find.byKey(const Key('consents-others'), skipOffstage: false);
      await tester.ensureVisible(others);
      await tester.pumpAndSettle();
      expect(find.text('CELELALTE'), findsOneWidget);
      expect(find.descendant(of: others, matching: find.text('Termeni și confidențialitate')), findsOneWidget);
      expect(
        find.descendant(of: others, matching: find.text('Obligatoriu. Acceptat la crearea contului; îl retragi doar ștergând contul.')),
        findsOneWidget,
      );
      final switches = tester.widgetList<ToggleSwitch>(find.descendant(of: others, matching: find.byType(ToggleSwitch)));
      expect(switches.map((s) => s.semanticLabel), ['Noutăți prin notificări', 'Recunoaștere aparate în cloud']);
      expect(switches.map((s) => s.value), [false, true]);
      // Fără ecranul vechi: nici cardul negru, nici „Opționale”.
      expect(find.text('OPȚIONALE'), findsNothing);
    });

    testWidgets('niciun răspuns ales la început; „Salvează” devine activ la prima alegere', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpConsents(tester);
      final accept = inCard(_health, 'Accept');
      final decline = inCard(_health, 'Nu accept');
      expect(selected(tester, accept), isFalse);
      expect(selected(tester, decline), isFalse);
      Future<VoidCallback?> save() async {
        await tester.scrollUntilVisible(
          find.text('Salvează acordurile'),
          300,
          scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
        );
        return tester.widget<PrimaryButton>(find.ancestor(of: find.text('Salvează acordurile'), matching: find.byType(PrimaryButton))).onPressed;
      }

      expect(await save(), isNull);
      await tester.drag(find.byType(ConsentsScreen), const Offset(0, 2000));
      await tester.pumpAndSettle();

      await tapVisible(tester, accept);
      expect(selected(tester, accept), isTrue);
      expect(selected(tester, decline), isFalse);
      expect(inCard(_health, 'Vei accepta textul nou.'), findsOneWidget);
      expect(await save(), isNotNull);
      await tester.drag(find.byType(ConsentsScreen), const Offset(0, 2000));
      await tester.pumpAndSettle();

      await tapVisible(tester, decline);
      expect(selected(tester, accept), isFalse);
      expect(selected(tester, decline), isTrue);
      expect(inCard(_health, 'Rămâne oprit.'), findsOneWidget);
      expect(
        find.text('La „Nu accept”, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('salvarea scrie fiecare răspuns cu versiunea textului; înapoi pe Azi, bannerul dispare', (tester) async {
      final container = await pumpConsents(tester);
      await tapVisible(tester, inCard(_health, 'Accept'));
      await tapVisible(tester, inCard(_analytics, 'Nu accept'));
      // Cardurile rămân în grup până la salvare.
      expect(find.text('TEXT NOU'), findsNWidgets(2));
      await tapVisible(tester, find.text('Salvează acordurile'));
      expect(account.recorded.single, {ConsentKind.healthData: true, ConsentKind.analytics: false});
      final versions = {for (final d in account.recordedDocuments.single) d.kind: d.version};
      expect(versions[ConsentKind.healthData], 'test-1');
      expect(versions[ConsentKind.analytics], 'test-1');
      expect(currentPath(container), AppRoutes.today);
      expect(find.byType(ConsentRenewalBanner), findsNothing);
    });

    testWidgets('doar un comutator din „Celelalte”: se scrie el; acordurile cu text nou rămân', (tester) async {
      await pumpConsents(tester);
      await tapVisible(tester, find.bySemanticsLabel('Noutăți prin notificări'));
      await tapVisible(tester, find.text('Salvează acordurile'));
      expect(account.recorded.single, {ConsentKind.marketing: true});
      expect(find.text('Am schimbat textul a 2 acorduri'), findsOneWidget);
    });

    testWidgets('„Citește textul nou”: foaia doar pentru citit, cu „Închide”; cardul rămâne cum era', (tester) async {
      await pumpConsents(tester);
      Finder inSheet(Finder f) => find.descendant(of: find.byType(AppBottomSheet), matching: f);
      await tapVisible(tester, inCard(_analytics, 'Citește textul nou'));
      expect(find.byType(AppBottomSheet), findsOneWidget);
      expect(find.text('Am schimbat textul acestui acord. Până alegi din nou, statisticile sunt oprite.'), findsOneWidget);
      // Fără „Accept” / „Nu accept”: alegerea se face doar pe card.
      expect(inSheet(find.text('Accept')), findsNothing);
      expect(inSheet(find.text('Nu accept')), findsNothing);
      expect(inSheet(find.byType(PrimaryButton)), findsNothing);
      final close = inSheet(find.widgetWithText(SecondaryButton, 'Închide'));
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(inCard(_analytics, 'Până alegi, statisticile sunt oprite.'), findsOneWidget);
      expect(account.recorded, isEmpty);

      // Ce era ales pe card rămâne ales după citire.
      await tapVisible(tester, inCard(_health, 'Accept'));
      expect(inCard(_health, 'Vei accepta textul nou.'), findsOneWidget);
      await tapVisible(tester, inCard(_health, 'Citește textul nou'));
      await tester.tap(find.bySemanticsLabel('Închide').first);
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsNothing);
      expect(inCard(_health, 'Vei accepta textul nou.'), findsOneWidget);
      expect(account.recorded, isEmpty);
    });

    testWidgets('foaia de citit: „Închide” cu zona de 48, fără nimic tăiat · 320 cu text 1,3×', (tester) async {
      await pumpConsents(tester, size: smallScreen, textScale: 1.3);
      await tapVisible(tester, inCard(_health, 'Citește textul nou'));
      expect(tester.takeException(), isNull);
      final close = find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(SecondaryButton));
      expect(tester.getSize(close).height, greaterThanOrEqualTo(48));
      expect(find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(Scrollable)), findsWidgets);
    });

    testWidgets('cititorul de ecran: grupul cardului, starea ca regiune live', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpConsents(tester);
      expect(find.bySemanticsLabel('Datele de sănătate în cont, text nou'), findsOneWidget);
      final status = tester.getSemantics(inCard(_health, 'Până alegi, aceste date rămân doar pe telefon.'));
      expect(status.flagsCollection.isLiveRegion, isTrue);
      semantics.dispose();
    });

    testWidgets('fără acorduri cu text nou, ecranul e cel de până acum', (tester) async {
      account
        ..consents = const ConsentState({ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.analytics: true})
        ..emitUser(_user);
      await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.profile, accountRepository: account);
      await tapVisible(tester, find.bySemanticsLabel(RegExp('^Acorduri')));
      expect(find.byType(ConsentsScreen), findsOneWidget);
      expect(find.text('AU TEXT NOU · ALEGE DIN NOU'), findsNothing);
      expect(find.text('OPȚIONALE', skipOffstage: false), findsOneWidget);
    });

    for (final (name, scale, size) in [
      ('390 · text 1×', 1.0, designScreen),
      ('390 · text 1,3×', 1.3, designScreen),
      ('320 · text 1,3×', 1.3, smallScreen),
    ]) {
      for (final locale in AppLocales.supported) {
        testWidgets('încape și are zonele de 48 · $name · ${locale.languageCode}', (tester) async {
          await pumpConsents(tester, size: size, textScale: scale, locale: locale);
          expect(tester.takeException(), isNull);
          final list = tester.state<ScrollableState>(
            find.descendant(of: find.byType(ConsentsScreen), matching: find.byType(Scrollable)).first,
          );
          while (true) {
            checkScreenTargets<ConsentsScreen>(tester);
            if (list.position.pixels >= list.position.maxScrollExtent) break;
            list.position.jumpTo((list.position.pixels + 200).clamp(0, list.position.maxScrollExtent));
            await tester.pump();
          }
          // Butoanele egale nu se taie nici la 320 cu text mărit.
          list.position.jumpTo(0);
          await tester.pumpAndSettle();
          final l10n = lookupAppLocalizations(locale);
          await tapVisible(tester, find.descendant(of: find.byKey(_analytics), matching: find.text(l10n.consentRenewalDecline)));
          final label = tester.renderObject<RenderParagraph>(
            find.descendant(of: find.byKey(_analytics), matching: find.text(l10n.consentRenewalDecline)),
          );
          expect(label.didExceedMaxLines, isFalse);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
