import '../../../core/time/clock.dart';
import '../../photos/domain/photo_schedule.dart';
import 'exercise.dart';
import 'plan_generator.dart';
import 'plan_replacements.dart';
import 'weekday.dart';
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
    this.photoReminder = true,
    this.photoInterval = PhotoInterval.fourWeeks,
    this.photoDay,
    this.photosLocalOnly = false,
    this.replacements = PlanReplacements.none,
    this.retired = const {},
  });

  final PlanInput input;

  /// Varianta aleasă cu „Generează alt plan”.
  final int variant;

  /// Ziua în care a început planul (pentru „Săptămâna n din 8”).
  final DateTime startedOn;

  /// Opțiunile din Poze (și din „Setări reminder” în Comparator): reminderul pentru poze,
  /// intervalul, ziua săptămânii și „doar pe acest telefon”.
  final bool photoReminder;
  final PhotoInterval photoInterval;

  /// Ziua aleasă pentru poze; `null` = ziua ultimei sesiuni foto (sau a startului, fără poze),
  /// vezi [PhotoSchedule.dayOf].
  final Weekday? photoDay;
  final bool photosLocalOnly;

  /// Exercițiile înlocuite din Înlocuire.
  final PlanReplacements replacements;

  /// Exercițiile scoase din planurile noi în ziua creării planului. Le păstrăm aici ca planul să
  /// rămână același când serverul scoate alte exerciții, și cu sau fără internet.
  final Set<ExerciseId> retired;

  /// Planul generat, cu înlocuirile aplicate.
  WeeklyPlan generate() => replacements.apply(PlanGenerator.generate(input, variant: variant, retired: retired));

  SavedPlan copyWith({
    bool? photoReminder,
    PhotoInterval? photoInterval,
    Weekday? photoDay,
    bool? photosLocalOnly,
    PlanReplacements? replacements,
  }) => SavedPlan(
    input: input,
    variant: variant,
    startedOn: startedOn,
    photoReminder: photoReminder ?? this.photoReminder,
    photoInterval: photoInterval ?? this.photoInterval,
    photoDay: photoDay ?? this.photoDay,
    photosLocalOnly: photosLocalOnly ?? this.photosLocalOnly,
    replacements: replacements ?? this.replacements,
    retired: retired,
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
