/// Căutarea în alegerea manuală a aparatului: fără diacritice și fără majuscule.
abstract final class EquipmentSearch {
  static const Map<String, String> _plain = {'ă': 'a', 'â': 'a', 'î': 'i', 'ș': 's', 'ş': 's', 'ț': 't', 'ţ': 't'};

  /// „Bancă romană 45°” → „banca romana 45°”.
  static String fold(String text) {
    final lower = text.toLowerCase();
    final out = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      out.write(_plain[char] ?? char);
    }
    return out.toString();
  }

  /// Fiecare cuvânt din [query] apare (ca început de cuvânt sau oriunde) într-unul din [texts].
  /// O căutare goală se potrivește cu orice.
  static bool matches(String query, Iterable<String> texts) {
    final words = fold(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return true;
    final haystack = texts.map(fold).join(' ');
    return words.every(haystack.contains);
  }
}
