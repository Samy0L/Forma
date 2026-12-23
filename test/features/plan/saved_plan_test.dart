import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/data/saved_plan_codec.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/weekday.dart';

import '../../support/plan_fixtures.dart';

SavedPlan designSaved({DateTime? startedOn, int variant = 0}) => SavedPlan(
  input: designInput(injuries: {BodyArea.knee}),
  variant: variant,
  startedOn: startedOn ?? DateTime(2026, 12, 14),
  photoReminder: false,
  photosLocalOnly: true,
);

void main() {
  group('SavedPlanCodec', () {
    test('codificare → decodificare → codificare dă același JSON', () {
      final json = SavedPlanCodec.encode(designSaved(variant: 2));
      expect(SavedPlanCodec.encode(SavedPlanCodec.decode(json)), json);
    });

    test('forma documentului e stabilă și lizibilă', () {
      final json = SavedPlanCodec.encode(designSaved());
      expect(json['startedOn'], '2026-12-14');
      final input = json['input']! as Map<String, Object?>;
      expect(input['days'], ['monday', 'wednesday', 'friday']);
      expect(input['injuries'], ['knee']);
      expect((input['strength']! as Map)['dumbbellShoulderPress'], {'weightKg': 6.0, 'reps': 10, 'unknown': true});
    });

    test('planul refăcut din document e același cu cel generat din răspunsuri', () {
      final saved = SavedPlanCodec.decode(SavedPlanCodec.encode(designSaved(variant: 1)));
      final original = PlanGenerator.generate(designSaved().input, variant: 1);
      String describe(Iterable<Object> sessions) => sessions.map((s) => s.toString()).join('|');
      expect(
        describe(saved.generate().sessions.expand((s) => s.exercises)),
        describe(original.sessions.expand((s) => s.exercises)),
      );
    });

    test('o valoare necunoscută face documentul nevalid', () {
      final json = SavedPlanCodec.encode(designSaved());
      (json['input']! as Map<String, Object?>)['goal'] = 'fly';
      expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()));
    });

    test('sexul și accentul se salvează (schema 5)', () {
      final plan = designSavedPlan(
        input: designInput(sex: Sex.female, focus: TrainingFocus.upperBody),
      );
      final json = SavedPlanCodec.encode(plan);
      expect(SavedPlanCodec.schemaVersion, greaterThanOrEqualTo(5));
      final input = json['input']! as Map<String, Object?>;
      expect((input['sex'], input['focus']), ('female', 'upperBody'));
      final decoded = SavedPlanCodec.decode(json);
      expect((decoded.input.sex, decoded.input.focus), (Sex.female, TrainingFocus.upperBody));
      input['sex'] = 'other';
      expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()));
    });

    test('migrarea 4 → 5: planurile vechi primesc „Prefer să nu spun” și „Echilibrat”', () {
      final json = SavedPlanCodec.encode(designSavedPlan());
      final old = {
        ...json,
        'input': {...(json['input']! as Map<String, Object?>)}
          ..remove('sex')
          ..remove('focus'),
      };
      final migrated = SavedPlanCodec.migrations[4]!(old);
      final decoded = SavedPlanCodec.decode(migrated);
      expect((decoded.input.sex, decoded.input.focus), (Sex.unspecified, TrainingFocus.balanced));
    });

    test('opțiunile pozelor, intervalul și ziua se salvează', () {
      final plan = designSavedPlan().copyWith(
        photoReminder: false,
        photoInterval: PhotoInterval.twoWeeks,
        photoDay: Weekday.sunday,
        photosLocalOnly: true,
      );
      final json = SavedPlanCodec.encode(plan);
      expect((json['photoInterval'], json['photoDay']), ('twoWeeks', 'sunday'));
      expect((json['photoReminder'], json['photosLocalOnly']), (false, true));
      expect(json.containsKey('reminderTime'), isFalse);
      final decoded = SavedPlanCodec.decode(json);
      expect((decoded.photoInterval, decoded.photoDay), (PhotoInterval.twoWeeks, Weekday.sunday));
      expect((decoded.photoReminder, decoded.photosLocalOnly), (false, true));
      expect(SavedPlanCodec.encode(decoded.copyWith(photoReminder: true))['photoReminder'], isTrue);
      expect(SavedPlanCodec.encode(decoded), json);
    });

    test('un plan nou: reminderul pornit, la 4 săptămâni, ziua după ultimele poze (nealeasă)', () {
      final plan = designSavedPlan();
      expect((plan.photoReminder, plan.photoInterval, plan.photoDay), (true, PhotoInterval.fourWeeks, null));
      final json = SavedPlanCodec.encode(plan);
      expect(json['photoInterval'], 'fourWeeks');
      expect(json.containsKey('photoDay'), isFalse);
      expect(SavedPlanCodec.decode(json).photoDay, isNull);
    });

    test('migrarea de la schema 3: 4 săptămâni și ziua de start a planului, fără ora reminderului', () {
      final v3 = SavedPlanCodec.encode(designSaved().copyWith(photoReminder: false))
        ..remove('photoInterval')
        ..remove('photoDay')
        ..remove('photoReminder')
        ..['monthlyReminder'] = false
        ..['reminderTime'] = '20:30';
      expect(() => SavedPlanCodec.decode(v3), throwsA(isA<StoreFormatException>()), reason: 'fără migrare');
      final migrated = SavedPlanCodec.migrations[3]!(v3);
      expect(migrated.containsKey('reminderTime'), isFalse);
      expect(migrated.containsKey('monthlyReminder'), isFalse);
      final plan = SavedPlanCodec.decode(migrated);
      expect((plan.photoReminder, plan.photoInterval, plan.photoDay), (false, PhotoInterval.fourWeeks, Weekday.monday));
    });

    test('din schema 2 trece prin ambele migrări', () {
      final v2 = SavedPlanCodec.encode(designSaved(startedOn: DateTime(2026, 12, 20)))
        ..remove('photoInterval')
        ..remove('photoReminder')
        ..['monthlyReminder'] = true;
      final plan = SavedPlanCodec.decode(SavedPlanCodec.migrations[3]!(SavedPlanCodec.migrations[2]!(v2)));
      expect((plan.photoReminder, plan.photoInterval, plan.photoDay), (true, PhotoInterval.fourWeeks, Weekday.sunday));
    });

    test('un interval sau o zi necunoscută face documentul nevalid', () {
      for (final (key, value) in [('photoInterval', 'monthly'), ('photoDay', 'someday'), ('photoInterval', 4)]) {
        final json = SavedPlanCodec.encode(designSaved())..[key] = value;
        expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()), reason: '$key: $value');
      }
    });
  });

  group('săptămâna planului', () {
    final plan = designSaved(startedOn: DateTime(2026, 12, 14));

    test('prima săptămână sunt primele 7 zile, de la ziua de start', () {
      expect(plan.weekOn(DateTime(2026, 12, 14, 8)), 1);
      expect(plan.weekOn(DateTime(2026, 12, 20, 23, 59)), 1);
      expect(plan.weekOn(DateTime(2026, 12, 21)), 2);
    });

    test('rămâne la 8 după finalul planului; înainte de start e 1', () {
      expect(plan.weekOn(DateTime(2027, 2, 7)), 8);
      expect(plan.weekOn(DateTime(2027, 6, 1)), 8);
      expect(plan.weekOn(DateTime(2026, 12, 1)), 1);
    });

    test('trecerea la ora de vară nu mută săptămâna', () {
      final spring = designSaved(startedOn: DateTime(2027, 3, 22));
      expect(spring.weekOn(DateTime(2027, 3, 29)), 2);
      expect(spring.weekOn(DateTime(2027, 4, 4, 23)), 2);
    });
  });

  group('JsonPlanRepository', () {
    late Directory dir;
    late List<StoreReadIssue> issues;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('forma_plan_');
      issues = [];
    });

    tearDown(() => dir.delete(recursive: true));

    JsonPlanRepository repository() => JsonPlanRepository(
      JsonDocumentStore(directory: dir, name: 'plan', schemaVersion: SavedPlanCodec.schemaVersion, onIssue: issues.add),
    );

    test('salvează, citește și șterge planul', () async {
      expect(await repository().load(), isNull);
      await repository().save(designSaved(variant: 3));
      final loaded = await repository().load();
      expect(loaded, isNotNull);
      expect(SavedPlanCodec.encode(loaded!), SavedPlanCodec.encode(designSaved(variant: 3)));

      await repository().clear();
      expect(await repository().load(), isNull);
    });

    test('un plan.json stricat nu oprește aplicația: copia rămâne, citirea dă null', () async {
      await repository().save(designSaved());
      final file = File('${dir.path}${Platform.pathSeparator}plan.json');
      await file.writeAsString((await file.readAsString()).replaceFirst('"monday"', '"lunea"'));

      expect(await repository().load(), isNull);
      expect(issues, hasLength(1));
      expect(await file.exists(), isFalse);
      expect(await issues.single.backup!.readAsString(), contains('"lunea"'));
    });
  });
}
