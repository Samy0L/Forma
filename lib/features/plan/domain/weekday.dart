/// Zilele săptămânii, de luni la duminică (ordinea din Zile.dc.html).
enum Weekday {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  /// Ziua săptămânii a unei date.
  static Weekday of(DateTime date) => values[date.weekday - DateTime.monday];

  /// Ziua următoare; după duminică vine luni.
  Weekday get next => values[(index + 1) % values.length];

  /// Zilele sortate de luni la duminică.
  static List<Weekday> sorted(Iterable<Weekday> days) =>
      [...days.toSet()]..sort((a, b) => a.index.compareTo(b.index));
}
