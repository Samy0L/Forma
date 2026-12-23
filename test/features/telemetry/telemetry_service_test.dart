import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/telemetry/data/posthog_analytics_client.dart';
import 'package:forma/features/telemetry/data/sentry_privacy.dart';
import 'package:forma/features/telemetry/data/telemetry_clients.dart';
import 'package:forma/features/telemetry/data/telemetry_service.dart';
import 'package:forma/features/telemetry/domain/telemetry_event.dart';
import 'package:forma/features/telemetry/domain/telemetry_gate.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/app_harness.dart';

const _on = TelemetryDecision(analytics: true, crashReports: true);

class _Rig {
  _Rig([TelemetryMemory memory = const TelemetryMemory()]) : store = InMemoryTelemetryMemoryStore(memory) {
    service = TelemetryService(
      setup: TestTelemetry.validTelemetrySetup,
      analytics: analytics,
      crashes: crashes,
      files: files,
      memory: store,
      environment: 'dev',
    );
  }

  final analytics = RecordingAnalyticsClient();
  final crashes = RecordingCrashReporter();
  final files = RecordingTelemetryFiles();
  final InMemoryTelemetryMemoryStore store;
  late final TelemetryService service;
}

void main() {
  group('TelemetryService', () {
    test('oprit: nu pornește nimic și nu trimite nimic', () async {
      final r = _Rig();
      expect(await r.service.apply(TelemetryDecision.off), isFalse);
      r.service.track(TelemetryEvent.accountCreated(), language: 'ro');
      await r.service.apply(TelemetryDecision.off);
      expect(r.analytics.calls, isEmpty);
      expect(r.crashes.calls, isEmpty);
      expect(r.analytics.events, isEmpty);
    });

    test('pornit: amândouă pornesc, evenimentele pleacă cu limba, memoria ține minte', () async {
      final r = _Rig();
      expect(await r.service.apply(_on), isTrue);
      r.service.track(TelemetryEvent.appOpened(hasPlan: true), language: 'en');
      await r.service.apply(_on);
      expect(r.analytics.calls, ['start']);
      expect(r.crashes.calls, ['start(dev)']);
      expect(r.analytics.events.single.$1, 'app_opened');
      expect(r.analytics.events.single.$2, {'has_plan': true, 'app_language': 'en'});
      expect(r.store.memory.wasOn, isTrue);
      expect(r.files.wipes, 0);
    });

    test('trackWhenOn: așteaptă în memorie și pleacă după pornire', () async {
      final r = _Rig();
      r.service.trackWhenOn(TelemetryEvent.accountCreated(), language: 'ro');
      expect(r.analytics.events, isEmpty);
      await r.service.apply(_on);
      await r.service.apply(_on);
      expect(r.analytics.events.map((e) => e.$1), ['account_created']);
    });

    test('trackWhenOn: aruncat la oprire, cel mult câteva în așteptare', () async {
      final r = _Rig();
      for (var i = 0; i < TelemetryService.maxWaiting + 3; i++) {
        r.service.trackWhenOn(TelemetryEvent.dataExported(), language: 'ro');
      }
      await r.service.apply(_on);
      await r.service.apply(_on);
      expect(r.analytics.events, hasLength(TelemetryService.maxWaiting));

      await r.service.apply(TelemetryDecision.off);
      r.service.trackWhenOn(TelemetryEvent.accountCreated(), language: 'ro');
      await r.service.apply(_on);
      expect(r.analytics.events, hasLength(TelemetryService.maxWaiting));
    });

    test('trackWhenOn fără pornire în rularea asta: nu pleacă nimic', () async {
      final r = _Rig();
      r.service.trackWhenOn(TelemetryEvent.accountCreated(), language: 'ro');
      await r.service.apply(TelemetryDecision.off);
      expect(r.analytics.calls, isEmpty);
      expect(r.analytics.events, isEmpty);
    });

    test('retragerea: se opresc, fișierele se șterg, id-uri noi data viitoare, nimic până la repornire', () async {
      final r = _Rig();
      await r.service.apply(_on);
      await r.service.apply(TelemetryDecision.off);
      expect(r.analytics.calls, ['start', 'stop']);
      expect(r.crashes.calls, ['start(dev)', 'stop']);
      expect(r.files.wipes, 1);
      expect(r.store.memory.resetPending, isTrue);
      expect(r.store.memory.wasOn, isFalse);
      expect(r.service.stoppedThisRun, isTrue);

      // Acordul dat din nou în aceeași rulare: nimic până la următoarea pornire.
      expect(await r.service.apply(_on), isFalse);
      r.service.track(TelemetryEvent.accountCreated(), language: 'ro');
      await r.service.apply(_on);
      expect(r.analytics.calls, ['start', 'stop']);
      expect(r.analytics.events, isEmpty);
    });

    test('pornirea de după o retragere: fișierele se șterg înainte, PostHog primește id nou', () async {
      final r = _Rig(const TelemetryMemory(resetPending: true));
      await r.service.apply(_on);
      expect(r.files.wipes, 1);
      expect(r.analytics.calls, ['start(fresh)']);
      expect(r.store.memory.resetPending, isFalse);
      expect(r.store.memory.wasOn, isTrue);
    });

    test('pornit data trecută, oprit acum (acord retras pe alt telefon): id-urile se șterg fără rețea', () async {
      final r = _Rig(const TelemetryMemory(wasOn: true));
      await r.service.apply(TelemetryDecision.off);
      expect(r.files.wipes, 1);
      expect(r.analytics.calls, isEmpty);
      expect(r.store.memory.resetPending, isTrue);
    });

    test('un eveniment din afara listei sau cu o valoare nepermisă nu pleacă', () async {
      final r = _Rig();
      await r.service.apply(_on);
      r.service.track(TelemetryEvent.appOpened(hasPlan: true), language: 'de');
      await r.service.apply(_on);
      expect(r.analytics.events, isEmpty);
    });

    test('o eroare a SDK-ului lasă telemetria oprită, fără să oprească aplicația', () async {
      final r = _Rig();
      final failing = TelemetryService(
        setup: TestTelemetry.validTelemetrySetup,
        analytics: _FailingAnalytics(),
        crashes: r.crashes,
        files: r.files,
        memory: r.store,
        environment: 'dev',
      );
      await expectLater(failing.apply(_on), throwsStateError);
      expect(failing.current, TelemetryDecision.off);
      failing.track(TelemetryEvent.accountCreated(), language: 'ro');
    });
  });

  group('PostHog: filtrul de dinainte de trimitere', () {
    test('evenimentele SDK-ului se aruncă; ale noastre pleacă fără proprietățile care identifică telefonul', () {
      expect(PostHogAnalyticsClient.onlyApproved(PostHogEvent(event: r'$screen', properties: {})), isNull);
      expect(PostHogAnalyticsClient.onlyApproved(PostHogEvent(event: r'$rageclick')), isNull);
      final event = PostHogAnalyticsClient.onlyApproved(
        PostHogEvent(
          event: 'community_opened',
          properties: {
            'has_group': true,
            'app_language': 'ro',
            r'$os': 'Android',
            r'$device_name': 'Telefonul Mariei',
            r'$timezone': 'Europe/Bucharest',
          },
          userProperties: {'email': 'x@y.ro'},
        ),
      )!;
      expect(event.properties!.keys.toSet(), {'has_group', 'app_language', r'$os'});
      expect(event.userProperties, isNull);
    });
  });

  group('Sentry: fără date personale', () {
    test('utilizatorul, numele telefonului, fusul orar și mesajele cu emailuri se scot', () {
      final event = SentryEvent(
        user: SentryUser(id: 'u1', email: 'ion@x.ro', ipAddress: '1.2.3.4'),
        serverName: 'telefonul-lui-ion',
        message: SentryMessage('Nu am găsit contul ion@x.ro'),
        exceptions: [SentryException(type: 'StateError', value: 'user 3f2c8a10-1b2c-4d5e-8f90-123456789abc lipsă')],
        contexts: Contexts(
          device: SentryDevice(name: 'iPhone-ul Mariei', model: 'iPhone15,2', deviceUniqueIdentifier: 'abc'),
          operatingSystem: SentryOperatingSystem(name: 'iOS', version: '19.1'),
          culture: SentryCulture(timezone: 'Europe/Bucharest', locale: 'ro_RO'),
        ),
      );
      final out = SentryPrivacy.beforeSend(event, Hint())!;
      expect(out.user, isNull);
      expect(out.serverName, isNull);
      expect(out.message!.formatted, isNot(contains('ion@x.ro')));
      expect(out.exceptions!.single.value, isNot(contains('3f2c8a10')));
      expect(out.contexts.device!.name, isNull);
      expect(out.contexts.device!.deviceUniqueIdentifier, isNull);
      expect(out.contexts.device!.model, 'iPhone15,2');
      expect(out.contexts.operatingSystem!.version, '19.1');
      expect(out.contexts.culture!.timezone, isNull);
    });

    test('erorile Supabase pleacă doar cu tipul și codul', () {
      const error = PostgrestException(message: 'duplicate key: mesajul „salut Ion”', code: '23505', details: 'x');
      final event = SentryEvent(
        throwable: error,
        exceptions: [SentryException(type: 'PostgrestException', value: error.toString(), throwable: error)],
      );
      final out = SentryPrivacy.beforeSend(event, Hint())!;
      expect(out.exceptions!.single.value, 'PostgrestException code 23505');
      expect(
        SentryPrivacy.serverErrorSummary(const AuthException('Invalid login', statusCode: '400')),
        contains('400'),
      );
    });

    test('breadcrumbs: consola și atingerile dispar; rutele și adresele fără parametri', () {
      expect(SentryPrivacy.breadcrumb(Breadcrumb(category: 'console', message: 'email ion@x.ro')), isNull);
      expect(SentryPrivacy.breadcrumb(Breadcrumb(category: 'ui.click')), isNull);
      final nav = SentryPrivacy.breadcrumb(
        Breadcrumb(category: 'navigation', data: {'from': '/exercise/legPress', 'to': '/today?x=1', 'extra': 'y'}),
      )!;
      expect(nav.data, {'from': '/exercise/:id', 'to': '/today'});
      final http = SentryPrivacy.breadcrumb(
        Breadcrumb.http(
          url: Uri.parse('https://x.supabase.co/rest/v1/profiles?id=eq.5'),
          method: 'GET',
          statusCode: 200,
        ),
      )!;
      expect(http.data!['url'], 'https://x.supabase.co/rest/v1/profiles');
      expect(http.data!.keys.toSet(), {'url', 'method', 'status_code'});
    });
  });
}

class _FailingAnalytics implements AnalyticsClient {
  @override
  Future<void> capture(String event, Map<String, Object> properties) async {}

  @override
  Future<void> start(target, {required bool freshIdentity}) async => throw StateError('SDK');

  @override
  Future<void> stop() async {}
}
