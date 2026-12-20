import 'package:flutter/foundation.dart';

/// Ora reminderului lunar, fără dată (ex. 09:00).
@immutable
class ReminderTime implements Comparable<ReminderTime> {
  const ReminderTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24, 'ora e între 0 și 23'),
      assert(minute >= 0 && minute < 60, 'minutul e între 0 și 59');

  /// Ora din design: pe 1 ale lunii, la 09:00 (DESIGN.md §6).
  static const ReminderTime standard = ReminderTime(9, 0);

  /// Ce se poate alege din „Setări reminder”: din jumătate în jumătate de oră, între 06:00 și 22:00.
  /// La aceste ore nu se schimbă ora oficială nicăieri (trecerile la ora de vară sunt noaptea).
  static const ReminderTime earliest = ReminderTime(6, 0);
  static const ReminderTime latest = ReminderTime(22, 0);
  static const int stepMinutes = 30;

  final int hour;
  final int minute;

  int get minutesOfDay => hour * 60 + minute;

  static ReminderTime _fromMinutes(int minutes) => ReminderTime(minutes ~/ 60, minutes % 60);

  /// Cu o jumătate de oră mai devreme (sau pe jumătatea de oră dinainte); `null` la [earliest].
  ReminderTime? get earlier {
    final minutes = (minutesOfDay - 1) ~/ stepMinutes * stepMinutes;
    return minutes < earliest.minutesOfDay ? null : _fromMinutes(minutes);
  }

  /// Cu o jumătate de oră mai târziu (sau pe jumătatea de oră următoare); `null` la [latest].
  ReminderTime? get later {
    final minutes = (minutesOfDay ~/ stepMinutes + 1) * stepMinutes;
    return minutes > latest.minutesOfDay ? null : _fromMinutes(minutes);
  }

  /// „09:00” (24 de ore, la fel în română și în engleză).
  String format() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Citește „HH:mm”; altfel [FormatException].
  static ReminderTime parse(String text) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(text);
    final hour = match == null ? null : int.parse(match.group(1)!);
    final minute = match == null ? null : int.parse(match.group(2)!);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      throw FormatException('ora reminderului nu e „HH:mm”', text);
    }
    return ReminderTime(hour, minute);
  }

  @override
  int compareTo(ReminderTime other) => minutesOfDay.compareTo(other.minutesOfDay);

  @override
  bool operator ==(Object other) => other is ReminderTime && other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode => minutesOfDay.hashCode;

  @override
  String toString() => 'ReminderTime(${format()})';
}

/// Construiește un moment din data și ora locală (ziua, ora și minutul de pe ceasul telefonului).
/// Implicit `DateTime.new`; testele trec un fus orar anume, ca ora de vară să fie aceeași oriunde.
typedef LocalTimeBuilder = DateTime Function(int year, int month, int day, int hour, int minute);

/// Reminderul lunar pentru poze (DESIGN.md §6): pe 1 ale lunii, la ora aleasă.
abstract final class MonthlyReminder {
  /// Câte notificări sunt programate deodată (se refac la fiecare pornire și la orice schimbare).
  static const int count = 12;

  /// Următoarele [count] reminderuri de după [now]: pe 1 ale fiecărei luni, la [time] ora locală.
  ///
  /// Fiecare se construiește din dată și oră (nu adunând zile la cel dinainte), așa că rămâne la
  /// [time] și după trecerea la ora de vară sau de iarnă. Azi intră doar dacă e 1 și ora n-a trecut.
  static List<DateTime> upcoming(
    DateTime now,
    ReminderTime time, {
    int count = MonthlyReminder.count,
    LocalTimeBuilder at = DateTime.new,
  }) {
    DateTime first(int monthIndex) => at(monthIndex ~/ 12, monthIndex % 12 + 1, 1, time.hour, time.minute);
    var month = now.year * 12 + now.month - 1;
    if (!first(month).isAfter(now)) month++;
    return [for (var i = 0; i < count; i++) first(month + i)];
  }

  /// Ziua următoarelor poze: azi dacă e 1 ale lunii, altfel 1 ale lunii următoare.
  static DateTime nextPhotoDay(DateTime today) =>
      today.day == 1 ? DateTime(today.year, today.month, 1) : DateTime(today.year, today.month + 1);
}
