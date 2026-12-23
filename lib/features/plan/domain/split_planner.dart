import '../../onboarding/domain/onboarding_answers.dart';
import 'weekday.dart';

/// Tipul unei sesiuni din săptămână.
enum SessionKind {
  fullBody,
  upper,
  legs,
  push,
  pull,
  mobility,

  /// „Antrenament în plus”, construit pe loc din oboseala pe grupe (`ExtraWorkoutPlanner`).
  /// Nu apare în împărțirea pe zile și nu schimbă programul.
  extra,
}

/// Varianta unei sesiuni „Corp întreg” când se repetă (A/B). Celelalte tipuri nu au variante.
enum SessionVariant { a, b }

/// Felul împărțirii, pentru eticheta de lângă numărul de zile („Corp întreg”, „Sus / Jos”…).
enum SplitKind { fullBody, upperLower, pushPullLegs }

/// O zi de antrenament din săptămână.
class ScheduledSession {
  const ScheduledSession(this.day, this.kind, [this.variant]);

  final Weekday day;
  final SessionKind kind;

  /// `null` la o singură zi de „Corp întreg” și la tipurile fără variante.
  final SessionVariant? variant;

  @override
  bool operator ==(Object other) =>
      other is ScheduledSession && other.day == day && other.kind == kind && other.variant == variant;

  @override
  int get hashCode => Object.hash(day, kind, variant);

  @override
  String toString() => 'ScheduledSession($day, $kind${variant == null ? '' : ', $variant'})';
}

/// Sfatul de sub programul din Zile.
enum DaysTip {
  /// „Ca începător, 5+ zile cresc riscul de oboseală…”
  tooManyForBeginner,

  /// „Ai zile la rând. Planul le alternează pe grupe musculare…”
  consecutiveDays,
}

/// Împărțirea planului pe zile (DESIGN.md §5, Zile.dc.html).
abstract final class SplitPlanner {
  static const _a = SessionVariant.a;
  static const _b = SessionVariant.b;

  /// Sesiunile pentru 1–7 zile, în ordinea zilelor alese.
  static const Map<int, List<(SessionKind, SessionVariant?)>> _splits = {
    1: [(SessionKind.fullBody, null)],
    2: [(SessionKind.fullBody, _a), (SessionKind.fullBody, _b)],
    3: [(SessionKind.fullBody, _a), (SessionKind.fullBody, _b), (SessionKind.fullBody, _a)],
    4: [
      (SessionKind.upper, null),
      (SessionKind.legs, null),
      (SessionKind.upper, null),
      (SessionKind.legs, null),
    ],
    5: [
      (SessionKind.push, null),
      (SessionKind.pull, null),
      (SessionKind.legs, null),
      (SessionKind.upper, null),
      (SessionKind.legs, null),
    ],
    6: [
      (SessionKind.push, null),
      (SessionKind.pull, null),
      (SessionKind.legs, null),
      (SessionKind.push, null),
      (SessionKind.pull, null),
      (SessionKind.legs, null),
    ],
    7: [
      (SessionKind.push, null),
      (SessionKind.pull, null),
      (SessionKind.legs, null),
      (SessionKind.mobility, null),
      (SessionKind.push, null),
      (SessionKind.pull, null),
      (SessionKind.legs, null),
    ],
  };

  /// Programul săptămânii: fiecărei zile alese (de luni la duminică) îi revine o sesiune.
  static List<ScheduledSession> schedule(Set<Weekday> days) {
    final sorted = Weekday.sorted(days);
    if (sorted.isEmpty) return const [];
    final split = _splits[sorted.length]!;
    return [
      for (var i = 0; i < sorted.length; i++) ScheduledSession(sorted[i], split[i].$1, split[i].$2),
    ];
  }

  /// `null` când nu e aleasă nicio zi.
  static SplitKind? splitKind(int dayCount) => switch (dayCount) {
    <= 0 => null,
    <= 3 => SplitKind.fullBody,
    4 => SplitKind.upperLower,
    _ => SplitKind.pushPullLegs,
  };

  /// Sfatul afișat sub program, dacă e cazul.
  ///
  /// Peste 4 zile → avertisment pentru începători (la nivelul „Regulat” nu apare).
  /// Zile la rând cu cel mult 3 zile → explicația de alternare. Duminică–luni contează ca la rând.
  static DaysTip? tip(Set<Weekday> days, {required ExperienceLevel level}) {
    final count = days.length;
    if (count > 4) return level.isBeginner ? DaysTip.tooManyForBeginner : null;
    if (count <= 3 && hasConsecutiveDays(days)) return DaysTip.consecutiveDays;
    return null;
  }

  static bool hasConsecutiveDays(Set<Weekday> days) => days.any((d) => days.contains(d.next));
}
