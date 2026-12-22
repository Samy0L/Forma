/// „Setări calendar”: sincronizarea, calendarul ales, ora antrenamentului și „Sugerează zile libere”.
/// Doar pe telefon.
class CalendarSettings {
  const CalendarSettings({
    this.enabled = false,
    this.calendarId,
    this.startMinutes = defaultStart,
    this.suggestFreeDays = false,
  }) : assert(startMinutes >= earliestStart && startMinutes <= latestStart);

  static const CalendarSettings initial = CalendarSettings();

  /// 18:00, ca în design.
  static const int defaultStart = 18 * 60;

  /// Ora se alege cu −/+ din 30 în 30 de minute, între 05:00 și 22:00.
  static const int earliestStart = 5 * 60;
  static const int latestStart = 22 * 60;
  static const int step = 30;

  /// „Antrenamentele în calendar”.
  final bool enabled;

  /// Calendarul de pe telefon în care se scriu evenimentele; `null` până la alegere.
  final String? calendarId;

  /// Ora de început, în minute de la miezul nopții.
  final int startMinutes;

  /// Citirea orelor ocupate (fără titluri), ca „Mută pe altă zi” să recomande zile libere.
  /// Bifă separată, oprită implicit.
  final bool suggestFreeDays;

  bool get canStartEarlier => startMinutes - step >= earliestStart;
  bool get canStartLater => startMinutes + step <= latestStart;

  CalendarSettings earlier() => canStartEarlier ? copyWith(startMinutes: startMinutes - step) : this;
  CalendarSettings later() => canStartLater ? copyWith(startMinutes: startMinutes + step) : this;

  CalendarSettings copyWith({bool? enabled, String? calendarId, int? startMinutes, bool? suggestFreeDays}) =>
      CalendarSettings(
        enabled: enabled ?? this.enabled,
        calendarId: calendarId ?? this.calendarId,
        startMinutes: startMinutes ?? this.startMinutes,
        suggestFreeDays: suggestFreeDays ?? this.suggestFreeDays,
      );

  @override
  bool operator ==(Object other) =>
      other is CalendarSettings &&
      other.enabled == enabled &&
      other.calendarId == calendarId &&
      other.startMinutes == startMinutes &&
      other.suggestFreeDays == suggestFreeDays;

  @override
  int get hashCode => Object.hash(enabled, calendarId, startMinutes, suggestFreeDays);
}
