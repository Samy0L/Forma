import 'telemetry_setup.dart';

/// Ce are voie să pornească acum.
class TelemetryDecision {
  const TelemetryDecision({required this.analytics, required this.crashReports});

  static const TelemetryDecision off = TelemetryDecision(analytics: false, crashReports: false);

  final bool analytics;
  final bool crashReports;

  bool get any => analytics || crashReports;

  @override
  bool operator ==(Object other) =>
      other is TelemetryDecision && other.analytics == analytics && other.crashReports == crashReports;

  @override
  int get hashCode => Object.hash(analytics, crashReports);

  @override
  String toString() => 'TelemetryDecision(analytics: $analytics, crashReports: $crashReports)';
}

/// Poarta telemetriei: nimic nu pornește fără acordul „Statistici anonime”.
///
/// Toate condițiile trebuie îndeplinite:
/// - serviciul are cheile lui, din UE ([TelemetrySetup]);
/// - build de release (în debug doar cu `FORMA_TELEMETRY_IN_DEBUG=true`);
/// - un cont conectat;
/// - acordul `analytics` al contului, confirmat de server în rularea aceasta. Un acord necunoscut
///   (fără internet, eroare) înseamnă „nu”;
/// - telemetria nu a fost oprită mai devreme în aceeași rulare: după o oprire, id-urile se
///   resetează, iar SDK-ul nativ Sentry ține id-ul vechi în memorie până la închiderea aplicației.
abstract final class TelemetryGate {
  static TelemetryDecision decide({
    required TelemetrySetup setup,
    required bool isDebugBuild,
    required String? userId,
    required bool? analyticsConsent,
    required bool stoppedThisRun,
  }) {
    if (isDebugBuild && !setup.allowInDebug) return TelemetryDecision.off;
    if (userId == null || analyticsConsent != true || stoppedThisRun) return TelemetryDecision.off;
    return TelemetryDecision(analytics: setup.posthog != null, crashReports: setup.sentry != null);
  }
}
