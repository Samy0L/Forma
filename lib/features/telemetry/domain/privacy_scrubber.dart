/// Scoate datele personale din textele care pleacă în rapoartele de erori (mesaje, breadcrumbs).
///
/// E o plasă de siguranță: rapoartele oricum nu conțin utilizatorul, iar erorile Supabase pleacă
/// doar cu tipul și codul. Ce prinde: emailuri, tokenuri (JWT, chei Supabase), UUID-uri (id-urile
/// conturilor), numere de telefon și parametrii din URL-uri.
abstract final class PrivacyScrubber {
  static final RegExp _email = RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}');
  static final RegExp _jwt = RegExp(r'eyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+');
  static final RegExp _supabaseKey = RegExp(r'sb_(?:publishable|secret)_[A-Za-z0-9_\-]+');
  static final RegExp _uuid = RegExp(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}');
  static final RegExp _urlQuery = RegExp(r'(https?://[^\s?#]+)[?#][^\s]*');
  // Cel puțin 9 cifre, cu + în față și spații, puncte sau liniuțe între ele (07xx xxx xxx, +40…).
  static final RegExp _phone = RegExp(r'\+?\d(?:[\s.\-]?\d){8,}');

  static String scrub(String text) => text
      .replaceAllMapped(_urlQuery, (m) => m[1]!)
      .replaceAll(_jwt, '[token]')
      .replaceAll(_supabaseKey, '[key]')
      .replaceAll(_email, '[email]')
      .replaceAll(_uuid, '[id]')
      .replaceAll(_phone, '[number]');

  /// Adresa unei cereri, fără parametri, fragment sau utilizator; bucățile din cale care sunt
  /// id-uri (UUID-uri sau numere) devin `:id`.
  static String sanitizeUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return sanitizeRoute(url);
    final segments = [for (final s in uri.pathSegments) _isId(s) ? ':id' : s];
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      pathSegments: segments,
    ).toString();
  }

  /// O rută din aplicație fără parametri (`/exercise/:id`, nu valoarea).
  static String sanitizeRoute(String route) {
    final cut = route.indexOf(RegExp('[?#]'));
    final path = cut == -1 ? route : route.substring(0, cut);
    return path.split('/').map((s) => s.isEmpty || !_isRouteParameter(s) ? s : ':id').join('/');
  }

  static bool _isId(String segment) => _uuid.hasMatch(segment) || RegExp(r'^\d+$').hasMatch(segment);

  /// Rutele fixe sunt litere și liniuțe (`workout-summary`); orice bucată cu cifre, `@` sau litere
  /// mari în mijloc (`legPress`, un id) e tratată ca parametru.
  static bool _isRouteParameter(String segment) => !RegExp(r'^[a-z][a-z\-]*$').hasMatch(segment);
}
