import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/account_providers.dart';
import 'package:forma/features/telemetry/domain/telemetry_setup.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';

const _user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

ConsentState _consents({required bool analytics, bool outdated = false}) => ConsentState(
  {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.healthData: false, ConsentKind.analytics: analytics},
  outdated: {if (outdated) ConsentKind.analytics},
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  late FakeAccountRepository account;
  late ProviderContainer container;

  setUp(() {
    account = FakeAccountRepository();
    addTearDown(account.dispose);
  });

  Future<TestTelemetry> start(
    WidgetTester tester, {
    TestTelemetry? telemetry,
    bool signedIn = true,
    bool analytics = true,
    bool outdated = false,
    bool withServer = true,
  }) async {
    final t = telemetry ?? TestTelemetry();
    account.consents = _consents(analytics: analytics, outdated: outdated);
    if (signedIn) account.emitUser(_user);
    container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      accountRepository: withServer ? account : null,
      telemetry: t,
    );
    await _settle(tester);
    return t;
  }

  testWidgets('cont + „Statistici anonime” + chei din UE → pornesc amândouă și pleacă app_opened', (tester) async {
    final t = await start(tester);
    expect(t.analytics.calls, ['start']);
    expect(t.crashes.calls, ['start(dev)']);
    expect(t.eventNames, ['app_opened']);
    expect(t.analytics.events.single.$2, {'has_plan': true, 'app_language': 'ro'});
  });

  testWidgets('fără bifa „Statistici anonime” nu se inițializează nimic', (tester) async {
    final t = await start(tester, analytics: false);
    expect(t.analytics.calls, isEmpty);
    expect(t.crashes.calls, isEmpty);
    expect(t.analytics.events, isEmpty);
  });

  testWidgets('„da” pentru un text vechi: oprite; bannerul de pe Azi duce la textul nou', (tester) async {
    final t = await start(tester, outdated: true);
    expect(t.analytics.calls, isEmpty);
    expect(t.crashes.calls, isEmpty);
    expect(find.text('Am schimbat textul unui acord'), findsOneWidget);
    expect(find.text('Până alegi, statisticile sunt oprite.'), findsOneWidget);

    await tapVisible(tester, find.text('Am schimbat textul unui acord'));
    // „Citește textul nou”: foaia doar pentru citit; „Accept” se alege pe card, fără să scrie.
    await tapVisible(tester, find.text('Citește textul nou'));
    expect(
      find.text('Am schimbat textul acestui acord. Până alegi din nou, statisticile sunt oprite.'),
      findsOneWidget,
    );
    await tester.tap(find.descendant(of: find.byType(AppBottomSheet), matching: find.text('Închide')));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomSheet), findsNothing);
    await tapVisible(tester, find.text('Accept'));
    expect(find.text('Vei accepta textul nou.'), findsOneWidget);
    expect(account.recorded, isEmpty);

    await tapVisible(tester, find.text('Salvează acordurile'));
    await _settle(tester);
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.analytics: true});
    expect(t.analytics.calls, ['start']);
    expect(t.eventNames, ['app_opened']);
    expect(find.text('Am schimbat textul unui acord'), findsNothing);
  });

  testWidgets('„Nu accept” la textul nou: refuzul se scrie, statisticile rămân oprite', (tester) async {
    final t = await start(tester, outdated: true);
    await tapVisible(tester, find.text('Am schimbat textul unui acord'));
    await tapVisible(tester, find.text('Nu accept'));
    expect(find.text('Rămâne oprit.'), findsOneWidget);
    await tapVisible(tester, find.text('Salvează acordurile'));
    await _settle(tester);
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.analytics: false});
    expect(t.analytics.calls, isEmpty);
    expect(find.text('Am schimbat textul unui acord'), findsNothing);
  });

  testWidgets('răspunsul nu se poate scrie: eroarea pe ecran, alegerea și bannerul rămân', (tester) async {
    final t = await start(tester, outdated: true);
    await tapVisible(tester, find.text('Am schimbat textul unui acord'));
    await tapVisible(tester, find.text('Accept'));
    account.failNext = AccountFailure.network;
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded, isEmpty);
    expect(find.text('Salvează acordurile'), findsOneWidget, reason: 'ecranul rămâne deschis');
    expect(find.text('Nu ne putem conecta. Verifică internetul și încearcă din nou.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Vei accepta textul nou.'),
      -200,
      scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('Vei accepta textul nou.'), findsOneWidget, reason: 'alegerea rămâne');
    expect(t.analytics.calls, isEmpty);
  });

  testWidgets('statisticile și noutățile cu text nou: un singur banner; acceptate pe rând', (tester) async {
    account.consents = ConsentState(
      {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.analytics: true, ConsentKind.marketing: true},
      outdated: {ConsentKind.analytics, ConsentKind.marketing},
    );
    account.emitUser(_user);
    await pumpForma(tester, savedPlan: designSavedPlan(), accountRepository: account, telemetry: TestTelemetry());
    await _settle(tester);
    expect(find.text('Am schimbat textul a 2 acorduri'), findsOneWidget);
    expect(find.text('Până alegi, statisticile sunt oprite și nu primești noutăți.'), findsOneWidget);
    await tapVisible(tester, find.text('Am schimbat textul a 2 acorduri'));
    expect(find.byKey(const Key('consents-renewal-analytics')), findsOneWidget);
    expect(find.byKey(const Key('consents-renewal-marketing')), findsOneWidget);
    await tapVisible(
      tester,
      find.descendant(of: find.byKey(const Key('consents-renewal-marketing')), matching: find.text('Accept')),
    );
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.marketing: true}, reason: 'statisticile, fără răspuns, nu se scriu');
    expect(find.text('Am schimbat textul unui acord'), findsOneWidget);
    expect(find.text('Până alegi, statisticile sunt oprite.'), findsOneWidget);
  });

  testWidgets('fără cont sau fără server nu se inițializează nimic, chiar cu chei', (tester) async {
    final noAccount = await start(tester, signedIn: false);
    expect(noAccount.analytics.calls, isEmpty);
    expect(noAccount.crashes.calls, isEmpty);
  });

  testWidgets('fără server (aplicația doar pe telefon) nu se inițializează nimic', (tester) async {
    final t = await start(tester, withServer: false);
    expect(t.analytics.calls, isEmpty);
    expect(t.crashes.calls, isEmpty);
  });

  testWidgets('fără chei în env: nimic, iar aplicația merge normal', (tester) async {
    final t = await start(tester, telemetry: TestTelemetry(setup: const TelemetrySetup()));
    expect(t.analytics.calls, isEmpty);
    expect(t.crashes.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('build de debug: nimic, decât cu FORMA_TELEMETRY_IN_DEBUG=true', (tester) async {
    final t = await start(tester, telemetry: TestTelemetry(debugBuild: true));
    expect(t.analytics.calls, isEmpty);
  });

  testWidgets('retragerea acordului oprește tot, șterge id-urile și nu mai repornește în rularea asta', (tester) async {
    final t = await start(tester);
    account.consents = _consents(analytics: false);
    container.invalidate(accountConsentsProvider);
    await _settle(tester);
    expect(t.analytics.calls, ['start', 'stop']);
    expect(t.crashes.calls, ['start(dev)', 'stop']);
    expect(t.files.wipes, 1);
    expect(t.memory.memory.resetPending, isTrue);

    account.consents = _consents(analytics: true);
    container.invalidate(accountConsentsProvider);
    await _settle(tester);
    expect(t.analytics.calls, ['start', 'stop']);
  });

  testWidgets('deconectarea oprește tot și șterge id-urile', (tester) async {
    final t = await start(tester);
    account.emitUser(null);
    await _settle(tester);
    expect(t.analytics.calls, ['start', 'stop']);
    expect(t.crashes.calls, ['start(dev)', 'stop']);
    expect(t.files.wipes, 1);
  });
}
