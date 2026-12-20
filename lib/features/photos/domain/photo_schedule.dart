import '../../plan/domain/weekday.dart';

/// La cât timp vin pozele: implicit 4 săptămâni, sau „La fiecare 2 săptămâni” din „Setări reminder”.
enum PhotoInterval {
  fourWeeks(4),
  twoWeeks(2);

  const PhotoInterval(this.weeks);

  final int weeks;

  int get days => weeks * DateTime.daysPerWeek;
}

/// Construiește un moment din data și ora locală (ziua, ora și minutul de pe ceasul telefonului).
/// Implicit `DateTime.new`; testele trec un fus orar anume, ca ora de vară să fie aceeași oriunde.
typedef LocalTimeBuilder = DateTime Function(int year, int month, int day, int hour, int minute);

/// Când vin următoarele poze: la [PhotoInterval] de la ultima sesiune foto, în ziua săptămânii aleasă.
///
/// Reminderul vine în acea zi la [hour] (dimineața, ca lumina să fie asemănătoare); ora nu se
/// afișează și nu se alege.
abstract final class PhotoSchedule {
  static const int hour = 9;

  /// Câte notificări sunt programate deodată (se refac la fiecare pornire și la orice schimbare).
  static const int count = 12;

  /// Cel mult atâtea zile se mută data față de „ultima sesiune + interval”, ca să cadă în ziua aleasă.
  static const int _maxShift = 3;

  /// Ziua pozelor: cea aleasă în „Setări reminder”; altfel ziua ultimei sesiuni foto sau, fără
  /// poze, ziua în care a început planul.
  static Weekday dayOf({Weekday? chosen, DateTime? lastSession, required DateTime startedOn}) =>
      chosen ?? Weekday.of(lastSession ?? startedOn);

  /// Ziua următoarelor poze (o dată, fără oră).
  ///
  /// Se pornește de la ultima sesiune foto ([lastSession]; fără poze, ziua de start a planului),
  /// se adaugă intervalul și se ia cea mai apropiată zi [day] (cel mult 3 zile înainte sau după).
  /// Dacă data aceea a trecut (pozele n-au fost făcute), e prima zi [day] de azi încolo.
  static DateTime nextDay({
    required DateTime today,
    DateTime? lastSession,
    required DateTime startedOn,
    required PhotoInterval interval,
    required Weekday day,
  }) {
    final anchor = _civil(lastSession ?? startedOn);
    final due = anchor.add(Duration(days: interval.days));
    final next = due.add(Duration(days: _toward(due, day)));
    final now = _civil(today);
    final result = next.isBefore(now) ? now.add(Duration(days: (day.index - _weekday(now).index) % 7)) : next;
    return DateTime(result.year, result.month, result.day);
  }

  /// Următoarele [count] reminderuri de după [now]: în [nextDay] la [hour], apoi din [interval] în
  /// [interval]. Azi intră doar dacă ora n-a trecut.
  ///
  /// Fiecare se construiește din dată și oră (nu adunând ore la cel dinainte), așa că rămâne la
  /// 09:00 și după trecerea la ora de vară sau de iarnă.
  static List<DateTime> upcoming(
    DateTime now, {
    DateTime? lastSession,
    required DateTime startedOn,
    required PhotoInterval interval,
    required Weekday day,
    int count = PhotoSchedule.count,
    LocalTimeBuilder at = DateTime.new,
  }) {
    final first = _civil(
      nextDay(today: now, lastSession: lastSession, startedOn: startedOn, interval: interval, day: day),
    );
    final moments = <DateTime>[];
    for (var k = 0; moments.length < count; k++) {
      final date = first.add(Duration(days: k * interval.days));
      final moment = at(date.year, date.month, date.day, hour, 0);
      if (moment.isAfter(now)) moments.add(moment);
    }
    return moments;
  }

  /// Data calendaristică a unui moment, ca miezul nopții UTC: adunarea zilelor nu e atinsă de ora de vară.
  static DateTime _civil(DateTime moment) => DateTime.utc(moment.year, moment.month, moment.day);

  static Weekday _weekday(DateTime civil) => Weekday.values[civil.weekday - DateTime.monday];

  /// Câte zile (între −3 și +3) până la cea mai apropiată zi [day] față de [date].
  static int _toward(DateTime date, Weekday day) {
    final ahead = (day.index - _weekday(date).index) % 7;
    return ahead > _maxShift ? ahead - 7 : ahead;
  }
}
