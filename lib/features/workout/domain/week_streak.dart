import '../../../core/time/clock.dart';

/// Seria: săptămâni consecutive (luni–duminică) cu măcar un antrenament (Azi, Progres).
abstract final class WeekStreak {
  /// Câte săptămâni la rând până la [today]. Săptămâna curentă nu rupe seria cât timp nu
  /// s-a terminat. [doneDays] sunt zilele cu antrenamente (vezi `WorkoutHistory.doneDays`).
  static int of(Set<DateTime> doneDays, DateTime today) {
    final weeks = {for (final d in doneDays) weekIndex(d)};
    var week = weekIndex(today);
    if (!weeks.contains(week)) week--;
    var count = 0;
    while (weeks.contains(week)) {
      count++;
      week--;
    }
    return count;
  }

  /// Numărul săptămânii (luni–duminică) de la o dată fixă; nu depinde de ora de vară.
  static int weekIndex(DateTime date) {
    final days = daysBetween(DateTime(2001), date); // 1 ian. 2001 a fost luni.
    return (days / 7).floor();
  }
}
