import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/workout/domain/week_streak.dart';

/// Seria cu pauze: o săptămână doar cu „Sari peste” nu rupe seria, cel mult o dată la 4 săptămâni.
void main() {
  // Lunile săptămânilor, din octombrie până în decembrie 2026.
  final oct26 = DateTime(2026, 10, 26);
  final nov2 = DateTime(2026, 11, 2);
  final nov9 = DateTime(2026, 11, 9);
  final nov16 = DateTime(2026, 11, 16);
  final nov23 = DateTime(2026, 11, 23);
  final nov30 = DateTime(2026, 11, 30);
  final dec7 = DateTime(2026, 12, 7);
  final dec14 = DateTime(2026, 12, 14);
  final dec16 = DateTime(2026, 12, 16);

  StreakStatus status(List<DateTime> done, List<DateTime> skipped, DateTime today, {bool sessionsLeft = false}) =>
      StreakStatus.of(doneDays: done.toSet(), skippedDays: skipped.toSet(), today: today, sessionsLeftThisWeek: sessionsLeft);

  test('o săptămână doar cu sărituri e pauză: seria nu se rupe și nici nu crește', () {
    final s = status([nov16, nov23, dec7], [nov30], dec14);
    expect(s.weeks, 3);
    expect(s.lastPause, nov30);
    expect(s.nextPauseFrom(dec14), DateTime(2026, 12, 28));
  });

  test('a doua pauză în mai puțin de 4 săptămâni rupe seria', () {
    final s = status([nov9, nov23, dec7], [nov16, nov30], dec14);
    expect(s.weeks, 1);
  });

  test('după 4 săptămâni, pauza e din nou disponibilă', () {
    final s = status([oct26, nov9, nov16, nov23, dec7], [nov2, nov30], dec14);
    expect(s.weeks, 5);
    expect(s.lastPause, nov30);
  });

  test('o săptămână fără antrenament și fără sărituri rupe seria', () {
    expect(status([nov23, dec7], const [], dec14).weeks, 1);
  });

  test('cât timp seria e 0, o săptămână sărită nu consumă pauza', () {
    final s = status([nov30, dec7], [nov23], dec14);
    expect(s.weeks, 2);
    expect(s.lastPause, isNull);
    expect(s.nextPauseFrom(dec14), isNull);
  });

  test('pauza veche nu mai blochează nimic', () {
    final s = status([oct26, nov9, nov16, nov23, nov30, dec7], [nov2], dec14);
    expect(s.lastPause, nov2);
    expect(s.nextPauseFrom(dec14), isNull);
  });

  group('săptămâna curentă', () {
    test('fără antrenament încă: nu rupe seria', () {
      expect(status([nov30, dec7], const [], dec16).weeks, 2);
    });

    test('o săritură, dar mai sunt sesiuni de făcut: pauza nu e încă folosită', () {
      final s = status([nov30, dec7], [dec14], dec16, sessionsLeft: true);
      expect(s.weeks, 2);
      expect(s.lastPause, isNull);
    });

    test('doar sărituri și nimic de făcut: pauza e folosită pentru ea', () {
      final s = status([nov30, dec7], [dec14], dec16);
      expect(s.weeks, 2);
      expect(s.lastPause, dec14);
      expect(s.nextPauseFrom(dec16), DateTime(2027, 1, 11));
    });

    test('cu un antrenament: crește seria, chiar dacă a sărit o zi', () {
      final s = status([nov30, dec7, dec16], [dec14], dec16);
      expect(s.weeks, 3);
      expect(s.lastPause, isNull);
    });
  });

  test('WeekStreak.of rămâne seria fără sărituri', () {
    expect(WeekStreak.of({nov30, dec7}, dec14), 2);
    expect(WeekStreak.mondayOfWeek(WeekStreak.weekIndex(dec16)), dec14);
  });
}
