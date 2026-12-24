import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('„da” pentru un text vechi: oprite; bannerul de pe Azi cere din nou acordul', (tester) async {
    final t = await start(tester, outdated: true);
    expect(t.analytics.calls, isEmpty);
    expect(t.crashes.calls, isEmpty);
    expect(find.text('Statisticile anonime sunt oprite'), findsOneWidget);

    await tester.tap(find.text('Statisticile anonime sunt oprite'));
    await tester.pumpAndSettle();
    expect(
      find.text('Am schimbat textul acestui acord. Până alegi din nou, statisticile sunt oprite.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Accept'));
    await _settle(tester);
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.analytics: true});
    expect(t.analytics.calls, ['start']);
    expect(t.eventNames, ['app_opened']);
    expect(find.text('Statisticile anonime sunt oprite'), findsNothing);
  });

  testWidgets('„Nu accept” la textul nou: refuzul se scrie, statisticile rămân oprite', (tester) async {
    final t = await start(tester, outdated: true);
    await tester.tap(find.text('Statisticile anonime sunt oprite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nu accept'));
    await _settle(tester);
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.analytics: false});
    expect(t.analytics.calls, isEmpty);
    expect(find.text('Statisticile anonime sunt oprite'), findsNothing);
  });

  testWidgets('răspunsul nu se poate scrie: eroarea în foaie, bannerul rămâne', (tester) async {
    final t = await start(tester, outdated: true);
    await tester.tap(find.text('Statisticile anonime sunt oprite'));
    await tester.pumpAndSettle();
    account.failNext = AccountFailure.network;
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(account.recorded, isEmpty);
    expect(find.text('Accept'), findsOneWidget, reason: 'foaia rămâne deschisă');
    expect(t.analytics.calls, isEmpty);
  });

  testWidgets('noutățile cu textul schimbat: bannerul lor, alături de cel al statisticilor', (tester) async {
    account.consents = ConsentState(
      {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.analytics: true, ConsentKind.marketing: true},
      outdated: {ConsentKind.analytics, ConsentKind.marketing},
    );
    account.emitUser(_user);
    await pumpForma(tester, savedPlan: designSavedPlan(), accountRepository: account, telemetry: TestTelemetry());
    await _settle(tester);
    expect(find.text('Statisticile anonime sunt oprite'), findsOneWidget);
    expect(find.text('Noutățile prin notificări sunt oprite'), findsOneWidget);
    await tester.tap(find.text('Noutățile prin notificări sunt oprite'));
    await tester.pumpAndSettle();
    expect(find.text('Am schimbat textul acestui acord. Până alegi din nou, nu primești noutăți.'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.marketing: true});
    expect(find.text('Noutățile prin notificări sunt oprite'), findsNothing);
    expect(find.text('Statisticile anonime sunt oprite'), findsOneWidget);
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
