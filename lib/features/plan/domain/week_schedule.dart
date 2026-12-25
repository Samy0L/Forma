import '../../../core/time/clock.dart';
import 'weekly_plan.dart';

/// Ce a schimbat utilizatorul în program: „Mută pe altă zi” și „Sari peste”.
/// Stă doar pe telefon (`schedule.json`).
///
/// Zilele sunt date (la miezul nopții), iar cheile sunt mereu zilele din plan, nu cele mutate.
class ScheduleChanges {
  ScheduleChanges({Map<DateTime, DateTime> moves = const {}, Set<DateTime> skips = const {}})
    : moves = Map.unmodifiable({for (final e in moves.entries) dateOnly(e.key): dateOnly(e.value)}),
      skips = Set.unmodifiable({for (final d in skips) dateOnly(d)});

  static final ScheduleChanges none = ScheduleChanges();

  /// Ziua din plan → ziua nouă, în aceeași săptămână.
  final Map<DateTime, DateTime> moves;

  /// Zilele din plan marcate „Sari peste”. Rămân și după săptămâna lor: seria le folosește
  /// pentru pauze (`StreakStatus`).
  final Set<DateTime> skips;

  ScheduleChanges withMove(DateTime plannedOn, DateTime to) {
    final from = dateOnly(plannedOn);
    final target = dateOnly(to);
    return ScheduleChanges(
      moves: {
        for (final e in moves.entries)
          if (e.key != from) e.key: e.value,
        if (target != from) from: target,
      },
      skips: skips,
    );
  }

  ScheduleChanges withSkip(DateTime plannedOn) =>
      ScheduleChanges(moves: moves, skips: {...skips, dateOnly(plannedOn)});

  /// „Anulează” după „Sari peste”: ziua revine exact cum era (mutarea ei, dacă avea, rămâne).
  ScheduleChanges withoutSkip(DateTime plannedOn) =>
      ScheduleChanges(moves: moves, skips: {...skips}..remove(dateOnly(plannedOn)));

  /// Un plan nou („Refă planul”): mutările nu mai au sens (cheile sunt zilele planului vechi), iar
  /// săriturile de azi încolo nici ele. Săriturile trecute rămân, pentru serie.
  ScheduleChanges forNewPlan(DateTime today) {
    final day = dateOnly(today);
    return ScheduleChanges(skips: {for (final d in skips) if (d.isBefore(day)) d});
  }

  /// Mutările din săptămânile trecute nu mai contează; săriturile rămân.
  ScheduleChanges prunedBefore(DateTime today) {
    final monday = WeekSchedule.mondayOf(today);
    return ScheduleChanges(
      moves: {
        for (final e in moves.entries)
          if (!e.key.isBefore(monday)) e.key: e.value,
      },
      skips: skips,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ScheduleChanges &&
      other.moves.length == moves.length &&
      other.moves.entries.every((e) => moves[e.key] == e.value) &&
      other.skips.length == skips.length &&
      other.skips.containsAll(skips);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered([for (final e in moves.entries) Object.hash(e.key, e.value)]),
    Object.hashAllUnordered(skips),
  );
}

/// Starea unei zile de antrenament din săptămână.
enum SlotStatus {
  /// Azi sau mai târziu, nefăcută.
  planned,

  /// Un antrenament din plan făcut în ziua respectivă.
  done,

  /// A trecut fără antrenament și fără „Sari peste”. Nu decalează nimic.
  missed,

  /// „Sari peste”: sesiunea trece pe următoarea zi de antrenament.
  skipped,
}

/// O zi de antrenament din săptămână, după mutări și sărituri.
class ScheduleSlot {
  const ScheduleSlot({
    required this.plannedOn,
    required this.date,
    required this.status,
    this.session,
    this.skippedSession,
  });

  /// Ziua din plan (cheia mutărilor și a săriturilor).
  final DateTime plannedOn;

  /// Ziua în care e acum (după „Mută pe altă zi”).
  final DateTime date;
  final SlotStatus status;

  /// Sesiunea care revine zilei; `null` dacă ziua a fost sărită.
  final PlannedSession? session;

  /// La o zi sărită: sesiunea care ar fi fost azi și care trece pe ziua următoare.
  final PlannedSession? skippedSession;

  bool get isMoved => date != plannedOn;
}

/// Programul unei săptămâni (luni–duminică): zilele din plan, cu mutările și săriturile aplicate.
///
/// Ordinea sesiunilor din plan se păstrează mereu: zilele (după mutare) se iau în ordinea datei
/// și primesc, pe rând, sesiunile din plan. O zi sărită nu primește nimic, deci sesiunea ei trece
/// pe ziua următoare și restul se decalează; ce nu mai are zi până duminică e [dropped] (sărit,
/// nu ratat) și săptămâna următoare începe din nou cu prima sesiune. O zi ratată (trecută, fără
/// antrenament și fără „Sari peste”) își consumă sesiunea, ca până acum.
class WeekSchedule {
  const WeekSchedule._({required this.monday, required this.today, required this.slots, required this.dropped});

  /// [week] e orice zi din săptămână. [plannedDoneDays] sunt zilele cu antrenamente din plan
  /// (`WorkoutHistory.plannedDoneDays`): un „Antrenament în plus” nu bifează o zi din program.
  factory WeekSchedule.of({
    required WeeklyPlan plan,
    required ScheduleChanges changes,
    required DateTime week,
    required DateTime today,
    required Set<DateTime> plannedDoneDays,
  }) {
    final monday = mondayOf(week);
    final day = dateOnly(today);
    final sessions = [...plan.sessions]..sort((a, b) => a.day.index.compareTo(b.day.index));
    final days = [
      for (final s in sessions)
        (plannedOn: addDays(monday, s.day.index), date: changes.moves[addDays(monday, s.day.index)]),
    ];
    final ordered = [
      for (final d in days) (plannedOn: d.plannedOn, date: d.date ?? d.plannedOn),
    ]..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.plannedOn.compareTo(b.plannedOn);
      });

    final queue = [...sessions];
    final slots = <ScheduleSlot>[];
    for (final d in ordered) {
      if (changes.skips.contains(d.plannedOn)) {
        slots.add(ScheduleSlot(
          plannedOn: d.plannedOn,
          date: d.date,
          status: SlotStatus.skipped,
          skippedSession: queue.isEmpty ? null : queue.first,
        ));
        continue;
      }
      final session = queue.removeAt(0);
      final status = plannedDoneDays.contains(d.date)
          ? SlotStatus.done
          : d.date.isBefore(day)
          ? SlotStatus.missed
          : SlotStatus.planned;
      slots.add(ScheduleSlot(plannedOn: d.plannedOn, date: d.date, status: status, session: session));
    }
    return WeekSchedule._(monday: monday, today: day, slots: List.unmodifiable(slots), dropped: List.unmodifiable(queue));
  }

  final DateTime monday;
  final DateTime today;

  /// Zilele de antrenament, în ordinea datei.
  final List<ScheduleSlot> slots;

  /// Sesiunile rămase fără zi după sărituri: sărite, nu ratate.
  final List<PlannedSession> dropped;

  DateTime get sunday => addDays(monday, 6);

  bool get isCurrentWeek => !today.isBefore(monday) && !today.isAfter(sunday);

  ScheduleSlot? slotOn(DateTime date) {
    final day = dateOnly(date);
    for (final s in slots) {
      if (s.date == day) return s;
    }
    return null;
  }

  /// „Mută pe altă zi” și „Sari peste” merg doar la o zi nefăcută de azi încolo, din săptămâna
  /// curentă.
  bool canChange(ScheduleSlot slot) => isCurrentWeek && slot.status == SlotStatus.planned && !slot.date.isBefore(today);

  /// Ziua de azi, dacă a fost sărită („Ai sărit peste ziua asta”, AziSarit.dc.html). Se poate anula
  /// doar în ziua ei, până la miezul nopții; după aceea săritura rămâne.
  ScheduleSlot? get skippedToday {
    if (!isCurrentWeek) return null;
    for (final s in slots) {
      if (s.status == SlotStatus.skipped && s.date == today) return s;
    }
    return null;
  }

  /// Zilele pe care se poate muta [slot]: din săptămâna curentă, de azi încolo, fără altă zi
  /// de antrenament (nici una sărită).
  List<DateTime> moveTargets(ScheduleSlot slot) {
    if (!canChange(slot)) return const [];
    final taken = {for (final s in slots) s.date};
    return [
      for (var d = today; !d.isAfter(sunday); d = addDays(d, 1))
        if (!taken.contains(d)) d,
    ];
  }

  /// Prima zi cu o sesiune de făcut, de la [from] încolo; `null` dacă nu mai e niciuna săptămâna asta.
  ScheduleSlot? nextPlanned({DateTime? from}) {
    final start = dateOnly(from ?? today);
    for (final s in slots) {
      if (s.status == SlotStatus.planned && !s.date.isBefore(start)) return s;
    }
    return null;
  }

  static DateTime mondayOf(DateTime date) => addDays(dateOnly(date), -(date.weekday - DateTime.monday));

  static DateTime addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);
}
