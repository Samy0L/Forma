import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/approximate_location.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_locality_atlas.dart';
import '../../support/touch_targets.dart';

Finder inSheet(Finder finder) => find.descendant(of: find.byType(LocalitySearchSheet), matching: finder);

/// ContNou › Localitate: foaia de căutare, deschisă.
Future<void> openSheet(
  WidgetTester tester,
  TestServices services, {
  Size size = designScreen,
  double textScale = 1,
  Locale locale = AppLocales.ro,
  FakeLocalityAtlas? atlas,
}) async {
  await pumpForma(
    tester,
    route: AppRoutes.accountSignUp,
    accountRepository: FakeAccountRepository(),
    services: services,
    size: size,
    textScale: textScale,
    locale: locale,
    localityAtlas: atlas,
  );
  await tapVisible(tester, find.text(locale == AppLocales.ro ? 'Caută, ex. Cluj-Napoca' : 'Search, e.g. Cluj-Napoca'));
}

void main() {
  testWidgets('primul rând: locația aproximativă, cu explicația înaintea permisiunii', (tester) async {
    final services = TestServices();
    final atlas = FakeLocalityAtlas();
    await openSheet(tester, services, atlas: atlas);
    expect(inSheet(find.text('Folosește locația aproximativă')), findsOneWidget);
    expect(inSheet(find.text('Găsim localitățile din apropiere, pe telefon')), findsOneWidget);
    expect(inSheet(find.text('Scrie cel puțin 2 litere.')), findsOneWidget);
    expect(atlas.loads, 0, reason: 'fișierul se încarcă doar când e folosit');

    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.textContaining('folosim o dată locația aproximativă a telefonului')), findsOneWidget);
    expect(inSheet(find.textContaining('Coordonatele nu pleacă de pe telefon')), findsOneWidget);
    expect(services.location.requests, 0, reason: 'întâi explicația, apoi dialogul sistemului');

    await tester.tap(inSheet(find.text('Continuă')));
    await tester.pumpAndSettle();
    expect(services.location.requests, 1);
    expect(inSheet(find.text('LÂNGĂ TINE')), findsOneWidget);
    expect(inSheet(find.text('Cluj-Napoca')), findsOneWidget);
    expect(inSheet(find.text('Florești')), findsOneWidget);
    expect(inSheet(find.text('Turda')), findsNothing, reason: 'doar cele mai apropiate 5');

    await tester.tap(inSheet(find.text('Cluj-Napoca')));
    await tester.pumpAndSettle();
    expect(find.byType(LocalitySearchSheet), findsNothing);
    expect(find.text('Cluj-Napoca · Cluj'), findsOneWidget, reason: 'localitatea aleasă apare în formular');
  });

  testWidgets('„Nu acum” închide explicația fără să ceară permisiunea', (tester) async {
    final services = TestServices();
    await openSheet(tester, services);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Nu acum')));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Folosește locația aproximativă')), findsOneWidget);
    expect(services.location.requests, 0);
  });

  testWidgets('cu permisiunea dată deja, localitățile apar direct', (tester) async {
    final services = TestServices()..location.status = LocationAccess.granted;
    await openSheet(tester, services);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.textContaining('Coordonatele nu pleacă')), findsNothing);
    expect(inSheet(find.text('LÂNGĂ TINE')), findsOneWidget);
    expect(services.location.requests, 0);
  });

  testWidgets('permisiunea refuzată: mesajul, iar căutarea după nume merge', (tester) async {
    final services = TestServices()..location.afterRequest = LocationAccess.askable;
    await openSheet(tester, services);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Continuă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Fără acces la locație. Caută localitatea după nume.')), findsOneWidget);
    expect(inSheet(find.text('Folosește locația aproximativă')), findsOneWidget, reason: 'se poate încerca din nou');

    await tester.enterText(inSheet(find.byType(EditableText)), 'cluj');
    await tester.pump(LocalitySearchSheet.debounce);
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Cluj-Napoca')), findsOneWidget);
    expect(
      inSheet(find.text('Folosește locația aproximativă')),
      findsNothing,
      reason: 'rezultatele căutării iau locul',
    );
  });

  testWidgets('locația oprită din Setări: mesajul și „Deschide Setările”', (tester) async {
    final services = TestServices()..location.status = LocationAccess.blocked;
    await openSheet(tester, services);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.textContaining('Locația e oprită pentru Forma')), findsOneWidget);
    expect(services.location.requests, 0);
    await tester.tap(inSheet(find.text('Deschide Setările')));
    await tester.pumpAndSettle();
    expect(services.location.settingsOpened, 1);
  });

  testWidgets('fără poziție sau cu localizarea oprită: mesajul potrivit', (tester) async {
    final services = TestServices()
      ..location.status = LocationAccess.granted
      ..location.position = null;
    await openSheet(tester, services);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('Nu am putut afla locația. Încearcă din nou sau caută după nume.')), findsOneWidget);

    services.location.failure = ZoneLookupFailure.serviceOff;
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(inSheet(find.textContaining('Localizarea telefonului e oprită')), findsOneWidget);
  });

  testWidgets('ecran mic, text mărit: explicația și rezultatele încap, zonele de atingere ≥ 44', (tester) async {
    final services = TestServices();
    await openSheet(tester, services, size: const Size(320, 568), textScale: 1.3);
    await tester.tap(inSheet(find.text('Folosește locația aproximativă')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    checkTouchTargets(tester, inSheet(find.byType(Scrollable)).last, {}, within: find.byType(LocalitySearchSheet));
    await tester.scrollUntilVisible(
      inSheet(find.text('Continuă')),
      80,
      scrollable: inSheet(find.byType(Scrollable)).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.text('Continuă')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(inSheet(find.text('LÂNGĂ TINE')), findsOneWidget);
    checkTouchTargets(tester, inSheet(find.byType(Scrollable)).last, {}, within: find.byType(LocalitySearchSheet));
  });

  testWidgets('în engleză', (tester) async {
    final services = TestServices()..location.status = LocationAccess.granted;
    await openSheet(tester, services, locale: AppLocales.en);
    expect(inSheet(find.text('Use approximate location')), findsOneWidget);
    await tester.tap(inSheet(find.text('Use approximate location')));
    await tester.pumpAndSettle();
    expect(inSheet(find.text('NEAR YOU')), findsOneWidget);
  });
}
