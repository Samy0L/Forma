import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/account_providers.dart';
import 'package:forma/features/telemetry/domain/telemetry_setup.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';

const _user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

ConsentState _consents({required bool analytics}) => ConsentState({
  ConsentKind.terms: true,
  ConsentKind.privacy: true,
  ConsentKind.healthData: false,
  ConsentKind.analytics: analytics,
});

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
    bool withServer = true,
  }) async {
    final t = telemetry ?? TestTelemetry();
    account.consents = _consents(analytics: analytics);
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
