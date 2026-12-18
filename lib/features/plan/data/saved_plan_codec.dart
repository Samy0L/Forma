import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../domain/exercise.dart';
import '../domain/saved_plan.dart';
import '../domain/start_weight.dart';
import '../domain/weekday.dart';
import '../domain/weekly_plan.dart';

/// [SavedPlan] ↔ JSON. Enum-urile se scriu după nume; o valoare necunoscută face documentul
/// nevalid (îl păstrează `JsonDocumentStore` și aplicația pornește curat).
abstract final class SavedPlanCodec {
  /// Versiunea schemei documentului `plan.json`.
  static const int schemaVersion = 1;

  static JsonMap encode(SavedPlan plan) => {
    'input': _encodeInput(plan.input),
    'variant': plan.variant,
    'startedOn': formatDate(plan.startedOn),
    'monthlyReminder': plan.monthlyReminder,
    'photosLocalOnly': plan.photosLocalOnly,
  };

  static SavedPlan decode(JsonMap json) => SavedPlan(
    input: _decodeInput(json.object('input')),
    variant: json.integer('variant'),
    startedOn: json.date('startedOn'),
    monthlyReminder: json.boolean('monthlyReminder'),
    photosLocalOnly: json.boolean('photosLocalOnly'),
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
