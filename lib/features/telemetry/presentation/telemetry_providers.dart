import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_provider.dart';
import '../../account/domain/account_models.dart';
import '../../account/domain/pending_confirmation.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/pending_confirmation.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../data/telemetry_clients.dart';
import '../data/telemetry_service.dart';
import '../domain/telemetry_event.dart';
import '../domain/telemetry_gate.dart';
import '../domain/telemetry_setup.dart';

/// Cheile PostHog și Sentry din `env/<mediu>.json` (`main.dart` le citește). Implicit: niciuna.
final telemetrySetupProvider = Provider<TelemetrySetup>((ref) => const TelemetrySetup());

/// Build de debug: telemetria e oprită, decât cu `FORMA_TELEMETRY_IN_DEBUG=true`.
final telemetryDebugBuildProvider = Provider<bool>((ref) => kDebugMode);

/// Clienții reali vin din `main.dart`; implicit (teste) nu pleacă nimic în rețea.
final analyticsClientProvider = Provider<AnalyticsClient>((ref) => RecordingAnalyticsClient());
final crashReporterProvider = Provider<CrashReporter>((ref) => RecordingCrashReporter());
final telemetryFilesProvider = Provider<TelemetryFiles>((ref) => RecordingTelemetryFiles());
final telemetryMemoryStoreProvider = Provider<TelemetryMemoryStore>((ref) => InMemoryTelemetryMemoryStore());

final telemetryServiceProvider = Provider<TelemetryService>((ref) {
  final setup = ref.watch(telemetrySetupProvider);
  return TelemetryService(
    setup: setup,
    analytics: ref.watch(analyticsClientProvider),
    crashes: ref.watch(crashReporterProvider),
    files: ref.watch(telemetryFilesProvider),
    memory: ref.watch(telemetryMemoryStoreProvider),
    environment: setup.environment,
  );
});

/// Decizia porții, din cont și din acordul „Statistici anonime” citit de pe server. Un „da” dat
/// pentru un text vechi oprește statisticile până la un răspuns nou.
final telemetryDecisionProvider = Provider<TelemetryDecision>((ref) {
  final userId = ref.watch(accountUserProvider.select((user) => user.value?.id));
  final consent = ref.watch(accountConsentsProvider.select((c) => c.value?.isGranted(ConsentKind.analytics)));
  return TelemetryGate.decide(
    setup: ref.watch(telemetrySetupProvider),
    isDebugBuild: ref.watch(telemetryDebugBuildProvider),
    userId: userId,
    analyticsConsent: consent,
    stoppedThisRun: ref.watch(telemetryServiceProvider).stoppedThisRun,
  );
});

/// Urmărit de aplicație (`FormaApp`): aplică fiecare decizie nouă. La prima pornire a statisticilor
/// din rularea curentă trimite `app_opened`.
final telemetryRunnerProvider = Provider<void>((ref) {
  final service = ref.watch(telemetryServiceProvider);
  var appOpenedSent = false;
  ref.listen<TelemetryDecision>(telemetryDecisionProvider, (_, decision) {
    unawaited(
      service.apply(decision).then((started) {
        if (started && !appOpenedSent) {
          appOpenedSent = true;
          ref.read(telemetryProvider).track(TelemetryEvent.appOpened(hasPlan: ref.read(savedPlanProvider) != null));
        }
      }, onError: (Object _) {}),
    );
  }, fireImmediately: true);
  // Contul creat pe acest telefon tocmai a fost confirmat. Renunțarea la un cont expirat
  // („Creează contul din nou”) încheie și ea așteptarea, dar fără un cont confirmat: nu contează.
  ref.listen<PendingConfirmation?>(pendingConfirmationProvider, (previous, next) {
    final confirmed = ref.read(accountUserProvider).value?.emailConfirmed ?? false;
    if (previous != null && next == null && confirmed) {
      ref.read(telemetryProvider).trackWhenOn(TelemetryEvent.accountCreated());
    }
  });
});

/// Ce folosesc ecranele: `ref.read(telemetryProvider).track(TelemetryEvent.…)`. Nu face nimic
/// dacă statisticile sunt oprite.
final telemetryProvider = Provider<Telemetry>(
  (ref) => Telemetry(ref.watch(telemetryServiceProvider), () => ref.read(localeProvider).languageCode),
);

class Telemetry {
  Telemetry(this._service, this._language);

  final TelemetryService _service;
  final String Function() _language;

  void track(TelemetryEvent event) => _service.track(event, language: _languageKey());

  /// Pentru evenimentele de dinaintea pornirii statisticilor ([TelemetryService.trackWhenOn]).
  void trackWhenOn(TelemetryEvent event) => _service.trackWhenOn(event, language: _languageKey());

  String _languageKey() => _language() == 'en' ? 'en' : 'ro';
}
