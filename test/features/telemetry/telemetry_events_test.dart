import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/pending_confirmation.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/telemetry/domain/telemetry_event.dart';
import 'package:forma/l10n/app_localizations_ro.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

const _user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);
final _ro = AppLocalizationsRo();

ConsentState _consents({required bool analytics}) => ConsentState({
  ConsentKind.terms: true,
  ConsentKind.privacy: true,
  ConsentKind.healthData: false,
  ConsentKind.analytics: analytics,
});

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Evenimentele din aplicație: fiecare pleacă doar cu statisticile pornite și doar cu proprietățile
/// din listă (fără texte, fără date personale).
void main() {
  late FakeAccountRepository account;
  late ProviderContainer container;

  setUp(() {
    account = FakeAccountRepository();
    addTearDown(account.dispose);
  });

  Future<TestTelemetry> start(WidgetTester tester, {bool signedIn = true, bool analytics = true}) async {
    final t = TestTelemetry();
    account.consents = _consents(analytics: analytics);
    if (signedIn) account.emitUser(_user);
    container = await pumpForma(tester, savedPlan: designSavedPlan(), accountRepository: account, telemetry: t);
    await _settle(tester);
    return t;
  }

  testWidgets('tabul Progres → progress_opened (overview), o dată la fiecare intrare', (tester) async {
    final t = await start(tester);
    await tester.tap(find.text(_ro.tabProgress));
    await _settle(tester);
    expect(t.eventNames, ['app_opened', 'progress_opened']);
    expect(t.analytics.events.last.$2, {'section': 'overview', 'app_language': 'ro'});

    await tester.tap(find.text(_ro.tabToday).last);
    await _settle(tester);
    await tester.tap(find.text(_ro.tabProgress));
    await _settle(tester);
    expect(t.eventNames.where((e) => e == 'progress_opened'), hasLength(2));
  });

  testWidgets('fără acord, tabul Progres nu trimite nimic', (tester) async {
    final t = await start(tester, analytics: false);
    await tester.tap(find.text(_ro.tabProgress));
    await _settle(tester);
    expect(t.analytics.events, isEmpty);
  });

  testWidgets('„Sari peste” → session_rescheduled cu acțiunea și tipul sesiunii', (tester) async {
    final t = await start(tester);
    final week = container.read(currentWeekScheduleProvider)!;
    final slot = week.slots.firstWhere(week.canChange);
    expect(await container.read(scheduleChangesProvider.notifier).skip(slot), isTrue);
    await _settle(tester);
    expect(t.eventNames.last, 'session_rescheduled');
    expect(t.analytics.events.last.$2, {
      'action': 'skip',
      'session_kind': slot.session!.kind.name,
      'app_language': 'ro',
    });
  });

  testWidgets('contul creat aici, confirmat → account_created după pornirea statisticilor', (tester) async {
    final t = await start(tester, signedIn: false);
    await container.read(pendingConfirmationProvider.notifier).set('andrei@exemplu.ro');
    await _settle(tester);
    expect(t.analytics.events, isEmpty);

    account.emitUser(_user);
    await _settle(tester);
    expect(container.read(pendingConfirmationProvider), isNull);
    expect(t.eventNames, unorderedEquals(['app_opened', 'account_created']));
    // Fără id, email sau altceva despre cont.
    final created = t.analytics.events.firstWhere((e) => e.$1 == 'account_created');
    expect(created.$2, {'app_language': 'ro'});
  });

  testWidgets('contul expirat, uitat („Creează contul din nou”), apoi alt cont: fără account_created', (tester) async {
    final t = await start(tester, signedIn: false);
    await container.read(pendingConfirmationProvider.notifier).set('andrei@exemplu.ro');
    await container.read(pendingConfirmationProvider.notifier).clear();
    account.emitUser(_user);
    await _settle(tester);
    expect(t.eventNames, ['app_opened']);
  });

  testWidgets('contul confirmat fără acord: account_created nu pleacă', (tester) async {
    final t = await start(tester, signedIn: false, analytics: false);
    await container.read(pendingConfirmationProvider.notifier).set('andrei@exemplu.ro');
    account.emitUser(_user);
    await _settle(tester);
    expect(t.analytics.calls, isEmpty);
    expect(t.analytics.events, isEmpty);
  });

  test('workoutCompletedEvent: doar numere și categorii', () {
    final log = workoutOn(DateTime(2026, 12, 1), [
      exerciseLog(ExerciseId.gobletSquat, weightKg: 12),
      exerciseLog(ExerciseId.dumbbellCurl, weightKg: 10, replacedFrom: ExerciseId.cableCurl, amounts: [10]),
    ]);
    final event = workoutCompletedEvent(log);
    expect(event.name, 'workout_completed');
    expect(event.properties, {
      'session_kind': 'fullBody',
      'duration_bucket': '40_60',
      'exercises_done': 1,
      'exercises_planned': 2,
      'sets_done': 4,
      'replacements_count': 1,
      'warmup': 'done',
    });
    expect(event.properties.keys, {
      'session_kind',
      'duration_bucket',
      'exercises_done',
      'exercises_planned',
      'sets_done',
      'replacements_count',
      'warmup',
    });
    expect(TelemetryEvent.isValid(event.name, {...event.properties, TelemetryEvent.languageKey: 'ro'}), isTrue);
  });
}
