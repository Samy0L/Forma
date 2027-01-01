import 'dart:convert';
import 'dart:typed_data';

import '../../nutrition/data/nutrition_codecs.dart';
import '../../nutrition/domain/nutrition_journal.dart';
import '../../nutrition/domain/nutrition_settings.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../workout/domain/workout_log.dart';
import 'health_sync.dart';

/// „Exportă datele mele”: un fișier JSON cu două secțiuni.
///
/// - `account`: ce ține serverul despre cont (`export_my_data`): profilul, jurnalul acordurilor,
///   planul, programul, antrenamentele și nutriția sincronizate.
/// - `phone`: planul, programul, istoricul și nutriția de pe acest telefon, în aceeași formă (cu
///   `schema_version`).
///
/// Pozele de progres nu sunt în cont și nu intră în fișier (`progress_photos_included: false`).
abstract final class DataExport {
  static const String format = 'forma-export';
  static const int version = 1;
  static const String mimeType = 'application/json';

  /// `forma-export-2026-12-22.json` (data de pe telefon).
  static String fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'forma-export-${now.year}-${two(now.month)}-${two(now.day)}.json';
  }

  static JsonObject build({
    required DateTime exportedAt,
    required JsonObject account,
    required SavedPlan? plan,
    required ScheduleChanges schedule,
    required List<WorkoutLog> workouts,
    required NutritionSettings? nutrition,
    required NutritionJournal nutritionJournal,
    required HealthCodecs codecs,
  }) => {
    'format': format,
    'version': version,
    'exported_at': exportedAt.toUtc().toIso8601String(),
    'account': account,
    'phone': {
      'plan': plan == null ? null : {'schema_version': codecs.planVersion, 'data': codecs.encodePlan(plan)},
      'schedule': {'schema_version': codecs.scheduleVersion, 'data': codecs.encodeSchedule(schedule)},
      'workouts': [
        for (final w in workouts)
          {
            'id': w.id,
            'schema_version': codecs.workoutVersion,
            'started_at': w.startedAt.toUtc().toIso8601String(),
            'data': codecs.encodeWorkout(w),
          },
      ],
      'nutrition': {
        'settings': nutrition == null
            ? null
            : {
                'schema_version': NutritionSettingsCodec.schemaVersion,
                'data': NutritionSettingsCodec.encode(nutrition),
              },
        'journal': {
          'schema_version': NutritionJournalCodec.schemaVersion,
          'data': NutritionJournalCodec.encode(nutritionJournal),
        },
      },
      'progress_photos_included': false,
    },
  };

  /// JSON indentat, UTF-8 (diacriticele rămân litere, nu coduri).
  static Uint8List encode(JsonObject export) =>
      Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(export)));
}
