import '../../../core/time/clock.dart';

/// Seria: săptămâni consecutive (luni–duminică) cu măcar un antrenament (Azi, Progres).
abstract final class WeekStreak {
  /// Câte săptămâni la rând până la [today], fără pauze (vezi [StreakStatus]).
  static int of(Set<DateTime> doneDays, DateTime today) =>
      StreakStatus.of(doneDays: doneDays, skippedDays: const {}, today: today).weeks;

  /// Numărul săptămânii (luni–duminică) de la o dată fixă; nu depinde de ora de vară.
  static int weekIndex(DateTime date) {
    final days = daysBetween(DateTime(2001), date); // 1 ian. 2001 a fost luni.
    return (days / 7).floor();
  }

  /// Lunea săptămânii cu numărul [week].
  static DateTime mondayOfWeek(int week) => DateTime(2001, 1, 1 + week * 7);
}

/// Seria, cu pauzele.
///
/// - O săptămână cu măcar un antrenament (din plan sau în plus) crește seria.
/// - O săptămână fără niciun antrenament, dar cu „Sari peste”, e o **pauză**: nu rupe seria și
///   nici nu o crește. Se poate folosi cel mult o dată la [pauseEveryWeeks] săptămâni; a doua
///   pauză în intervalul ăsta rupe seria.
/// - Altfel, o săptămână fără antrenament rupe seria.
/// - Săptămâna curentă nu rupe seria cât timp nu s-a terminat. Dacă are doar sărituri, nicio
///   sesiune rămasă de făcut ([sessionsLeftThisWeek] fals) și pauza e disponibilă, pauza e deja
///   folosită pentru ea.
/// - Cât timp seria e 0, o săptămână sărită nu consumă pauza (n-are ce păstra).
class StreakStatus {
  const StreakStatus({required this.weeks, this.lastPause});

  static const int pauseEveryWeeks = 4;

  /// Săptămânile din serie.
  final int weeks;

  /// Lunea ultimei pauze folosite; `null` dacă nu s-a folosit niciuna.
  final DateTime? lastPause;

  factory StreakStatus.of({
    required Set<DateTime> doneDays,
    required Set<DateTime> skippedDays,
    required DateTime today,
    bool sessionsLeftThisWeek = false,
  }) {
    final current = WeekStreak.weekIndex(today);
    final worked = {for (final d in doneDays) WeekStreak.weekIndex(d)};
    final skipped = {
      for (final d in skippedDays)
        if (WeekStreak.weekIndex(d) <= current) WeekStreak.weekIndex(d),
    };
    final all = {...worked, ...skipped}.where((w) => w <= current);
    if (all.isEmpty) return const StreakStatus(weeks: 0);

    var streak = 0;
    int? lastPause;
    bool pauseAllowed(int week) => streak > 0 && (lastPause == null || week - lastPause >= pauseEveryWeeks);

    final first = all.reduce((a, b) => a < b ? a : b);
    for (var week = first; week < current; week++) {
      if (worked.contains(week)) {
        streak++;
      } else if (skipped.contains(week) && pauseAllowed(week)) {
        lastPause = week;
      } else {
        streak = 0;
      }
    }
    if (worked.contains(current)) {
      streak++;
    } else if (skipped.contains(current) && !sessionsLeftThisWeek && pauseAllowed(current)) {
      lastPause = current;
    }
    return StreakStatus(weeks: streak, lastPause: lastPause == null ? null : WeekStreak.mondayOfWeek(lastPause));
  }

  /// „Pauză folosită · următoarea disponibilă din [data]”: lunea de la care se poate folosi
  /// din nou o pauză, dacă e după săptămâna lui [today]; altfel `null` (pauza e disponibilă).
  DateTime? nextPauseFrom(DateTime today) {
    final last = lastPause;
    if (last == null) return null;
    final next = WeekStreak.weekIndex(last) + pauseEveryWeeks;
    return next > WeekStreak.weekIndex(today) ? WeekStreak.mondayOfWeek(next) : null;
  }

  @override
  bool operator ==(Object other) => other is StreakStatus && other.weeks == weeks && other.lastPause == lastPause;

  @override
  int get hashCode => Object.hash(weeks, lastPause);

  @override
  String toString() => 'StreakStatus($weeks, pauză: $lastPause)';
}
