import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/photos/domain/monthly_reminder.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('ReminderTime', () {
    test('09:00 implicit; „HH:mm” în ambele sensuri', () {
      expect(ReminderTime.standard.format(), '09:00');
      expect(const ReminderTime(20, 30).format(), '20:30');
      expect(ReminderTime.parse('07:05'), const ReminderTime(7, 5));
      expect(ReminderTime.parse(const ReminderTime(22, 0).format()), const ReminderTime(22, 0));
    });

    test('o oră scrisă greșit dă FormatException', () {
      for (final text in ['9:00', '24:00', '09:60', '0900', '', 'ab:cd', '09:00 ']) {
        expect(() => ReminderTime.parse(text), throwsFormatException, reason: text);
      }
    });

    test('din jumătate în jumătate de oră, între 06:00 și 22:00', () {
      expect(ReminderTime.standard.earlier, const ReminderTime(8, 30));
      expect(ReminderTime.standard.later, const ReminderTime(9, 30));
      expect(ReminderTime.earliest.earlier, isNull);
      expect(ReminderTime.earliest.later, const ReminderTime(6, 30));
      expect(ReminderTime.latest.later, isNull);
      expect(ReminderTime.latest.earlier, const ReminderTime(21, 30));
    });

    test('o oră din afara pașilor trece pe jumătatea de oră vecină', () {
      expect(const ReminderTime(9, 10).earlier, ReminderTime.standard);
      expect(const ReminderTime(9, 10).later, const ReminderTime(9, 30));
      expect(const ReminderTime(5, 0).later, const ReminderTime(5, 30));
      expect(const ReminderTime(5, 0).earlier, isNull);
    });
  });

  group('MonthlyReminder.upcoming', () {
    test('12 reminderuri, pe 1 ale fiecărei luni la 09:00; din decembrie trece în ianuarie', () {
      final moments = MonthlyReminder.upcoming(DateTime(2026, 12, 20, 18), ReminderTime.standard);
      expect(moments, hasLength(MonthlyReminder.count));
      expect(moments.first, DateTime(2027, 1, 1, 9));
      expect(moments.last, DateTime(2027, 12, 1, 9));
      for (final (i, moment) in moments.indexed) {
        expect(moment, DateTime(2027, i + 1, 1, 9));
      }
    });

    test('1 decembrie după ora reminderului: primul e 1 ianuarie, anul următor', () {
      final moments = MonthlyReminder.upcoming(DateTime(2026, 12, 1, 9, 1), ReminderTime.standard);
      expect(moments.first, DateTime(2027, 1, 1, 9));
      expect(moments.last, DateTime(2027, 12, 1, 9));
    });

    test('azi e 1 și ora n-a trecut: primul reminder e azi', () {
      final moments = MonthlyReminder.upcoming(DateTime(2027, 3, 1, 8, 59), ReminderTime.standard);
      expect(moments.first, DateTime(2027, 3, 1, 9));
      expect(moments.last, DateTime(2028, 2, 1, 9));
    });

    test('azi e 1 și ora a trecut (sau e chiar acum): primul e luna viitoare', () {
      expect(MonthlyReminder.upcoming(DateTime(2027, 3, 1, 10), ReminderTime.standard).first, DateTime(2027, 4, 1, 9));
      expect(MonthlyReminder.upcoming(DateTime(2027, 3, 1, 9), ReminderTime.standard).first, DateTime(2027, 4, 1, 9));
    });

    test('ora aleasă, nu 09:00', () {
      final moments = MonthlyReminder.upcoming(DateTime(2027, 5, 1, 19), const ReminderTime(20, 30));
      expect(moments.first, DateTime(2027, 5, 1, 20, 30));
      expect(moments[1], DateTime(2027, 6, 1, 20, 30));
    });

    group('ora de vară', () {
      setUpAll(tz_data.initializeTimeZones);

      LocalTimeBuilder inZone(tz.Location zone) =>
          (year, month, day, hour, minute) => tz.TZDateTime(zone, year, month, day, hour, minute);

      test('București: rămâne la 09:00 ora locală și după trecerea la ora de vară și înapoi', () {
        final bucharest = tz.getLocation('Europe/Bucharest');
        final moments = MonthlyReminder.upcoming(
          tz.TZDateTime(bucharest, 2027, 2, 18, 12),
          ReminderTime.standard,
          at: inZone(bucharest),
        );
        for (final moment in moments.cast<tz.TZDateTime>()) {
          expect((moment.day, moment.hour, moment.minute), (1, 9, 0), reason: '$moment');
        }
        // Martie: ora de iarnă (UTC+2); aprilie–octombrie: ora de vară (UTC+3); noiembrie: iar UTC+2.
        expect(moments[0].toUtc(), DateTime.utc(2027, 3, 1, 7));
        expect(moments[1].toUtc(), DateTime.utc(2027, 4, 1, 6));
        expect(moments[7].toUtc(), DateTime.utc(2027, 10, 1, 6));
        expect(moments[8].toUtc(), DateTime.utc(2027, 11, 1, 7));
      });

      test('azi e 1, ora a trecut și luna viitoare e cu ora de vară: tot 09:00 ora locală', () {
        final bucharest = tz.getLocation('Europe/Bucharest');
        final now = tz.TZDateTime(bucharest, 2027, 3, 1, 10);
        final first = MonthlyReminder.upcoming(now, ReminderTime.standard, at: inZone(bucharest)).first;
        expect(first.toUtc(), DateTime.utc(2027, 4, 1, 6));
        // Adunând 31 de zile la 1 martie, 09:00 ar ieși 10:00: martie are o oră mai puțin.
        final todayAtNine = tz.TZDateTime(bucharest, 2027, 3, 1, 9);
        expect(first.difference(todayAtNine), const Duration(days: 31) - const Duration(hours: 1));
      });

      test('New York: 1 noiembrie 2026 e chiar ziua trecerii la ora de iarnă', () {
        final newYork = tz.getLocation('America/New_York');
        final moments = MonthlyReminder.upcoming(
          tz.TZDateTime(newYork, 2026, 9, 15),
          ReminderTime.standard,
          at: inZone(newYork),
        );
        expect(moments[0].toUtc(), DateTime.utc(2026, 10, 1, 13), reason: 'EDT, UTC−4');
        expect(moments[1].toUtc(), DateTime.utc(2026, 11, 1, 14), reason: 'EST, UTC−5, după 02:00');
        expect((moments[1] as tz.TZDateTime).hour, 9);
      });
    });
  });

  test('ziua pozelor: azi dacă e 1, altfel 1 ale lunii următoare (și din decembrie în ianuarie)', () {
    expect(MonthlyReminder.nextPhotoDay(DateTime(2027, 1, 1)), DateTime(2027, 1, 1));
    expect(MonthlyReminder.nextPhotoDay(DateTime(2027, 1, 2)), DateTime(2027, 2, 1));
    expect(MonthlyReminder.nextPhotoDay(DateTime(2026, 12, 18)), DateTime(2027, 1, 1));
  });
}
