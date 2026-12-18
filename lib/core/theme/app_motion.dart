import 'package:flutter/widgets.dart';

/// Durate și valori de mișcare comune.
abstract final class AppMotion {
  /// Tranziția stării apăsate și cât rămâne vizibilă cel puțin (o atingere scurtă
  /// trebuie să se vadă).
  static const Duration press = Duration(milliseconds: 100);

  /// Scalarea butonului primar apăsat.
  static const double pressScale = 0.98;

  /// [duration] sau zero când sistemul cere animații reduse (`MediaQuery.disableAnimations`).
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
