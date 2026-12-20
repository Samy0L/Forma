import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  final start = DateTime(2026, 10, 1); // joi

  group('ziua pozelor', () {
    test('cea aleasă; altfel ziua ultimei sesiuni; fără poze, ziua de start', () {
      expect(PhotoSchedule.dayOf(chosen: Weekday.monday, lastSession: DateTime(2026, 12, 6), startedOn: start), Weekday.monday);
      expect(PhotoSchedule.dayOf(lastSession: DateTime(2026, 12, 6), startedOn: start), Weekday.sunday);
      expect(PhotoSchedule.dayOf(startedOn: start), Weekday.thursday);
    });
  });

  group('data următoarelor poze', () {
    DateTime next({
      required DateTime today,
      DateTime? last,
      PhotoInterval interval = PhotoInterval.fourWeeks,
      Weekday day = Weekday.sunday,
    }) => PhotoSchedule.nextDay(today: today, lastSession: last, startedOn: start, interval: interval, day: day);

    test('trecerea de an: duminică 6 decembrie + 4 săptămâni = duminică, 3 ianuarie', () {
      expect(next(today: DateTime(2026, 12, 20, 18), last: DateTime(2026, 12, 6, 9)), DateTime(2027, 1, 3));
    });

    test('la 2 săptămâni: duminică 6 decembrie → duminică 20 decembrie (azi)', () {
      expect(
        next(today: DateTime(2026, 12, 20, 18), last: DateTime(2026, 12, 6), interval: PhotoInterval.twoWeeks),
        DateTime(2026, 12, 20),
      );
    });

    test('fără poze se numără de la ziua de start a planului', () {
      expect(next(today: DateTime(2026, 10, 2), day: Weekday.thursday), DateTime(2026, 10, 29));
    });

    test('în ziua aleasă cea mai apropiată, cel mult 3 zile înainte sau după', () {
      // Miercuri 2 decembrie + 4 săptămâni = miercuri 30 decembrie.
      final last = DateTime(2026, 12, 2);
      expect(next(today: DateTime(2026, 12, 3), last: last, day: Weekday.wednesday), DateTime(2026, 12, 30));
      expect(next(today: DateTime(2026, 12, 3), last: last, day: Weekday.sunday), DateTime(2026, 12, 27));
      expect(next(today: DateTime(2026, 12, 3), last: last, day: Weekday.saturday), DateTime(2027, 1, 2));
      expect(next(today: DateTime(2026, 12, 3), last: last, day: Weekday.monday), DateTime(2026, 12, 28));
    });

    test('poze întârziate: prima zi aleasă de azi încolo', () {
      final last = DateTime(2026, 10, 1);
      expect(next(today: DateTime(2026, 12, 18), last: last), DateTime(2026, 12, 20));
      expect(next(today: DateTime(2026, 12, 20), last: last), DateTime(2026, 12, 20), reason: 'azi e duminică');
      expect(next(today: DateTime(2026, 12, 28), last: last), DateTime(2027, 1, 3), reason: 'peste an');
    });

    test('pozele făcute azi mută data cu un interval întreg', () {
      expect(next(today: DateTime(2026, 12, 20, 10), last: DateTime(2026, 12, 20, 9)), DateTime(2027, 1, 17));
    });
  });

  group('reminderele', () {
    List<DateTime> upcoming(
      DateTime now, {
      DateTime? last,
      PhotoInterval interval = PhotoInterval.fourWeeks,
      Weekday day = Weekday.sunday,
      LocalTimeBuilder at = DateTime.new,
    }) => PhotoSchedule.upcoming(now, lastSession: last, startedOn: start, interval: interval, day: day, at: at);

    test('12 reminderuri la 09:00, la 4 săptămâni, din decembrie în anul următor', () {
      final moments = upcoming(DateTime(2026, 12, 20, 18), last: DateTime(2026, 12, 6));
      expect(moments, hasLength(PhotoSchedule.count));
      expect(moments.first, DateTime(2027, 1, 3, 9));
      expect(moments[1], DateTime(2027, 1, 31, 9));
      for (final (i, moment) in moments.indexed) {
        expect(moment, DateTime(2027, 1, 3 + 28 * i, 9));
        expect(moment.weekday, DateTime.sunday);
      }
    });

    test('la 2 săptămâni', () {
      final moments = upcoming(DateTime(2026, 12, 7), last: DateTime(2026, 12, 6), interval: PhotoInterval.twoWeeks);
      expect(moments.take(3), [DateTime(2026, 12, 20, 9), DateTime(2027, 1, 3, 9), DateTime(2027, 1, 17, 9)]);
    });

    test('azi e ziua pozelor: azi la 09:00 dacă ora n-a trecut, altfel peste un interval', () {
      final last = DateTime(2026, 11, 22);
      expect(upcoming(DateTime(2026, 12, 20, 8, 59), last: last).first, DateTime(2026, 12, 20, 9));
      expect(upcoming(DateTime(2026, 12, 20, 9), last: last).first, DateTime(2027, 1, 17, 9));
      expect(upcoming(DateTime(2026, 12, 20, 9), last: last), hasLength(PhotoSchedule.count));
    });

    group('ora de vară', () {
      setUpAll(tz_data.initializeTimeZones);

      LocalTimeBuilder inZone(tz.Location zone) =>
          (year, month, day, hour, minute) => tz.TZDateTime(zone, year, month, day, hour, minute);

      test('București: rămâne la 09:00 ora locală și după trecerea la ora de vară și înapoi', () {
        final bucharest = tz.getLocation('Europe/Bucharest');
        final moments = upcoming(
          tz.TZDateTime(bucharest, 2027, 3, 8, 12),
          last: DateTime(2027, 3, 7),
          at: inZone(bucharest),
        );
        for (final moment in moments.cast<tz.TZDateTime>()) {
          expect((moment.weekday, moment.hour, moment.minute), (DateTime.sunday, 9, 0), reason: '$moment');
        }
        // 28 martie 2027: ora de vară (UTC+3); 31 octombrie 2027: înapoi la ora de iarnă (UTC+2).
        expect(moments[0].toUtc(), DateTime.utc(2027, 4, 4, 6));
        expect(moments[7].toUtc(), DateTime.utc(2027, 10, 17, 6));
        expect(moments[8].toUtc(), DateTime.utc(2027, 11, 14, 7));
        // Adunând 28 de zile la 7 martie, 09:00, ar ieși 10:00: între ele, ceasul a sărit o oră.
        final lastAtNine = tz.TZDateTime(bucharest, 2027, 3, 7, 9);
        expect(moments[0].difference(lastAtNine), const Duration(days: 28) - const Duration(hours: 1));
      });

      test('New York: 1 noiembrie 2026 e chiar ziua trecerii la ora de iarnă', () {
        final newYork = tz.getLocation('America/New_York');
        final moments = upcoming(tz.TZDateTime(newYork, 2026, 10, 5), last: DateTime(2026, 10, 4), at: inZone(newYork));
        expect(moments[0].toUtc(), DateTime.utc(2026, 11, 1, 14), reason: 'EST, UTC−5, după 02:00');
        expect((moments[0] as tz.TZDateTime).hour, 9);
        expect(moments[1].toUtc(), DateTime.utc(2026, 11, 29, 14));
      });

      test('ziua de azi se ia din ceasul fusului orar, nu din UTC', () {
        // 23:30 sâmbătă în New York e deja duminică în UTC; ziua pozelor e mâine, duminică.
        final newYork = tz.getLocation('America/New_York');
        final now = tz.TZDateTime(newYork, 2026, 12, 19, 23, 30);
        final first = upcoming(now, last: DateTime(2026, 11, 22), at: inZone(newYork)).first as tz.TZDateTime;
        expect((first.year, first.month, first.day, first.hour), (2026, 12, 20, 9));
      });
    });
  });
}
