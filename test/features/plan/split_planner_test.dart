import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/weekday.dart';

import '../../support/plan_fixtures.dart';

void main() {
  const fb = SessionKind.fullBody;
  const a = SessionVariant.a;
  const b = SessionVariant.b;

  List<(SessionKind, SessionVariant?)> kinds(Set<Weekday> days) => [
    for (final s in SplitPlanner.schedule(days)) (s.kind, s.variant),
  ];

  group('împărțirea pe zile (DESIGN.md §5)', () {
    test('1 zi → Corp întreg, fără variantă', () {
      expect(kinds({Weekday.wednesday}), [(fb, null)]);
    });

    test('2 zile → Corp întreg A/B', () {
      expect(kinds({Weekday.monday, Weekday.thursday}), [(fb, a), (fb, b)]);
    });

    test('3 zile → A/B/A (Luni, Miercuri, Vineri din design)', () {
      expect(SplitPlanner.schedule(designDays), const [
        ScheduledSession(Weekday.monday, fb, a),
        ScheduledSession(Weekday.wednesday, fb, b),
        ScheduledSession(Weekday.friday, fb, a),
      ]);
    });

    test('4 zile → Sus/Picioare × 2', () {
      expect(kinds({Weekday.monday, Weekday.tuesday, Weekday.thursday, Weekday.friday}), [
        (SessionKind.upper, null),
        (SessionKind.legs, null),
        (SessionKind.upper, null),
        (SessionKind.legs, null),
      ]);
    });

    test('5 zile → Împins/Tras/Picioare/Sus/Picioare', () {
      expect(SplitPlanner.schedule(Weekday.values.take(5).toSet()).map((s) => s.kind), [
        SessionKind.push,
        SessionKind.pull,
        SessionKind.legs,
        SessionKind.upper,
        SessionKind.legs,
      ]);
    });

    test('6 zile → Împins/Tras/Picioare × 2', () {
      expect(SplitPlanner.schedule(Weekday.values.take(6).toSet()).map((s) => s.kind), [
        SessionKind.push,
        SessionKind.pull,
        SessionKind.legs,
        SessionKind.push,
        SessionKind.pull,
        SessionKind.legs,
      ]);
    });

    test('7 zile → Împins/Tras/Picioare/Mobilitate/Împins/Tras/Picioare', () {
      expect(SplitPlanner.schedule(Weekday.values.toSet()).map((s) => s.kind), [
        SessionKind.push,
        SessionKind.pull,
        SessionKind.legs,
        SessionKind.mobility,
        SessionKind.push,
        SessionKind.pull,
        SessionKind.legs,
      ]);
    });

    test('nicio zi → program gol', () {
      expect(SplitPlanner.schedule({}), isEmpty);
      expect(SplitPlanner.splitKind(0), isNull);
    });

    test('sesiunile urmează ordinea zilelor, oricum ar fi alese', () {
      final days = {Weekday.friday, Weekday.monday, Weekday.wednesday};
      expect(SplitPlanner.schedule(days).map((s) => s.day), [
        Weekday.monday,
        Weekday.wednesday,
        Weekday.friday,
      ]);
    });

    test('numele împărțirii', () {
      expect([for (var c = 1; c <= 7; c++) SplitPlanner.splitKind(c)], [
        SplitKind.fullBody,
        SplitKind.fullBody,
        SplitKind.fullBody,
        SplitKind.upperLower,
        SplitKind.pushPullLegs,
        SplitKind.pushPullLegs,
        SplitKind.pushPullLegs,
      ]);
    });
  });

  group('sfatul de sub program', () {
    const beginner = ExperienceLevel.some;

    test('Lu/Mi/Vi → fără sfat', () {
      expect(SplitPlanner.tip(designDays, level: beginner), isNull);
    });

    test('peste 4 zile → avertisment pentru începători', () {
      final five = Weekday.values.take(5).toSet();
      expect(SplitPlanner.tip(five, level: ExperienceLevel.none), DaysTip.tooManyForBeginner);
      expect(SplitPlanner.tip(five, level: beginner), DaysTip.tooManyForBeginner);
    });

    test('peste 4 zile la nivelul „Regulat” → fără avertisment', () {
      expect(SplitPlanner.tip(Weekday.values.toSet(), level: ExperienceLevel.regular), isNull);
    });

    test('zile la rând cu cel mult 3 zile → explicația de alternare', () {
      expect(
        SplitPlanner.tip({Weekday.monday, Weekday.tuesday}, level: beginner),
        DaysTip.consecutiveDays,
      );
      expect(
        SplitPlanner.tip({Weekday.monday, Weekday.wednesday, Weekday.thursday}, level: beginner),
        DaysTip.consecutiveDays,
      );
    });

    test('duminică și luni contează ca zile la rând', () {
      expect(
        SplitPlanner.tip({Weekday.sunday, Weekday.monday}, level: beginner),
        DaysTip.consecutiveDays,
      );
    });

    test('4 zile la rând → fără sfat (regula de alternare e doar până la 3 zile)', () {
      expect(SplitPlanner.tip(Weekday.values.take(4).toSet(), level: beginner), isNull);
    });

    test('o singură zi → fără sfat', () {
      expect(SplitPlanner.tip({Weekday.sunday}, level: beginner), isNull);
    });
  });
}
