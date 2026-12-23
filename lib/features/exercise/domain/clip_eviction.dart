/// Un clip din cache: numele fișierului, mărimea și ultima folosire.
class ClipCacheEntry {
  const ClipCacheEntry(this.name, this.bytes, this.lastUsed);

  final String name;
  final int bytes;
  final DateTime lastUsed;
}

/// Ce clipuri se șterg ca cache-ul să rămână sub limită: cele folosite cel mai demult, întâi.
abstract final class ClipEviction {
  /// 100 MB.
  static const int maxCacheBytes = 100 * 1024 * 1024;

  /// Numele de șters, în ordine. [keep] (clipul tocmai descărcat) nu se șterge niciodată.
  static List<String> toDelete(List<ClipCacheEntry> entries, {int maxBytes = maxCacheBytes, String? keep}) {
    var total = entries.fold<int>(0, (sum, e) => sum + e.bytes);
    if (total <= maxBytes) return const [];
    final oldest = [...entries.where((e) => e.name != keep)]
      ..sort((a, b) {
        final byTime = a.lastUsed.compareTo(b.lastUsed);
        return byTime != 0 ? byTime : a.name.compareTo(b.name);
      });
    final delete = <String>[];
    for (final e in oldest) {
      if (total <= maxBytes) break;
      delete.add(e.name);
      total -= e.bytes;
    }
    return delete;
  }
}
