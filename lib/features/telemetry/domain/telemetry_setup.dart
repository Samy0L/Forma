/// Unde trimite aplicația statisticile (PostHog) și rapoartele de erori (Sentry), citit la
/// compilare din `env/<mediu>.json`, lângă serverul Supabase (vezi README).
///
/// Fără chei, telemetria nu pornește, iar aplicația merge normal. Se acceptă doar găzduirea din UE:
/// PostHog Cloud EU (`https://eu.i.posthog.com`) și Sentry cu datele în UE (`*.ingest.de.sentry.io`).
class TelemetrySetup {
  const TelemetrySetup({
    this.posthog,
    this.sentry,
    this.problems = const {},
    this.allowInDebug = false,
    this.environment = 'dev',
  });

  static const String posthogKeyVariable = 'FORMA_POSTHOG_KEY';
  static const String posthogHostVariable = 'FORMA_POSTHOG_HOST';
  static const String sentryDsnVariable = 'FORMA_SENTRY_DSN';

  /// `true` pornește telemetria și într-un build de debug (pentru testul pe telefon).
  static const String inDebugVariable = 'FORMA_TELEMETRY_IN_DEBUG';

  /// `dev` (implicit) sau `prod`: eticheta mediului în Sentry.
  static const String environmentVariable = 'FORMA_ENVIRONMENT';

  static const String euPosthogHost = 'https://eu.i.posthog.com';

  factory TelemetrySetup.fromEnvironment() => TelemetrySetup.parse(
    posthogKey: const String.fromEnvironment(posthogKeyVariable),
    posthogHost: const String.fromEnvironment(posthogHostVariable),
    sentryDsn: const String.fromEnvironment(sentryDsnVariable),
    inDebug: const String.fromEnvironment(inDebugVariable),
    environment: const String.fromEnvironment(environmentVariable),
  );

  /// Verifică valorile. O valoare greșită oprește doar serviciul ei; celălalt merge mai departe.
  factory TelemetrySetup.parse({
    required String posthogKey,
    required String posthogHost,
    required String sentryDsn,
    String inDebug = '',
    String environment = '',
  }) {
    final problems = <TelemetryProblem>{};
    PostHogTarget? posthog;
    final key = posthogKey.trim();
    final host = posthogHost.trim();
    if (key.isEmpty) {
      if (host.isNotEmpty) problems.add(TelemetryProblem.posthogIncomplete);
    } else if (key.startsWith('phx_')) {
      // Cheia personală PostHog dă acces la tot contul: nu are ce căuta în aplicație.
      problems.add(TelemetryProblem.posthogPersonalKey);
    } else if (!RegExp(r'^phc_[A-Za-z0-9]{20,}$').hasMatch(key)) {
      problems.add(TelemetryProblem.posthogInvalidKey);
    } else if (host.isNotEmpty && _normalizeHost(host) != euPosthogHost) {
      problems.add(TelemetryProblem.posthogNotEu);
    } else {
      posthog = PostHogTarget(projectKey: key, host: euPosthogHost);
    }

    SentryTarget? sentry;
    final dsn = sentryDsn.trim();
    if (dsn.isNotEmpty) {
      final problem = sentryDsnProblem(dsn);
      if (problem == null) {
        sentry = SentryTarget(dsn: dsn);
      } else {
        problems.add(problem);
      }
    }
    return TelemetrySetup(
      posthog: posthog,
      sentry: sentry,
      problems: problems,
      allowInDebug: inDebug.trim().toLowerCase() == 'true',
      environment: environment.trim() == 'prod' ? 'prod' : 'dev',
    );
  }

  final PostHogTarget? posthog;
  final SentryTarget? sentry;

  /// Ce s-a refuzat (gol dacă totul e în regulă sau dacă nu s-a dat nimic).
  final Set<TelemetryProblem> problems;
  final bool allowInDebug;
  final String environment;

  bool get isConfigured => posthog != null || sentry != null;

  /// DSN-ul Sentry: `https://<cheie publică>@o<organizație>.ingest.de.sentry.io/<proiect>`.
  /// Refuză regiunea SUA, DSN-urile vechi cu partea secretă (`cheie:secret@`) și orice cale sau
  /// parametru în plus.
  static TelemetryProblem? sentryDsnProblem(String dsn) {
    final uri = Uri.tryParse(dsn);
    if (uri == null || uri.scheme != 'https' || uri.hasQuery || uri.hasFragment || uri.hasPort) {
      return TelemetryProblem.sentryInvalidDsn;
    }
    if (uri.userInfo.contains(':')) return TelemetryProblem.sentrySecretDsn;
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(uri.userInfo)) return TelemetryProblem.sentryInvalidDsn;
    if (!RegExp(r'^/[0-9]+$').hasMatch(uri.path)) return TelemetryProblem.sentryInvalidDsn;
    if (!RegExp(r'^o[0-9]+\.ingest\.de\.sentry\.io$').hasMatch(uri.host)) return TelemetryProblem.sentryNotEu;
    return null;
  }

  static String _normalizeHost(String host) {
    var h = host.toLowerCase();
    while (h.endsWith('/')) {
      h = h.substring(0, h.length - 1);
    }
    return h;
  }
}

/// Proiectul PostHog: cheia de proiect (`phc_…`, publică prin natura ei) și gazda din UE.
class PostHogTarget {
  const PostHogTarget({required this.projectKey, required this.host});

  final String projectKey;
  final String host;
}

/// Proiectul Sentry din regiunea UE.
class SentryTarget {
  const SentryTarget({required this.dsn});

  final String dsn;
}

enum TelemetryProblem {
  /// Gazda PostHog fără cheie.
  posthogIncomplete,

  /// Cheia personală (`phx_…`), nu cheia de proiect.
  posthogPersonalKey,
  posthogInvalidKey,

  /// Altă gazdă decât PostHog Cloud EU.
  posthogNotEu,
  sentryInvalidDsn,

  /// DSN vechi, cu partea secretă.
  sentrySecretDsn,

  /// Alt DSN decât unul din regiunea UE (`*.ingest.de.sentry.io`).
  sentryNotEu,
}
