import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/domain/monthly_reminder.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/data/saved_plan_codec.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';

import '../../support/plan_fixtures.dart';

SavedPlan designSaved({DateTime? startedOn, int variant = 0}) => SavedPlan(
  input: designInput(injuries: {BodyArea.knee}),
  variant: variant,
  startedOn: startedOn ?? DateTime(2026, 12, 14),
  monthlyReminder: false,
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

    test('opțiunile pozelor și ora reminderului se salvează (schema 3)', () {
      final plan = designSavedPlan().copyWith(
        monthlyReminder: false,
        reminderTime: const ReminderTime(20, 30),
        photosLocalOnly: true,
      );
      final json = SavedPlanCodec.encode(plan);
      expect(SavedPlanCodec.schemaVersion, 3);
      expect(json['reminderTime'], '20:30');
      expect((json['monthlyReminder'], json['photosLocalOnly']), (false, true));
      final decoded = SavedPlanCodec.decode(json);
      expect(decoded.reminderTime, const ReminderTime(20, 30));
      expect((decoded.monthlyReminder, decoded.photosLocalOnly), (false, true));
      expect(SavedPlanCodec.encode(decoded.copyWith(monthlyReminder: true))['monthlyReminder'], isTrue);
      expect(SavedPlanCodec.encode(decoded), json);
    });

    test('un plan nou are reminderul pornit, la 09:00', () {
      final plan = designSavedPlan();
      expect((plan.monthlyReminder, plan.reminderTime), (true, ReminderTime.standard));
      expect(SavedPlanCodec.encode(plan)['reminderTime'], '09:00');
    });

    test('migrarea de la schema 2 adaugă ora reminderului: 09:00', () {
      final v2 = SavedPlanCodec.encode(designSaved())..remove('reminderTime');
      expect(() => SavedPlanCodec.decode(v2), throwsA(isA<StoreFormatException>()), reason: 'fără migrare');
      final migrated = SavedPlanCodec.migrations[2]!(v2);
      expect(SavedPlanCodec.decode(migrated).reminderTime, ReminderTime.standard);
    });

    test('o oră scrisă greșit face documentul nevalid', () {
      for (final time in ['9:00', '25:00', '', 'nouă']) {
        final json = SavedPlanCodec.encode(designSaved())..['reminderTime'] = time;
        expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()), reason: time);
      }
      final json = SavedPlanCodec.encode(designSaved())..['reminderTime'] = 900;
      expect(() => SavedPlanCodec.decode(json), throwsA(isA<StoreFormatException>()));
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
      JsonDocumentStore(
        directory: dir,
        name: 'plan',
        schemaVersion: SavedPlanCodec.schemaVersion,
        onIssue: issues.add,
      ),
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
