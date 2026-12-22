import 'dart:convert';

/// Ce server folosește aplicația, citit la compilare din `env/<mediu>.json`
/// (`flutter run --dart-define-from-file=env/dev.json`; vezi README).
///
/// Fără configurare, aplicația merge complet pe telefon, ca până acum ([BackendOff]).
sealed class BackendSetup {
  const BackendSetup();

  static const String urlVariable = 'FORMA_SUPABASE_URL';
  static const String keyVariable = 'FORMA_SUPABASE_PUBLISHABLE_KEY';

  /// Valorile date la compilare. [allowLocal]: serverul local din Docker (`http://127.0.0.1`,
  /// emulatorul Android, rețeaua de acasă), doar în debug.
  factory BackendSetup.fromEnvironment({required bool allowLocal}) => BackendSetup.parse(
    url: const String.fromEnvironment(urlVariable),
    key: const String.fromEnvironment(keyVariable),
    allowLocal: allowLocal,
  );

  /// Verifică URL-ul și cheia. Aplicația primește doar cheia publică (publishable / anon):
  /// datele sunt apărate de regulile de acces de pe server (RLS). O cheie secretă
  /// (`sb_secret_…` sau `service_role`) e refuzată: ar ocoli toate regulile.
  factory BackendSetup.parse({required String url, required String key, required bool allowLocal}) {
    final trimmedUrl = url.trim();
    final trimmedKey = key.trim();
    if (trimmedUrl.isEmpty && trimmedKey.isEmpty) return const BackendOff();
    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return const BackendRejected(BackendProblem.incomplete);
    }

    final keyKind = classifyKey(trimmedKey);
    if (keyKind == BackendKeyKind.secret) return const BackendRejected(BackendProblem.secretKey);
    if (keyKind == BackendKeyKind.unknown) return const BackendRejected(BackendProblem.unknownKey);

    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return const BackendRejected(BackendProblem.invalidUrl);
    }
    final clean = Uri(scheme: uri.scheme, host: uri.host, port: uri.hasPort ? uri.port : null);
    switch (uri.scheme) {
      case 'https':
        return BackendReady(url: clean, publishableKey: trimmedKey, isLocal: false);
      case 'http':
        if (allowLocal && isLocalHost(uri.host)) {
          return BackendReady(url: clean, publishableKey: trimmedKey, isLocal: true);
        }
        return const BackendRejected(BackendProblem.insecureUrl);
      default:
        return const BackendRejected(BackendProblem.invalidUrl);
    }
  }

  /// Felul cheii, fără să o verifice pe server.
  /// - noile chei Supabase: `sb_publishable_…` (publică) și `sb_secret_…` (secretă);
  /// - cheile vechi sunt JWT, cu rolul `anon` (publică) sau `service_role` (secretă) în conținut.
  static BackendKeyKind classifyKey(String key) {
    if (key.startsWith('sb_publishable_')) return BackendKeyKind.publishable;
    if (key.startsWith('sb_secret_')) return BackendKeyKind.secret;
    final parts = key.split('.');
    if (parts.length != 3) return BackendKeyKind.unknown;
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      if (payload is! Map) return BackendKeyKind.unknown;
      return switch (payload['role']) {
        'anon' => BackendKeyKind.publishable,
        'service_role' => BackendKeyKind.secret,
        _ => BackendKeyKind.unknown,
      };
    } on FormatException {
      return BackendKeyKind.unknown;
    }
  }

  /// Serverul local (Supabase CLI în Docker): calculatorul, emulatorul Android (10.0.2.2)
  /// sau o adresă din rețeaua de acasă, pentru un telefon conectat la același Wi-Fi.
  static bool isLocalHost(String host) {
    if (host == 'localhost') return true;
    final parts = host.split('.');
    if (parts.length != 4) return false;
    final octets = parts.map(int.tryParse).toList();
    if (octets.any((o) => o == null || o < 0 || o > 255)) return false;
    final a = octets[0]!;
    final b = octets[1]!;
    return a == 127 || a == 10 || (a == 192 && b == 168) || (a == 172 && b >= 16 && b <= 31);
  }
}

/// Nicio configurare: totul rămâne pe telefon.
final class BackendOff extends BackendSetup {
  const BackendOff();
}

/// Configurare validă.
final class BackendReady extends BackendSetup {
  const BackendReady({required this.url, required this.publishableKey, required this.isLocal});

  final Uri url;
  final String publishableKey;

  /// Serverul local din Docker (doar în debug).
  final bool isLocal;
}

/// Configurare greșită: aplicația pornește fără server, iar în debug eroarea oprește pornirea.
final class BackendRejected extends BackendSetup {
  const BackendRejected(this.problem);

  final BackendProblem problem;
}

enum BackendProblem {
  /// Doar URL-ul sau doar cheia.
  incomplete,

  /// URL-ul nu e doar adresa serverului (`https://<proiect>.supabase.co`, fără cale,
  /// parametri sau utilizator).
  invalidUrl,

  /// `http://` spre un server care nu e local sau într-o versiune release.
  insecureUrl,

  /// Cheia secretă (`sb_secret_…` / `service_role`) nu are ce căuta în aplicație.
  secretKey,

  /// Cheia nu e nici publishable, nici anon.
  unknownKey,
}

enum BackendKeyKind { publishable, secret, unknown }
