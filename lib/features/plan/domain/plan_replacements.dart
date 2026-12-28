import 'exercise.dart';
import 'exercise_catalog.dart';
import 'plan_generator.dart';
import 'session_key.dart';
import 'weekly_plan.dart';

/// Pentru cât timp e o înlocuire aleasă în afara antrenamentului.
enum ReplacementScope {
  /// „Doar azi” / „Doar data viitoare”: la următorul antrenament cu sesiunea respectivă.
  once,

  /// „Permanent în plan”.
  permanent,
}

/// Înlocuirile alese în Înlocuire (Inlocuire.dc.html), aplicate peste planul generat.
///
/// Cheile sunt exercițiile din planul generat; valorile, cele care le iau locul.
class PlanReplacements {
  const PlanReplacements({this.permanent = const {}, this.nextTime = const {}});

  static const PlanReplacements none = PlanReplacements();

  /// „Permanent în plan”: în toate sesiunile în care apare.
  final Map<ExerciseId, ExerciseId> permanent;

  /// „Doar azi” / „Doar data viitoare”: doar la următorul antrenament cu sesiunea respectivă.
  /// Se consumă când pornește acel antrenament.
  final Map<SessionKey, Map<ExerciseId, ExerciseId>> nextTime;

  bool get isEmpty => permanent.isEmpty && nextTime.isEmpty;

  /// Exercițiul din planul generat care stă în spatele lui [shown] (cel afișat acum).
  ExerciseId originalOf(ExerciseId shown, [SessionKey? session]) {
    final once = session == null ? null : nextTime[session];
    for (final map in [?once, permanent]) {
      for (final MapEntry(:key, :value) in map.entries) {
        if (value == shown) return key;
      }
    }
    return shown;
  }

  /// [shown] e înlocuit permanent cu [replacement]. O înlocuire înapoi la exercițiul generat
  /// o anulează.
  PlanReplacements withPermanent(ExerciseId shown, ExerciseId replacement) {
    final original = originalOf(shown);
    final next = {...permanent}..remove(original);
    if (replacement != original) next[original] = replacement;
    return PlanReplacements(permanent: next, nextTime: nextTime);
  }

  /// [shown] e înlocuit cu [replacement] doar la următorul antrenament cu [session].
  PlanReplacements withNextTime(SessionKey session, ExerciseId shown, ExerciseId replacement) {
    final current = {...?nextTime[session]};
    final original = originalOf(shown, session);
    current.remove(original);
    // Exercițiul pe care l-ar fi avut sesiunea fără înlocuirea de o dată.
    final usual = permanent[original] ?? original;
    if (replacement != usual) current[original] = replacement;
    final all = {...nextTime};
    if (current.isEmpty) {
      all.remove(session);
    } else {
      all[session] = current;
    }
    return PlanReplacements(permanent: permanent, nextTime: all);
  }

  /// Alegerea din Înlocuire, deschisă din Exercițiu pentru [shown] din [session].
  /// „Permanent” înlocuiește exercițiul din planul generat și anulează o înlocuire de o dată
  /// a lui în aceeași sesiune.
  PlanReplacements choose({
    required SessionKey session,
    required ExerciseId shown,
    required ExerciseId replacement,
    required ReplacementScope scope,
  }) {
    if (scope == ReplacementScope.once) return withNextTime(session, shown, replacement);
    final original = originalOf(shown, session);
    final once = {...?nextTime[session]}..remove(original);
    final all = {...nextTime};
    if (once.isEmpty) {
      all.remove(session);
    } else {
      all[session] = once;
    }
    return PlanReplacements(permanent: permanent, nextTime: all).withPermanent(original, replacement);
  }

  /// Antrenamentul cu [session] a pornit: înlocuirile de o dată nu mai sunt valabile.
  PlanReplacements consumeNextTime(SessionKey session) {
    if (!nextTime.containsKey(session)) return this;
    return PlanReplacements(permanent: permanent, nextTime: {...nextTime}..remove(session));
  }

  /// Planul cu înlocuirile aplicate. Dacă exercițiul nou e deja în sesiune, sesiunea respectivă
  /// rămâne cu exercițiul generat (nu repetăm un exercițiu în aceeași zi). La fel dacă exercițiul nou
  /// cere un aparat care nu e în echipamentul planului (ex. o cerință schimbată în catalog).
  WeeklyPlan apply(WeeklyPlan plan) {
    if (isEmpty) return plan;
    return plan.withSessions([
      for (final session in plan.sessions) applyTo(session, plan.input),
    ]);
  }

  PlannedSession applyTo(PlannedSession session, PlanInput input) {
    final once = nextTime[session.key] ?? const {};
    final ids = {for (final e in session.exercises) e.exercise.id};
    final exercises = <PlannedExercise>[];
    for (final planned in session.exercises) {
      final id = planned.exercise.id;
      final target = once[id] ?? permanent[id];
      if (target == null ||
          ids.contains(target) ||
          !ExerciseCatalog.byId(target).isAvailableWith(input.equipment)) {
        exercises.add(planned);
      } else {
        exercises.add(PlanGenerator.planExercise(ExerciseCatalog.byId(target), input));
        ids
          ..remove(id)
          ..add(target);
      }
    }
    return session.withExercises(exercises);
  }
}
