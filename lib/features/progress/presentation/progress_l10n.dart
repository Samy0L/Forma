import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/progress_summary.dart';

/// „Decembrie 2026”.
String monthTitle(AppLocalizations l, DateTime month) => capitalize(DateFormat.yMMMM(l.localeName).format(month));

/// Data unui record: „Luni, 14 dec.” / „Monday, Dec 14”.
String recordDate(AppLocalizations l, DateTime date) =>
    capitalize('${DateFormat.EEEE(l.localeName).format(date)}, ${DateFormat.MMMd(l.localeName).format(date)}');

/// Subtitlul „Compară pozele” din lunile care au poze ([months], de la cea mai veche):
/// „Octombrie → decembrie · privat”, „Decembrie · privat” sau „Încă nicio poză · privat”.
/// Când lunile sunt în ani diferiți, apare și anul: „Dec. 2026 → mar. 2027 · privat”.
String comparePhotosSubtitle(AppLocalizations l, List<DateTime> months) {
  if (months.isEmpty) return l.progressPhotosNone;
  final first = months.first;
  final last = months.last;
  if (first.year == last.year && first.month == last.month) {
    return l.progressPhotosOneMonth(capitalize(DateFormat.MMMM(l.localeName).format(first)));
  }
  final format = first.year == last.year ? DateFormat.MMMM(l.localeName) : DateFormat.yMMM(l.localeName);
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
