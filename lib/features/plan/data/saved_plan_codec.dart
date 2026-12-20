import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../photos/domain/monthly_reminder.dart';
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
  static const int schemaVersion = 3;

  static final Map<int, JsonMigration> migrations = {
    1: (data) => {
      ...data,
      'replacements': {'permanent': <String, Object?>{}, 'nextTime': <Object?>[]},
    },
    2: (data) => {...data, 'reminderTime': ReminderTime.standard.format()},
  };

  static JsonMap encode(SavedPlan plan) => {
    'input': _encodeInput(plan.input),
    'variant': plan.variant,
    'startedOn': formatDate(plan.startedOn),
    'monthlyReminder': plan.monthlyReminder,
    'reminderTime': plan.reminderTime.format(),
    'photosLocalOnly': plan.photosLocalOnly,
    'replacements': _encodeReplacements(plan.replacements),
  };

  static SavedPlan decode(JsonMap json) => SavedPlan(
    input: _decodeInput(json.object('input')),
    variant: json.integer('variant'),
    startedOn: json.date('startedOn'),
    monthlyReminder: json.boolean('monthlyReminder'),
    reminderTime: _decodeTime(json.string('reminderTime')),
    photosLocalOnly: json.boolean('photosLocalOnly'),
    replacements: _decodeReplacements(json.object('replacements')),
  );

  static ReminderTime _decodeTime(String text) {
    try {
      return ReminderTime.parse(text);
    } on FormatException {
      throw StoreFormatException('ora reminderului „$text” nu e „HH:mm”');
    }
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
