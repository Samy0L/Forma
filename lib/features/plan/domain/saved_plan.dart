import '../../../core/time/clock.dart';
import '../../photos/domain/monthly_reminder.dart';
import 'plan_generator.dart';
import 'plan_replacements.dart';
import 'weekly_plan.dart';

/// Planul ales la finalul onboarding-ului („Salvează și începe”).
///
/// Se salvează răspunsurile, nu planul generat: planul se reface din ele cu
/// [PlanGenerator] (aceleași răspunsuri și aceeași variantă dau același plan), apoi se aplică
/// înlocuirile.
class SavedPlan {
  const SavedPlan({
    required this.input,
    required this.variant,
    required this.startedOn,
    this.monthlyReminder = true,
    this.reminderTime = ReminderTime.standard,
    this.photosLocalOnly = false,
    this.replacements = PlanReplacements.none,
  });

  final PlanInput input;

  /// Varianta aleasă cu „Generează alt plan”.
  final int variant;

  /// Ziua în care a început planul (pentru „Săptămâna n din 8”).
  final DateTime startedOn;

  /// Opțiunile din Poze (și din „Setări reminder” în Comparator): reminderul lunar, ora lui
  /// și „doar pe acest telefon”.
  final bool monthlyReminder;
  final ReminderTime reminderTime;
  final bool photosLocalOnly;

  /// Exercițiile înlocuite din Înlocuire.
  final PlanReplacements replacements;

  /// Planul generat, cu înlocuirile aplicate.
  WeeklyPlan generate() => replacements.apply(PlanGenerator.generate(input, variant: variant));

  SavedPlan copyWith({
    bool? monthlyReminder,
    ReminderTime? reminderTime,
    bool? photosLocalOnly,
    PlanReplacements? replacements,
  }) => SavedPlan(
    input: input,
    variant: variant,
    startedOn: startedOn,
    monthlyReminder: monthlyReminder ?? this.monthlyReminder,
    reminderTime: reminderTime ?? this.reminderTime,
    photosLocalOnly: photosLocalOnly ?? this.photosLocalOnly,
    replacements: replacements ?? this.replacements,
  );

  SavedPlan withReplacements(PlanReplacements replacements) => copyWith(replacements: replacements);

  /// Săptămâna planului în care e [today]: 1 în primele 7 zile, apoi 2… până la
  /// [WeeklyPlan.totalWeeks] (rămâne acolo și după).
  int weekOn(DateTime today) {
    final days = daysBetween(startedOn, today);
    if (days < 0) return 1;
    final week = days ~/ 7 + 1;
    return week > WeeklyPlan.totalWeeks ? WeeklyPlan.totalWeeks : week;
  }
}
