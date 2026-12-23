import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../photos/domain/photo_schedule.dart';
import '../domain/exercise.dart';
import '../domain/plan_replacements.dart';
import '../domain/saved_plan.dart';
import '../domain/start_weight.dart';
import '../domain/weekday.dart';
import '../domain/weekly_plan.dart';
import 'session_key_codec.dart';

/// [SavedPlan] ↔ JSON. Enum-urile se scriu după nume; o valoare necunoscută face documentul
/// nevalid (îl păstrează `JsonDocumentStore` și aplicația pornește curat).
abstract final class SavedPlanCodec {
  /// Versiunea schemei documentului `plan.json`.
  ///
  /// 1: răspunsurile, varianta, data de start, opțiunile pentru poze.
  /// 2: + înlocuirile (`replacements`).
  /// 3: + ora reminderului lunar (`reminderTime`, „HH:mm”); planurile mai vechi primesc 09:00.
  /// 4: reminderul pentru poze vine la un interval de la ultimele poze, într-o zi a săptămânii:
  ///    `monthlyReminder` → `photoReminder`, + `photoInterval` și `photoDay` (planurile mai vechi
  ///    primesc 4 săptămâni și ziua de start a planului), fără `reminderTime`.
  /// 5: + sexul (`sex`) și accentul (`focus`); planurile mai vechi primesc „Prefer să nu spun” și
  ///    „Echilibrat”.
  /// 6: + exercițiile scoase din planurile noi în ziua creării planului (`retired`); planurile mai
  ///    vechi primesc o listă goală, deci rămân la fel.
  static const int schemaVersion = 6;

  static final Map<int, JsonMigration> migrations = {
    1: (data) => {
      ...data,
      'replacements': {'permanent': <String, Object?>{}, 'nextTime': <Object?>[]},
    },
    2: (data) => {...data, 'reminderTime': '09:00'},
    3: (data) {
      final next = {...data}..remove('reminderTime');
      next['photoReminder'] = next.remove('monthlyReminder');
      next['photoInterval'] = PhotoInterval.fourWeeks.name;
      next['photoDay'] = Weekday.of(data.date('startedOn')).name;
      return next;
    },
    4: (data) => {
      ...data,
      'input': {...data.object('input'), 'sex': Sex.unspecified.name, 'focus': TrainingFocus.balanced.name},
    },
    5: (data) => {...data, 'retired': <Object?>[]},
  };

  static JsonMap encode(SavedPlan plan) => {
    'input': _encodeInput(plan.input),
    'variant': plan.variant,
    'startedOn': formatDate(plan.startedOn),
    'photoReminder': plan.photoReminder,
    'photoInterval': plan.photoInterval.name,
    if (plan.photoDay case final day?) 'photoDay': day.name,
    'photosLocalOnly': plan.photosLocalOnly,
    'replacements': _encodeReplacements(plan.replacements),
    'retired': [
      for (final id in ExerciseId.values)
        if (plan.retired.contains(id)) id.name,
    ],
  };

  static SavedPlan decode(JsonMap json) => SavedPlan(
    input: _decodeInput(json.object('input')),
    variant: json.integer('variant'),
    startedOn: json.date('startedOn'),
    photoReminder: json.boolean('photoReminder'),
    photoInterval: json.enumValue('photoInterval', PhotoInterval.values),
    photoDay: json.enumOrNull('photoDay', Weekday.values),
    photosLocalOnly: json.boolean('photosLocalOnly'),
    replacements: _decodeReplacements(json.object('replacements')),
    retired: _decodeRetired(json['retired']),
  );

  /// Un id necunoscut (de la o versiune mai nouă) e ignorat: exercițiul oricum nu există aici.
  static Set<ExerciseId> _decodeRetired(Object? value) {
    if (value is! List) throw const StoreFormatException('retired nu e o listă');
    final byName = {for (final id in ExerciseId.values) id.name: id};
    return {for (final name in value) ?byName[name]};
  }

  static JsonMap _encodeSwaps(Map<ExerciseId, ExerciseId> swaps) {
    final sorted = [...swaps.entries]..sort((a, b) => a.key.index.compareTo(b.key.index));
    return {for (final MapEntry(:key, :value) in sorted) key.name: value.name};
  }

  static Map<ExerciseId, ExerciseId> _decodeSwaps(JsonMap json) => {
    for (final MapEntry(:key, :value) in json.entries)
      parseEnum(ExerciseId.values, key): parseEnum(ExerciseId.values, value),
  };

  static JsonMap _encodeReplacements(PlanReplacements r) => {
    'permanent': _encodeSwaps(r.permanent),
    'nextTime': [
      for (final MapEntry(:key, :value) in r.nextTime.entries)
        {'session': SessionKeyCodec.encode(key), 'swaps': _encodeSwaps(value)},
    ],
  };

  static PlanReplacements _decodeReplacements(JsonMap json) => PlanReplacements(
    permanent: _decodeSwaps(json.object('permanent')),
    nextTime: {
      for (final entry in json.list('nextTime'))
        SessionKeyCodec.decode(asObject(entry).object('session')): _decodeSwaps(asObject(entry).object('swaps')),
    },
  );

  static JsonMap _encodeInput(PlanInput input) {
    final strength = [...input.strength.entries]..sort((a, b) => a.key.index.compareTo(b.key.index));
    return {
      'goal': input.goal.name,
      'level': input.level.name,
      'sessionLength': input.sessionLength.name,
      'days': enumNames(input.days),
      'profile': input.profile.name,
      'equipment': enumNames(input.equipment),
      'strength': {
        for (final MapEntry(:key, :value) in strength)
          key.name: {'weightKg': value.weightKg, 'reps': value.reps, 'unknown': value.unknown},
      },
      'injuries': enumNames(input.injuries),
      'sex': input.sex.name,
      'focus': input.focus.name,
    };
  }

  static PlanInput _decodeInput(JsonMap json) {
    final strength = json.object('strength');
    return PlanInput(
      goal: json.enumValue('goal', Goal.values),
      level: json.enumValue('level', ExperienceLevel.values),
      sessionLength: json.enumValue('sessionLength', SessionLength.values),
      days: parseEnumSet(Weekday.values, json.list('days')),
      profile: json.enumValue('profile', EquipmentProfileKind.values),
      equipment: parseEnumSet(EquipmentType.values, json.list('equipment')),
      strength: {
        for (final MapEntry(:key, :value) in strength.entries)
          parseEnum(ExerciseId.values, key): _decodeStrength(value),
      },
      injuries: parseEnumSet(BodyArea.values, json.list('injuries')),
      sex: json.enumValue('sex', Sex.values),
      focus: json.enumValue('focus', TrainingFocus.values),
    );
  }

  static StrengthEntry _decodeStrength(Object? value) {
    if (value is! JsonMap) throw const StoreFormatException('forța de start nu e un obiect');
    return StrengthEntry(
      weightKg: value.number('weightKg'),
      reps: value.integer('reps'),
      unknown: value.boolean('unknown'),
    );
  }
}
