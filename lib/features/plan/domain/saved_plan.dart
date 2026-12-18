import '../../../core/time/clock.dart';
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
    this.photosLocalOnly = false,
    this.replacements = PlanReplacements.none,
  });

  final PlanInput input;

  /// Varianta aleasă cu „Generează alt plan”.
  final int variant;

  /// Ziua în care a început planul (pentru „Săptămâna n din 8”).
  final DateTime startedOn;

  /// Opțiunile din Poze: reminderul lunar și „doar pe acest telefon”.
  final bool monthlyReminder;
  final bool photosLocalOnly;

  /// Exercițiile înlocuite din Înlocuire.
  final PlanReplacements replacements;

  /// Planul generat, cu înlocuirile aplicate.
  WeeklyPlan generate() => replacements.apply(PlanGenerator.generate(input, variant: variant));

  SavedPlan withReplacements(PlanReplacements replacements) => SavedPlan(
    input: input,
    variant: variant,
    startedOn: startedOn,
    monthlyReminder: monthlyReminder,
    photosLocalOnly: photosLocalOnly,
    replacements: replacements,
  );

  /// Săptămâna planului în care e [today]: 1 în primele 7 zile, apoi 2… până la
  /// [WeeklyPlan.totalWeeks] (rămâne acolo și după).
  int weekOn(DateTime today) {
    final days = daysBetween(startedOn, today);
    if (days < 0) return 1;
    final week = days ~/ 7 + 1;
    return week > WeeklyPlan.totalWeeks ? WeeklyPlan.totalWeeks : week;
  }
}
