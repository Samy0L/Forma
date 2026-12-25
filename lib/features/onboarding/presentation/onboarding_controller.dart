import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../plan/domain/exercise.dart';
import '../../plan/domain/plan_generator.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../workout/domain/workout_log.dart';
import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';
import '../domain/plan_redo.dart';
import '../domain/onboarding_answers.dart';

/// Răspunsurile din onboarding. Stau doar în memorie în etapa asta.
class OnboardingState {
  const OnboardingState({
    this.goal = Goal.strength,
    this.level = ExperienceLevel.some,
    this.sex = Sex.unspecified,
    this.focus = TrainingFocus.balanced,
    this.sessionLength = SessionLength.min45,
    this.injuries = const {},
    this.photos = const {},
    this.photosLocalOnly = false,
    this.photoReminder = true,
    this.activeProfile = EquipmentProfileKind.gym,
    this.equipment = const {},
    this.strength = const {},
    this.days = const {Weekday.monday, Weekday.wednesday, Weekday.friday},
    this.planVariant = 0,
    this.redo = false,
  });

  final Goal goal;
  final ExperienceLevel level;
  final Sex sex;
  final TrainingFocus focus;
  final SessionLength sessionLength;
  final Set<BodyArea> injuries;

  /// Pozele de start, doar în memorie (stocarea criptată vine într-o etapă separată).
  final Map<PhotoAngle, CapturedPhoto> photos;
  final bool photosLocalOnly;
  final bool photoReminder;

  final EquipmentProfileKind activeProfile;
  final Map<EquipmentProfileKind, List<EquipmentItem>> equipment;

  /// Ce a introdus utilizatorul în Forță. Exercițiile neatinse folosesc [initialStrength].
  final Map<ExerciseId, StrengthEntry> strength;
  final Set<Weekday> days;

  /// Crește la „Generează alt plan”.
  final int planVariant;

  /// „Refă planul” din Profil: pașii de la Scanare, cu valorile planului de acum. La salvare,
  /// pozele și setările lor rămân cele vechi (vezi [PlanRedo]).
  final bool redo;

  /// Aparatele profilului activ, în ordinea în care au fost găsite.
  List<EquipmentItem> get items => equipment[activeProfile] ?? const [];

  /// Doar aparatele confirmate intră în plan.
  Set<EquipmentType> get confirmedEquipment => {
    for (final item in items)
      if (item.isConfirmed) item.type,
  };

  bool get hasUnsureEquipment => items.any((i) => !i.isConfirmed);

  OnboardingState copyWith({
    Goal? goal,
    ExperienceLevel? level,
    Sex? sex,
    TrainingFocus? focus,
    SessionLength? sessionLength,
    Set<BodyArea>? injuries,
    Map<PhotoAngle, CapturedPhoto>? photos,
    bool? photosLocalOnly,
    bool? photoReminder,
    EquipmentProfileKind? activeProfile,
    Map<EquipmentProfileKind, List<EquipmentItem>>? equipment,
    Map<ExerciseId, StrengthEntry>? strength,
    Set<Weekday>? days,
    int? planVariant,
  }) => OnboardingState(
    redo: redo,
    goal: goal ?? this.goal,
    level: level ?? this.level,
    sex: sex ?? this.sex,
    focus: focus ?? this.focus,
    sessionLength: sessionLength ?? this.sessionLength,
    injuries: injuries ?? this.injuries,
    photos: photos ?? this.photos,
    photosLocalOnly: photosLocalOnly ?? this.photosLocalOnly,
    photoReminder: photoReminder ?? this.photoReminder,
    activeProfile: activeProfile ?? this.activeProfile,
    equipment: equipment ?? this.equipment,
    strength: strength ?? this.strength,
    days: days ?? this.days,
    planVariant: planVariant ?? this.planVariant,
  );
}

/// Valoarea de pornire a stepper-elor din Forță: greutatea implicită după sex ([DefaultLoad]), 10 repetări.
StrengthEntry initialStrength(Exercise exercise, [Sex sex = Sex.unspecified]) =>
    StrengthEntry(weightKg: DefaultLoad.of(exercise, sex), reps: 10);

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setGoal(Goal goal) => state = state.copyWith(goal: goal);

  void setLevel(ExperienceLevel level) => state = state.copyWith(level: level);

  /// Schimbă și valorile de pornire din Forță pe care utilizatorul nu le-a atins.
  void setSex(Sex sex) => state = state.copyWith(sex: sex);

  void setFocus(TrainingFocus focus) => state = state.copyWith(focus: focus);

  void setSessionLength(SessionLength length) => state = state.copyWith(sessionLength: length);

  void setInjuries(Set<BodyArea> injuries) => state = state.copyWith(injuries: {...injuries});

  // ── Poze ──────────────────────────────────────────────────────────────

  void setPhoto(PhotoAngle angle, CapturedPhoto photo) =>
      state = state.copyWith(photos: {...state.photos, angle: photo});

  /// După salvarea criptată (Plan → „Salvează și începe”) pozele nu mai stau în memorie.
  void clearPhotos() => state = state.copyWith(photos: const {});

  void setPhotosLocalOnly(bool value) => state = state.copyWith(photosLocalOnly: value);

  void setPhotoReminder(bool value) => state = state.copyWith(photoReminder: value);

  // ── Echipament ────────────────────────────────────────────────────────

  void setActiveProfile(EquipmentProfileKind profile) => state = state.copyWith(activeProfile: profile);

  /// Adaugă detectarea în profilul activ, dacă aparatul nu e deja în listă.
  /// Întoarce `true` dacă a fost adăugat.
  bool addDetection(Detection detection) {
    if (_covers(state.items, detection.type)) return false;
    _setItems([...state.items, detection.toItem()]);
    return true;
  }

  /// „Adaugă manual”: aparatul intră direct confirmat.
  void addEquipment(EquipmentType type) {
    if (_covers(state.items, type)) return;
    _setItems([...state.items, EquipmentItem.confirmed(type)]);
  }

  /// Confirmă aparatul [item] ca [type] (din foaia „Ce aparat e?”).
  void confirmEquipment(EquipmentItem item, EquipmentType type) {
    final items = state.items;
    final index = items.indexOf(item);
    if (index < 0) return;
    final others = [...items]..removeAt(index);
    final alreadyThere = others.any((i) => i.isConfirmed && i.type == type);
    _setItems([
      ...others.take(index),
      if (!alreadyThere) EquipmentItem.confirmed(type),
      ...others.skip(index),
    ]);
  }

  /// „Nu am acest aparat”.
  void removeEquipment(EquipmentItem item) => _setItems([...state.items]..remove(item));

  static bool _covers(List<EquipmentItem> items, EquipmentType type) =>
      items.any((i) => i.type == type || i.alternatives.contains(type));

  void _setItems(List<EquipmentItem> items) =>
      state = state.copyWith(equipment: {...state.equipment, state.activeProfile: List.unmodifiable(items)});

  // ── Forță, zile, plan ─────────────────────────────────────────────────

  void setStrength(ExerciseId id, StrengthEntry entry) =>
      state = state.copyWith(strength: {...state.strength, id: entry});

  void toggleDay(Weekday day) {
    final days = {...state.days};
    if (!days.remove(day)) days.add(day);
    state = state.copyWith(days: days);
  }

  void regeneratePlan() => state = state.copyWith(planVariant: state.planVariant + 1);

  /// „Refă planul”: răspunsurile planului de acum, cu greutățile atinse ca punct de plecare
  /// ([PlanRedo.strength]) și aparatele de acum, confirmate. Planul salvat nu se schimbă aici.
  void startRedo(SavedPlan current, WorkoutHistory history) {
    final input = current.input;
    state = OnboardingState(
      goal: input.goal,
      level: input.level,
      sex: input.sex,
      focus: input.focus,
      sessionLength: input.sessionLength,
      injuries: {...input.injuries},
      photosLocalOnly: current.photosLocalOnly,
      photoReminder: current.photoReminder,
      activeProfile: input.profile,
      equipment: {
        input.profile: List.unmodifiable([for (final type in input.equipment) EquipmentItem.confirmed(type)]),
      },
      strength: PlanRedo.strength(input, history),
      days: {...input.days},
      redo: true,
    );
  }
}

final onboardingProvider = NotifierProvider<OnboardingController, OnboardingState>(OnboardingController.new);

/// Exercițiile principale din Forță, după aparatele confirmate și accidentări.
final keyLiftsProvider = Provider<List<Exercise>>((ref) {
  final s = ref.watch(onboardingProvider);
  return PlanGenerator.keyLifts(equipment: s.confirmedEquipment, injuries: s.injuries);
});

/// Forța de start pe exercițiile principale: ce a introdus utilizatorul sau valorile de pornire.
final strengthEntriesProvider = Provider<Map<ExerciseId, StrengthEntry>>((ref) {
  final entered = ref.watch(onboardingProvider.select((s) => s.strength));
  final sex = ref.watch(onboardingProvider.select((s) => s.sex));
  return {
    for (final lift in ref.watch(keyLiftsProvider)) lift.id: entered[lift.id] ?? initialStrength(lift, sex),
  };
});

final planInputProvider = Provider<PlanInput>((ref) {
  final s = ref.watch(onboardingProvider);
  return PlanInput(
    goal: s.goal,
    level: s.level,
    sessionLength: s.sessionLength,
    days: s.days,
    profile: s.activeProfile,
    equipment: s.confirmedEquipment,
    strength: ref.watch(strengthEntriesProvider),
    injuries: s.injuries,
    sex: s.sex,
    focus: s.focus,
  );
});

/// Planul generat din răspunsuri; se reface la orice schimbare.
final generatedPlanProvider = Provider<WeeklyPlan>((ref) {
  final variant = ref.watch(onboardingProvider.select((s) => s.planVariant));
  return PlanGenerator.generate(ref.watch(planInputProvider), variant: variant);
});
