/// Linkul spre pagina aplicației din magazin, venit de pe server. Se acceptă doar `https`, pe
/// gazda magazinului platformei: App Store pe iOS, Google Play pe Android. Orice altceva e ignorat
/// (ecranul „Actualizează aplicația” rămâne fără buton).
abstract final class StoreLink {
  static const Map<String, String> hosts = {'ios': 'apps.apple.com', 'android': 'play.google.com'};

  static Uri? parse(Object? value, String platform) {
    final host = hosts[platform];
    if (value is! String || host == null) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host != host || uri.hasPort || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri.path.length > 1 ? uri : null;
  }
}
