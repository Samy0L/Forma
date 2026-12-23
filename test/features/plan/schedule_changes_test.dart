import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/data/schedule_changes_codec.dart';
import 'package:forma/features/plan/data/schedule_changes_repository.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';

import '../../support/plan_fixtures.dart';

void main() {
  final mon = DateTime(2026, 12, 14);
  final tue = DateTime(2026, 12, 15);
  final wed = DateTime(2026, 12, 16);
  final fri = DateTime(2026, 12, 18);

  group('ScheduleChangesCodec', () {
    test('dus-întors', () {
      final changes = ScheduleChanges(moves: {wed: fri.add(const Duration(days: 1))}, skips: {mon, DateTime(2026, 11, 30)});
      final json = ScheduleChangesCodec.encode(changes);
      expect(json, {
        'moves': [
          {'from': '2026-12-16', 'to': '2026-12-19'},
        ],
        'skips': ['2026-11-30', '2026-12-14'],
      });
      expect(ScheduleChangesCodec.decode(json), changes);
    });

    test('gol și date greșite', () {
      expect(ScheduleChangesCodec.decode(const {}), ScheduleChanges.none);
      expect(() => ScheduleChangesCodec.decode(const {'skips': [3]}), throwsA(isA<StoreFormatException>()));
      expect(() => ScheduleChangesCodec.decode(const {'skips': ['2026-02-30']}), throwsA(isA<StoreFormatException>()));
    });
  });

  group('JsonScheduleChangesRepository', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('forma_schedule_'));
    tearDown(() => dir.delete(recursive: true));

    JsonScheduleChangesRepository repository() => JsonScheduleChangesRepository(
      JsonDocumentStore(directory: dir, name: 'schedule', schemaVersion: ScheduleChangesCodec.schemaVersion),
    );

    test('salvează, citește, șterge', () async {
      final changes = ScheduleChanges(moves: {mon: tue}, skips: {wed});
      expect(await repository().load(), isNull);
      await repository().save(changes);
      expect(await repository().load(), changes);
      await repository().clear();
      expect(await repository().load(), isNull);
    });
  });

  group('ScheduleController', () {
    ProviderContainer container({DateTime? now, ScheduleChanges? initial, ScheduleChangesRepository? repository}) {
      final c = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now ?? DateTime(2026, 12, 14, 9)),
          planRepositoryProvider.overrideWithValue(InMemoryPlanRepository()),
          initialSavedPlanProvider.overrideWithValue(designSavedPlan()),
          initialScheduleChangesProvider.overrideWithValue(initial),
          if (repository != null) scheduleChangesRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('Sari peste și Mută: salvate, iar programul se recalculează', () async {
      final repository = InMemoryScheduleChangesRepository();
      final c = container(repository: repository);
      final controller = c.read(scheduleChangesProvider.notifier);
      final week = c.read(currentWeekScheduleProvider)!;

      expect(await controller.skip(week.slotOn(mon)!), isTrue);
      expect(c.read(currentWeekScheduleProvider)!.slotOn(mon)!.status, SlotStatus.skipped);
      expect(await controller.move(c.read(currentWeekScheduleProvider)!.slotOn(wed)!, tue), isTrue);
      expect(c.read(currentWeekScheduleProvider)!.slotOn(tue)!.plannedOn, wed);
      expect(await repository.load(), ScheduleChanges(moves: {wed: tue}, skips: {mon}));
    });

    test('refuză zilele ocupate, trecute sau făcute', () async {
      final c = container(now: DateTime(2026, 12, 16, 9));
      final controller = c.read(scheduleChangesProvider.notifier);
      final week = c.read(currentWeekScheduleProvider)!;
      expect(await controller.skip(week.slotOn(mon)!), isFalse); // trecută
      expect(await controller.move(week.slotOn(wed)!, fri), isFalse); // ocupată
      expect(await controller.move(week.slotOn(wed)!, tue), isFalse); // înainte de azi
      expect(c.read(scheduleChangesProvider), ScheduleChanges.none);
    });

    test('la pornire, mutările din săptămânile trecute se uită', () {
      final c = container(
        now: DateTime(2026, 12, 22, 9),
        initial: ScheduleChanges(moves: {mon: tue}, skips: {wed}),
      );
      expect(c.read(scheduleChangesProvider), ScheduleChanges(skips: {wed}));
    });

    test('clear golește tot', () async {
      final repository = InMemoryScheduleChangesRepository(ScheduleChanges(skips: {mon}));
      final c = container(initial: ScheduleChanges(skips: {mon}), repository: repository);
      await c.read(scheduleChangesProvider.notifier).clear();
      expect(c.read(scheduleChangesProvider), ScheduleChanges.none);
      expect(await repository.load(), isNull);
    });
  });
}
