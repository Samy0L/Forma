import 'guided_workout.dart';

/// Cum anunțăm finalul pauzei dintre serii: cu aplicația deschisă, o vibrație scurtă la final;
/// cu aplicația în fundal (sau ecranul stins), o notificare programată la final.
abstract final class RestAlert {
  /// Peste cât trebuie să vibreze telefonul, cu aplicația deschisă; `null` dacă nu e pauză.
  static Duration? vibrationIn(GuidedWorkout workout, DateTime now) =>
      workout.isResting(now) ? workout.restEndsAt!.difference(now) : null;

  /// Când vine notificarea, dacă aplicația iese acum din prim-plan; `null` dacă nu e pauză
  /// (sau s-a terminat deja).
  static DateTime? notificationAt(GuidedWorkout workout, DateTime now) =>
      workout.isResting(now) ? workout.restEndsAt : null;
}
