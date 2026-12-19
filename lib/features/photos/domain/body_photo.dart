import '../../onboarding/domain/onboarding_answers.dart' show PhotoAngle;

/// O poză a corpului salvată, fără imagine: unghiul și când a fost făcută.
class BodyPhoto {
  const BodyPhoto({required this.id, required this.angle, required this.takenAt});

  /// Numele fișierului (aleator: nu spune nimic despre unghi sau dată).
  final String id;
  final PhotoAngle angle;
  final DateTime takenAt;

  /// Prima zi a lunii în care a fost făcută.
  DateTime get month => DateTime(takenAt.year, takenAt.month);

  @override
  bool operator ==(Object other) =>
      other is BodyPhoto && other.id == id && other.angle == angle && other.takenAt == takenAt;

  @override
  int get hashCode => Object.hash(id, angle, takenAt);

  @override
  String toString() => 'BodyPhoto($id, ${angle.name}, $takenAt)';
}

/// Regulile colecției de poze (DESIGN.md §6): o poză pe lună pentru fiecare unghi. O poză nouă
/// în aceeași lună o înlocuiește pe cea veche.
abstract final class BodyPhotos {
  /// Lunile care au poze, de la cea mai veche.
  static List<DateTime> months(Iterable<BodyPhoto> photos) => ({for (final p in photos) p.month}.toList()..sort());

  /// Poza unui unghi dintr-o lună, dacă există.
  static BodyPhoto? of(Iterable<BodyPhoto> photos, PhotoAngle angle, DateTime month) {
    final wanted = DateTime(month.year, month.month);
    for (final p in latest(photos)) {
      if (p.angle == angle && p.month == wanted) return p;
    }
    return null;
  }

  /// Ce rămâne în colecție: pentru fiecare lună și unghi, poza cea mai nouă; ordonate după lună,
  /// apoi după unghi (față, profil, spate).
  static List<BodyPhoto> latest(Iterable<BodyPhoto> photos) {
    final kept = <(DateTime, PhotoAngle), BodyPhoto>{};
    for (final p in photos) {
      final key = (p.month, p.angle);
      final current = kept[key];
      if (current == null || p.takenAt.isAfter(current.takenAt)) kept[key] = p;
    }
    return kept.values.toList()..sort(_byMonthAndAngle);
  }

  /// Pozele înlocuite de una mai nouă din aceeași lună și cu același unghi (de șters).
  /// Apar doar dacă o salvare a fost întreruptă între scrierea pozei noi și ștergerea celei vechi.
  static List<BodyPhoto> replaced(Iterable<BodyPhoto> photos) {
    final kept = latest(photos).toSet();
    return [
      for (final p in photos)
        if (!kept.contains(p)) p,
    ];
  }

  static int _byMonthAndAngle(BodyPhoto a, BodyPhoto b) {
    final byMonth = a.month.compareTo(b.month);
    return byMonth != 0 ? byMonth : a.angle.index.compareTo(b.angle.index);
  }
}
