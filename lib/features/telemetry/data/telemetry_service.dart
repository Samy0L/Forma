import 'dart:async';

import '../domain/telemetry_event.dart';
import '../domain/telemetry_gate.dart';
import '../domain/telemetry_setup.dart';
import 'telemetry_clients.dart';

/// Pornește și oprește PostHog și Sentry după decizia porții ([TelemetryGate]).
///
/// - pornit → oprit (acord retras, deconectare, cont șters): SDK-urile se opresc, fișierele lor
///   (id-ul de instalare, cozile) se șterg, iar id-urile se înlocuiesc la următoarea pornire. Până
///   la închiderea aplicației nu mai repornește nimic, chiar dacă acordul e dat din nou;
/// - oprit la pornire, dar pornit data trecută (acord retras de pe alt telefon): fișierele se șterg
///   fără să pornească nimic;
/// - oprit → pornit: dacă id-urile trebuie înlocuite, fișierele se șterg înainte de pornire, iar
///   PostHog primește un id nou înainte de primul eveniment.
///
/// Schimbările se aplică pe rând, în ordinea în care vin.
class TelemetryService {
  TelemetryService({
    required this.setup,
    required this.analytics,
    required this.crashes,
    required this.files,
    required this.memory,
    required this.environment,
  });

  final TelemetrySetup setup;
  final AnalyticsClient analytics;
  final CrashReporter crashes;
  final TelemetryFiles files;
  final TelemetryMemoryStore memory;

  /// `dev` sau `prod`, eticheta din Sentry.
  final String environment;

  TelemetryDecision _current = TelemetryDecision.off;
  bool _stoppedThisRun = false;
  bool _checkedLastRun = false;

  /// Evenimentele care așteaptă pornirea statisticilor (doar în memorie, doar în rularea curentă).
  final List<(TelemetryEvent, String)> _waiting = [];
  Future<void> _queue = Future.value();

  TelemetryDecision get current => _current;

  /// După o oprire, nimic nu mai pornește până la închiderea aplicației.
  bool get stoppedThisRun => _stoppedThisRun;

  /// Aplică decizia porții. Întoarce `true` dacă statisticile tocmai au pornit.
  Future<bool> apply(TelemetryDecision decision) {
    final done = Completer<bool>();
    _queue = _queue.then((_) async {
      try {
        done.complete(await _apply(decision));
      } on Object catch (error, stack) {
        // O problemă a SDK-ului nu oprește aplicația: telemetria rămâne oprită.
        _current = TelemetryDecision.off;
        if (!done.isCompleted) done.completeError(error, stack);
      }
    });
    return done.future;
  }

  /// Trimite un eveniment, doar dacă statisticile sunt pornite și evenimentul e în lista aprobată.
  void track(TelemetryEvent event, {required String language}) {
    if (!_current.analytics) return;
    final properties = {...event.properties, TelemetryEvent.languageKey: language};
    if (!TelemetryEvent.isValid(event.name, properties)) return;
    _queue = _queue.then((_) async {
      if (!_current.analytics) return;
      try {
        await analytics.capture(event.name, properties);
      } on Object {
        // Un eveniment pierdut nu contează.
      }
    });
  }

  /// Ca [track], dar dacă statisticile încă nu au pornit (contul tocmai confirmat, acordul încă se
  /// citește), evenimentul așteaptă în memorie. Pleacă doar dacă statisticile pornesc în rularea
  /// asta; la o oprire se aruncă.
  void trackWhenOn(TelemetryEvent event, {required String language}) {
    if (_current.analytics) return track(event, language: language);
    if (_stoppedThisRun || _waiting.length >= maxWaiting) return;
    _waiting.add((event, language));
  }

  static const int maxWaiting = 5;

  Future<bool> _apply(TelemetryDecision requested) async {
    final next = _stoppedThisRun ? TelemetryDecision.off : requested;
    var saved = await memory.read();

    if (!_checkedLastRun) {
      _checkedLastRun = true;
      if (!next.any && saved.wasOn) {
        await files.wipe();
        saved = saved.copyWith(wasOn: false, resetPending: true);
        await memory.write(saved);
      }
    }

    final stopping = (_current.analytics && !next.analytics) || (_current.crashReports && !next.crashReports);
    if (stopping) {
      if (_current.analytics) await analytics.stop();
      if (_current.crashReports) await crashes.stop();
      _current = TelemetryDecision.off;
      _stoppedThisRun = true;
      _waiting.clear();
      await files.wipe();
      await memory.write(const TelemetryMemory(resetPending: true));
      return false;
    }

    final startAnalytics = next.analytics && !_current.analytics;
    final startCrashes = next.crashReports && !_current.crashReports;
    if (!startAnalytics && !startCrashes) return false;

    final fresh = saved.resetPending;
    if (fresh) await files.wipe();
    if (startCrashes) {
      await crashes.start(setup.sentry!, environment: environment);
    }
    if (startAnalytics) {
      await analytics.start(setup.posthog!, freshIdentity: fresh);
    }
    _current = TelemetryDecision(
      analytics: _current.analytics || startAnalytics,
      crashReports: _current.crashReports || startCrashes,
    );
    await memory.write(const TelemetryMemory(wasOn: true));
    if (startAnalytics) {
      // După `apply` din coadă: capturile se pun la rând după pornire.
      final waiting = [..._waiting];
      _waiting.clear();
      for (final (event, language) in waiting) {
        track(event, language: language);
      }
    }
    return startAnalytics;
  }
}
