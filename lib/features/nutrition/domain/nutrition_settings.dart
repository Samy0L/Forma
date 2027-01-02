import 'package:flutter/foundation.dart';

import 'nutrition_profile.dart';

/// Nutriția configurată: datele, scopul și comutatorul din Profil. Fără ea (`null`), nutriția n-a fost
/// pornită niciodată.
@immutable
class NutritionSettings {
  const NutritionSettings({required this.enabled, required this.body, required this.goal, required this.updatedAt});

  /// Oprită din Profil: nu se mai vede nicăieri, dar datele și jurnalul rămân pentru când e repornită.
  final bool enabled;
  final NutritionBody body;

  /// Scopul ales; ținta poate fi pe Menținere, dacă scopul nu mai e permis.
  final NutritionGoal goal;

  /// La două telefoane cu același cont câștigă cea mai nouă.
  final DateTime updatedAt;

  NutritionSettings copyWith({bool? enabled, NutritionBody? body, NutritionGoal? goal, required DateTime updatedAt}) =>
      NutritionSettings(
        enabled: enabled ?? this.enabled,
        body: body ?? this.body,
        goal: goal ?? this.goal,
        updatedAt: updatedAt,
      );
}
