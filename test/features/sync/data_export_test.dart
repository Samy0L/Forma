import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/nutrition/data/nutrition_codecs.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/data_export.dart';

import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  test('numele fișierului: forma-export-YYYY-MM-DD.json, cu data de pe telefon', () {
    expect(DataExport.fileName(DateTime(2026, 12, 22, 23, 59)), 'forma-export-2026-12-22.json');
    expect(DataExport.fileName(DateTime(2027, 1, 5)), 'forma-export-2027-01-05.json');
  });

  test('cele două secțiuni: din cont (neschimbată) și de pe telefon, fără poze', () {
    const codecs = AppHealthCodecs();
    final account = <String, Object?>{
      'profile': {'first_name': 'Ștefan', 'email': 'stefan@exemplu.ro'},
      'consents': [
        {'kind': 'terms', 'version': 't1', 'granted': true, 'at': '2026-12-01T10:00:00+00:00'},
      ],
      'plan': null,
      'schedule': null,
      'workouts': <Object?>[],
    };
    final plan = designSavedPlan();
    final workouts = [
      workoutOn(DateTime(2026, 12, 14, 18), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1'),
      workoutOn(DateTime(2026, 12, 16, 18), [exerciseLog(ExerciseId.legPress, weightKg: 42)], id: 'w2'),
    ];
    final export = DataExport.build(
      exportedAt: DateTime.utc(2026, 12, 22, 10),
      account: account,
      plan: plan,
      schedule: ScheduleChanges.none,
      workouts: workouts,
      nutrition: designNutrition(),
      nutritionJournal: designJournal(),
      codecs: codecs,
    );

    expect(export['format'], 'forma-export');
    expect(export['version'], 1);
    expect(export['exported_at'], '2026-12-22T10:00:00.000Z');
    expect(export['account'], same(account));
    final phone = export['phone']! as Map<String, Object?>;
    expect(phone['plan'], {'schema_version': codecs.planVersion, 'data': codecs.encodePlan(plan)});
    expect(phone['schedule'], {
      'schema_version': codecs.scheduleVersion,
      'data': codecs.encodeSchedule(ScheduleChanges.none),
    });
    final exported = phone['workouts']! as List<Object?>;
    expect(exported.map((w) => (w! as Map)['id']), ['w1', 'w2']);
    expect((exported.first! as Map)['data'], codecs.encodeWorkout(workouts.first));
    expect(phone['nutrition'], {
      'settings': {
        'schema_version': NutritionSettingsCodec.schemaVersion,
        'data': NutritionSettingsCodec.encode(designNutrition()),
      },
      'journal': {
        'schema_version': NutritionJournalCodec.schemaVersion,
        'data': NutritionJournalCodec.encode(designJournal()),
      },
    });
    expect(phone['progress_photos_included'], isFalse);

    // Fără plan pe telefon: `null`, nu o secțiune lipsă.
    final empty = DataExport.build(
      exportedAt: DateTime.utc(2026, 12, 22),
      account: account,
      plan: null,
      schedule: ScheduleChanges.none,
      workouts: const [],
      nutrition: null,
      nutritionJournal: NutritionJournal.empty,
      codecs: codecs,
    );
    expect((empty['phone']! as Map).containsKey('plan'), isTrue);
    expect((empty['phone']! as Map)['plan'], isNull);
    expect(((empty['phone']! as Map)['nutrition']! as Map)['settings'], isNull);
  });

  test('fișierul: JSON indentat, UTF-8, cu diacriticele ca litere', () {
    final bytes = DataExport.encode({
      'account': {
        'profile': {'first_name': 'Ștefan'},
      },
    });
    final text = utf8.decode(bytes);
    expect(text, contains('"first_name": "Ștefan"'));
    expect(text, contains('\n  "account"'));
    expect(jsonDecode(text), {
      'account': {
        'profile': {'first_name': 'Ștefan'},
      },
    });
  });
}
