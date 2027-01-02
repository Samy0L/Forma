import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../../onboarding/domain/onboarding_answers.dart' show Sex;
import '../domain/food.dart';
import '../domain/nutrition_journal.dart';
import '../domain/nutrition_profile.dart';
import '../domain/nutrition_settings.dart';

/// [NutritionSettings] ↔ JSON (`nutrition.json` și documentul `nutrition` din cont).
abstract final class NutritionSettingsCodec {
  static const int schemaVersion = 1;

  static JsonMap encode(NutritionSettings settings) => {
    'enabled': settings.enabled,
    'goal': settings.goal.name,
    'updatedAt': formatInstant(settings.updatedAt),
    'body': {
      'weightKg': settings.body.weightKg,
      'heightCm': settings.body.heightCm,
      'age': settings.body.age,
      'ageSetOn': formatDate(settings.body.ageSetOn),
      'sex': settings.body.sex.name,
      'activity': settings.body.activity.name,
    },
  };

  static NutritionSettings decode(JsonMap json) {
    final data = json.object('body');
    final body = NutritionBody(
      weightKg: data.number('weightKg'),
      heightCm: data.integer('heightCm'),
      age: data.integer('age'),
      ageSetOn: data.date('ageSetOn'),
      sex: data.enumValue('sex', Sex.values),
      activity: data.enumValue('activity', DailyActivity.values),
    );
    // Limitele se verifică și la citire: din date greșite nu se calculează o țintă.
    if (!body.isValid) throw const StoreFormatException('datele de nutriție sunt în afara limitelor');
    return NutritionSettings(
      enabled: json.boolean('enabled'),
      body: body,
      goal: json.enumValue('goal', NutritionGoal.values),
      updatedAt: json.instant('updatedAt'),
    );
  }
}

/// [NutritionJournal] ↔ JSON (`nutrition_journal.json`); câte o zi și în cont (`nutrition_days`).
abstract final class NutritionJournalCodec {
  static const int schemaVersion = 1;

  static JsonMap encode(NutritionJournal journal) => {
    'days': [
      for (final day in (journal.days.values.toList()..sort((a, b) => a.date.compareTo(b.date)))) encodeDay(day),
    ],
  };

  static NutritionJournal decode(JsonMap json) {
    final days = [for (final d in json.list('days')) decodeDay(asObject(d))];
    return NutritionJournal({for (final day in days) day.date: day});
  }

  static JsonMap encodeDay(NutritionDay day) => {
    'date': formatDate(day.date),
    'entries': [for (final e in day.entries) _encodeEntry(e)],
    if (day.deleted.isNotEmpty) 'deleted': day.deleted.toList()..sort(),
    if (day.target case final target?)
      'target': {
        'kcal': target.kcal,
        'protein': target.protein,
        'fat': target.fat,
        'carbs': target.carbs,
        'savedAt': formatInstant(target.savedAt),
      },
  };

  static NutritionDay decodeDay(JsonMap json) => NutritionDay(
    date: json.date('date'),
    entries: [for (final e in json.list('entries')) _decodeEntry(asObject(e))],
    deleted: {
      for (final id in json.listOrEmpty('deleted'))
        id is String ? id : throw const StoreFormatException('se aștepta un id'),
    },
    target: json.containsKey('target') ? _decodeTarget(json.object('target')) : null,
  );

  static DayTarget _decodeTarget(JsonMap json) => DayTarget(
    kcal: json.integer('kcal'),
    protein: json.integer('protein'),
    fat: json.integer('fat'),
    carbs: json.integer('carbs'),
    savedAt: json.instant('savedAt'),
  );

  static JsonMap _encodeEntry(JournalEntry e) => {
    'id': e.id,
    'food': e.foodId,
    'meal': e.meal.name,
    'unit': e.unit.name,
    'amount': e.amount,
    'grams': e.grams,
    'kcal': e.kcal,
    'protein': e.nutrients.protein,
    'fat': e.nutrients.fat,
    'carbs': e.nutrients.carbs,
    'addedAt': formatInstant(e.addedAt),
    if (e.updatedAt != e.addedAt) 'updatedAt': formatInstant(e.updatedAt),
  };

  static JournalEntry _decodeEntry(JsonMap json) {
    final addedAt = json.instant('addedAt');
    return JournalEntry(
      id: json.string('id'),
      foodId: json.string('food'),
      meal: json.enumValue('meal', Meal.values),
      unit: json.enumValue('unit', FoodUnit.values),
      amount: json.number('amount'),
      grams: json.number('grams'),
      nutrients: Nutrients(
        kcal: json.number('kcal'),
        protein: json.number('protein'),
        fat: json.number('fat'),
        carbs: json.number('carbs'),
      ),
      addedAt: addedAt,
      updatedAt: json.instantOrNull('updatedAt') ?? addedAt,
    );
  }
}
