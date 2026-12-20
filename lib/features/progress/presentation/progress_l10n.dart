import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/progress_summary.dart';

/// „Decembrie 2026”.
String monthTitle(AppLocalizations l, DateTime month) => capitalize(DateFormat.yMMMM(l.localeName).format(month));

/// Data unui record: „Luni, 14 dec.” / „Monday, Dec 14”.
String recordDate(AppLocalizations l, DateTime date) =>
    capitalize('${DateFormat.EEEE(l.localeName).format(date)}, ${DateFormat.MMMd(l.localeName).format(date)}');

/// Subtitlul „Compară pozele” din zilele sesiunilor foto ([days], de la cea mai veche):
/// „1 octombrie → 29 octombrie · privat”, „1 octombrie · privat” sau „Încă nicio poză · privat”.
/// Când sesiunile sunt în ani diferiți, apare și anul: „6 dec. 2026 → 3 ian. 2027 · privat”.
String comparePhotosSubtitle(AppLocalizations l, List<DateTime> days) {
  if (days.isEmpty) return l.progressPhotosNone;
  final first = days.first;
  final last = days.last;
  if (days.length == 1) return l.progressPhotosOneSession(capitalize(dayAndMonth(l, first)));
  final format = first.year == last.year ? DateFormat.MMMMd(l.localeName) : DateFormat.yMMMd(l.localeName);
  return l.progressPhotosRange(capitalize(format.format(first)), format.format(last));
}

/// Ce citește cititorul de ecran pentru o zi din calendar: „Miercuri, 2 decembrie, antrenament făcut”.
String calendarDayLabel(AppLocalizations l, CalendarDay day) {
  final date = longDate(l, day.date);
  if (day.isToday) return day.done ? l.progressDayTodayDone(date) : l.progressDayToday(date);
  if (day.done) return l.progressDayDone(date);
  if (day.planned) return l.progressDayPlanned(date);
  return date;
}
