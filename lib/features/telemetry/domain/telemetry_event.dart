import '../../catalog/domain/exercise_key.dart';
import '../../community/domain/community.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/split_planner.dart';
import '../../workout/domain/extra_workout.dart';
import '../../workout/domain/workout_log.dart';

/// `workout_completed` dintr-un antrenament încheiat (terminat în Ghidat sau „Încheie” pe Azi).
TelemetryEvent workoutCompletedEvent(WorkoutLog log) => TelemetryEvent.workoutCompleted(
  sessionKind: log.session.kind,
  duration: log.activeTime,
  exercisesDone: log.exercises.where((e) => e.isDone).length,
  exercisesPlanned: log.exercises.length,
  setsDone: log.allLogs.fold(0, (sum, e) => sum + e.workSetCount),
  replacementsCount: log.exercises.where((e) => e.replacedFrom != null).length,
  warmup: log.warmup,
);

/// Ce media a arătat ecranul exercițiului.
enum GuideMedia { clip, mannequin, silhouette }

/// Secțiunile de progres.
enum ProgressSection { overview, records, comparator }

/// O sesiune sărită sau mutată.
enum RescheduleAction { skip, move }

/// Un eveniment trimis la PostHog: doar cele din lista aprobată (pasul 15, README).
///
/// Proprietățile sunt doar enum-uri (ca text), numere și da/nu. Fără email, telefon, nume,
/// localitate, grup, texte de mesaje, sex, vârstă, greutăți, zone cu durere sau poze. Fiecare
/// eveniment are o listă fixă de chei ([schema]); [isValid] o verifică înainte de trimitere.
final class TelemetryEvent {
  const TelemetryEvent._(this.name, this.properties);

  factory TelemetryEvent.appOpened({required bool hasPlan}) => TelemetryEvent._('app_opened', {'has_plan': hasPlan});

  factory TelemetryEvent.accountCreated() => const TelemetryEvent._('account_created', {});

  factory TelemetryEvent.planCreated({
    required bool firstPlan,
    required Goal goal,
    required ExperienceLevel level,
    required SessionLength sessionLength,
    required int daysPerWeek,
    required SplitKind split,
    required EquipmentProfileKind profile,
    required int equipmentCount,
    required TrainingFocus focus,
  }) => TelemetryEvent._('plan_created', {
    'first_plan': firstPlan,
    'goal': goal.name,
    'level': level.name,
    'session_length': sessionLength.minutes,
    'days_per_week': daysPerWeek,
    'split': split.name,
    'profile': profile.name,
    'equipment_count': equipmentCount,
    // Doar preferința de grupă musculară (balanced / lowerBody / upperBody), nu zone cu durere.
    'focus': focus.name,
  });

  factory TelemetryEvent.workoutStarted({
    required SessionKind sessionKind,
    required int exerciseCount,
    required bool rescheduled,
  }) => TelemetryEvent._('workout_started', {
    'session_kind': sessionKind.name,
    'exercise_count': exerciseCount,
    'rescheduled': rescheduled,
  });

  factory TelemetryEvent.workoutCompleted({
    required SessionKind sessionKind,
    required Duration duration,
    required int exercisesDone,
    required int exercisesPlanned,
    required int setsDone,
    required int replacementsCount,
    required WarmupStatus warmup,
  }) => TelemetryEvent._('workout_completed', {
    'session_kind': sessionKind.name,
    'duration_bucket': durationBucket(duration),
    'exercises_done': exercisesDone,
    'exercises_planned': exercisesPlanned,
    'sets_done': setsDone,
    'replacements_count': replacementsCount,
    'warmup': warmup.name,
  });

  /// Fără motivul înlocuirii: „disconfort” e o informație despre sănătate.
  factory TelemetryEvent.exerciseReplaced({
    required ExerciseId from,
    required ExerciseId to,
    required int optionRank,
  }) => TelemetryEvent._('exercise_replaced', {
    'from_exercise': ExerciseKey.of(from),
    'to_exercise': ExerciseKey.of(to),
    'option_rank': optionRank,
  });

  factory TelemetryEvent.sessionRescheduled({required RescheduleAction action, required SessionKind sessionKind}) =>
      TelemetryEvent._('session_rescheduled', {'action': action.name, 'session_kind': sessionKind.name});

  factory TelemetryEvent.extraWorkoutStarted({required ExtraWorkoutKind kind, required bool warningShown}) =>
      TelemetryEvent._('extra_workout_started', {'kind': kind.name, 'warning_shown': warningShown});

  factory TelemetryEvent.exerciseGuideOpened({required ExerciseId exercise, required GuideMedia media}) =>
      TelemetryEvent._('exercise_guide_opened', {'exercise': ExerciseKey.of(exercise), 'media': media.name});

  factory TelemetryEvent.progressOpened({required ProgressSection section}) =>
      TelemetryEvent._('progress_opened', {'section': section.name});

  factory TelemetryEvent.calendarSyncChanged({required bool enabled}) =>
      TelemetryEvent._('calendar_sync_changed', {'enabled': enabled});

  factory TelemetryEvent.communityOpened({required bool hasGroup}) =>
      TelemetryEvent._('community_opened', {'has_group': hasGroup});

  factory TelemetryEvent.communityMessageSent() => const TelemetryEvent._('community_message_sent', {});

  factory TelemetryEvent.communityMessageReported({required ReportReason reason}) =>
      TelemetryEvent._('community_message_reported', {'reason': reason.name});

  factory TelemetryEvent.groupRequested() => const TelemetryEvent._('group_requested', {});

  factory TelemetryEvent.dataExported() => const TelemetryEvent._('data_exported', {});

  factory TelemetryEvent.updateRequiredShown({required bool storeLink}) =>
      TelemetryEvent._('update_required_shown', {'store_link': storeLink});

  final String name;
  final Map<String, Object> properties;

  /// Proprietatea adăugată de client la fiecare eveniment.
  static const String languageKey = 'app_language';

  /// Evenimentele aprobate și cheile lor (pasul 15). README le descrie pe aceleași.
  static const Map<String, Set<String>> schema = {
    'app_opened': {'has_plan'},
    'account_created': {},
    'plan_created': {
      'first_plan',
      'goal',
      'level',
      'session_length',
      'days_per_week',
      'split',
      'profile',
      'equipment_count',
      'focus',
    },
    'workout_started': {'session_kind', 'exercise_count', 'rescheduled'},
    'workout_completed': {
      'session_kind',
      'duration_bucket',
      'exercises_done',
      'exercises_planned',
      'sets_done',
      'replacements_count',
      'warmup',
    },
    'exercise_replaced': {'from_exercise', 'to_exercise', 'option_rank'},
    'session_rescheduled': {'action', 'session_kind'},
    'extra_workout_started': {'kind', 'warning_shown'},
    'exercise_guide_opened': {'exercise', 'media'},
    'progress_opened': {'section'},
    'calendar_sync_changed': {'enabled'},
    'community_opened': {'has_group'},
    'community_message_sent': {},
    'community_message_reported': {'reason'},
    'group_requested': {},
    'data_exported': {},
    'update_required_shown': {'store_link'},
  };

  /// Valorile text permise: numele enum-urilor și cheile exercițiilor. Orice alt text e refuzat,
  /// ca să nu poată ajunge niciodată un text liber.
  static final Set<String> allowedTextValues = {
    for (final values in <List<Enum>>[
      Goal.values,
      ExperienceLevel.values,
      SplitKind.values,
      EquipmentProfileKind.values,
      TrainingFocus.values,
      SessionKind.values,
      WarmupStatus.values,
      RescheduleAction.values,
      ExtraWorkoutKind.values,
      GuideMedia.values,
      ProgressSection.values,
      ReportReason.values,
    ])
      for (final v in values) v.name,
    for (final id in ExerciseId.values) ExerciseKey.of(id),
    ...durationBuckets,
    'ro',
    'en',
  };

  static const List<String> durationBuckets = ['under_20', '20_40', '40_60', '60_plus'];

  static String durationBucket(Duration d) {
    final minutes = d.inMinutes;
    if (minutes < 20) return durationBuckets[0];
    if (minutes < 40) return durationBuckets[1];
    if (minutes < 60) return durationBuckets[2];
    return durationBuckets[3];
  }

  /// Numele e în listă, cheile sunt exact cele ale evenimentului, iar valorile sunt da/nu,
  /// numere întregi nenegative sau texte permise.
  static bool isValid(String name, Map<String, Object> properties) {
    final keys = schema[name];
    if (keys == null) return false;
    for (final MapEntry(:key, :value) in properties.entries) {
      if (key == languageKey) {
        if (value != 'ro' && value != 'en') return false;
        continue;
      }
      if (!keys.contains(key)) return false;
      final ok = switch (value) {
        bool() => true,
        int() => value >= 0 && value < 100000,
        String() => allowedTextValues.contains(value),
        _ => false,
      };
      if (!ok) return false;
    }
    return true;
  }

  @override
  String toString() => 'TelemetryEvent($name, $properties)';
}

/// Proprietățile implicite ale SDK-ului PostHog care pot rămâne: sistemul, versiunea aplicației,
/// tipul dispozitivului și cele tehnice. Restul (numele dispozitivului, modelul, producătorul,
/// operatorul, fusul orar, limba telefonului, mărimea ecranului etc.) se scot înainte de trimitere.
abstract final class PostHogProperties {
  static const Set<String> allowedSystem = {
    r'$os',
    r'$os_name',
    r'$os_version',
    r'$app_version',
    r'$app_build',
    r'$app_name',
    r'$app_namespace',
    r'$device_type',
    r'$lib',
    r'$lib_version',
    r'$geoip_disable',
    r'$process_person_profile',
    r'$session_id',
    r'$is_emulator',
  };

  /// Păstrează proprietățile evenimentului ([TelemetryEvent.schema] + limba) și doar sistemele din
  /// [allowedSystem]. Întoarce o hartă nouă.
  static Map<String, Object> filter(String event, Map<String, Object> properties) {
    final own = {...?TelemetryEvent.schema[event], TelemetryEvent.languageKey};
    return {
      for (final MapEntry(:key, :value) in properties.entries)
        if (allowedSystem.contains(key) || own.contains(key)) key: value,
    };
  }
}
