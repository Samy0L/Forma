import 'package:intl/intl.dart';

import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../workout/domain/personal_records.dart';
import '../domain/today_summary.dart';

extension MuscleGroupL10n on MuscleGroup {
  /// Cu literă mică („picioare”): se folosește în liste.
  String label(AppLocalizations l) => switch (this) {
    MuscleGroup.legs => l.muscleGroupLegs,
    MuscleGroup.back => l.muscleGroupBack,
    MuscleGroup.chest => l.muscleGroupChest,
    MuscleGroup.shoulders => l.muscleGroupShoulders,
    MuscleGroup.arms => l.muscleGroupArms,
    MuscleGroup.abs => l.muscleGroupAbs,
  };
}

/// „Picioare, spate”.
String muscleGroupsLine(AppLocalizations l, List<MuscleGroup> groups) =>
    capitalize(groups.map((g) => g.label(l)).join(', '));

/// Prima literă mare („vineri, 18 decembrie” → „Vineri, 18 decembrie”).
String capitalize(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Prima literă mică („Presă piept” → „presă piept”), pentru nume în mijlocul propoziției.
String decapitalize(String text) => text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

/// „Vineri, 18 decembrie”.
String longDate(AppLocalizations l, DateTime date) => capitalize(DateFormat.MMMMEEEEd(l.localeName).format(date));

/// „decembrie” (ro) / „December” (en).
String monthName(AppLocalizations l, DateTime date) => DateFormat.MMMM(l.localeName).format(date);

/// „1 ianuarie”.
String dayAndMonth(AppLocalizations l, DateTime date) => DateFormat.MMMMd(l.localeName).format(date);

/// Ziua următoarelor poze: „duminică, 3 ianuarie” / „Sunday, January 3”. Spațiile din „3 ianuarie”
/// sunt nedespărțitoare, ca data să nu se rupă pe ecran îngust; rândul se poate rupe după virgulă.
String photoDayLabel(AppLocalizations l, DateTime date) => DateFormat.MMMMEEEEd(l.localeName)
    .format(date)
    .split(', ')
    .map((part) => part.replaceAll(' ', '\u00A0'))
    .join(', ');

/// „Sală” / „Acasă”.
String profileLabel(AppLocalizations l, EquipmentProfileKind profile) => switch (profile) {
  EquipmentProfileKind.gym => l.equipmentProfileGym,
  EquipmentProfileKind.home => l.equipmentProfileHome,
};

/// „45 min”.
String sessionLengthLabel(AppLocalizations l, SessionLength length) => l.minutesShort(length.minutes);

/// „presă piept 20 kg”, „împins umeri 2 × 8 kg”, „flotări 12 rep.”, „plank 45 s”.
String recordLabel(AppLocalizations l, PersonalRecord record) =>
    '${decapitalize(record.exercise.shortName(l))} ${recordValue(l, record.exercise, record.weightKg, record.amount)}';

/// Valoarea unui record: „20 kg”, „2 × 8 kg” (gantere), „12 rep.” sau „45 s” (greutatea corpului).
String recordValue(AppLocalizations l, ExerciseId id, double? weightKg, int amount) {
  final exercise = ExerciseCatalog.byId(id);
  if (weightKg != null) {
    return exercise.load == LoadKind.dumbbellPair ? l.weightKgPerHand(weightKg) : l.weightKg(weightKg);
  }
  return exercise.prescription.dose is HoldDose ? l.secondsShort(amount) : l.repsShort(amount);
}

/// „Azi”, „Mâine”, „Ieri” sau ziua săptămânii.
String whenLabel(AppLocalizations l, DateTime today, DateTime day) => switch (daysBetween(today, day)) {
  0 => l.todayWhenToday,
  1 => l.todayWhenTomorrow,
  -1 => l.todayWhenYesterday,
  _ => Weekday.of(day).label(l),
};
