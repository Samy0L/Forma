import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/calendar/data/calendar_gateway.dart';
import 'package:forma/features/calendar/data/calendar_store_codec.dart';
import 'package:forma/features/calendar/data/calendar_store_repository.dart';
import 'package:forma/features/calendar/data/calendar_syncer.dart';
import 'package:forma/features/calendar/domain/calendar_events.dart';
import 'package:forma/features/calendar/domain/calendar_settings.dart';
import 'package:forma/features/calendar/domain/calendar_store.dart';
import 'package:forma/features/calendar/domain/free_days.dart';
import 'package:forma/features/calendar/presentation/calendar_controller.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';

import '../../support/plan_fixtures.dart';

void main() {
  const title = 'Forma · Antrenament';
  final friday = DateTime(2026, 12, 18);
  DateTime at(int month, int day, int hour, [int minute = 0]) => DateTime(2026, month, day, hour, minute);
  CalendarEventSpec spec(int month, int day, [int hour = 18]) =>
      CalendarEventSpec(date: DateTime(2026, month, day), start: at(month, day, hour), end: at(month, day, hour, 45));

  final enabled = CalendarStore(settings: const CalendarSettings(enabled: true, calendarId: 'personal'));

  group('CalendarSyncer', () {
    late InMemoryCalendarGateway gateway;
    setUp(() => gateway = InMemoryCalendarGateway(accessState: CalendarAccess.granted));

    Future<(CalendarStore, CalendarSyncStatus)> sync(CalendarStore store, List<CalendarEventSpec> desired) =>
        CalendarSyncer(gateway).sync(store: store, desired: desired, today: friday, title: title);

    test('oprit: nu atinge calendarul', () async {
      final (store, status) = await sync(CalendarStore.initial, [spec(12, 18)]);
      expect((status, store.events.length, gateway.writes), (CalendarSyncStatus.off, 0, 0));
    });

    test('prima sincronizare creează evenimentele, a doua nu mai scrie nimic', () async {
      final (first, status) = await sync(enabled, [spec(12, 18), spec(12, 21)]);
      expect(status, CalendarSyncStatus.synced);
      expect(first.events.map((e) => e.date), [friday, DateTime(2026, 12, 21)]);
      expect(gateway.events.values.map((e) => e.title).toSet(), {title});
      final writes = gateway.writes;
      final (second, _) = await sync(first, [spec(12, 18), spec(12, 21)]);
      expect(gateway.writes, writes);
      expect(second, first);
    });

    test('un eveniment șters de utilizator din calendar se pune la loc la următoarea schimbare', () async {
      final (first, _) = await sync(enabled, [spec(12, 18)]);
      gateway.events.clear();
      final (second, status) = await sync(first, [spec(12, 18, 19)]);
      expect(status, CalendarSyncStatus.synced);
      expect(gateway.events.values.single.spec, spec(12, 18, 19));
      expect(second.events.single.eventId, isNot(first.events.single.eventId));
    });

    test('fără acces: nimic nu se schimbă, evenimentele rămân ținute minte', () async {
      final (first, _) = await sync(enabled, [spec(12, 18)]);
      gateway.accessState = CalendarAccess.denied;
      final (second, status) = await sync(first, const []);
      expect(status, CalendarSyncStatus.noAccess);
      expect(second, first);
      gateway.accessState = CalendarAccess.writeOnly;
      expect((await sync(first, const [])).$2, CalendarSyncStatus.noAccess);
    });

    test('calendarul ales a dispărut sau nu se poate modifica', () async {
      gateway.removeCalendar('personal');
      expect((await sync(enabled, [spec(12, 18)])).$2, CalendarSyncStatus.calendarMissing);
      final readOnly = InMemoryCalendarGateway(
        accessState: CalendarAccess.granted,
        calendars: [const DeviceCalendarInfo(id: 'personal', name: 'Sărbători', readOnly: true)],
      );
      final (_, status) = await CalendarSyncer(readOnly).sync(store: enabled, desired: [spec(12, 18)], today: friday, title: title);
      expect(status, CalendarSyncStatus.readOnly);
    });

    test('alt calendar: evenimentele trec în cel nou', () async {
      final two = InMemoryCalendarGateway(
        accessState: CalendarAccess.granted,
        calendars: [const DeviceCalendarInfo(id: 'personal', name: 'Personal'), const DeviceCalendarInfo(id: 'work', name: 'Serviciu')],
      );
      final syncer = CalendarSyncer(two);
      final (first, _) = await syncer.sync(store: enabled, desired: [spec(12, 18)], today: friday, title: title);
      final moved = first.copyWith(settings: first.settings.copyWith(calendarId: 'work'));
      final (second, _) = await syncer.sync(store: moved, desired: [spec(12, 18)], today: friday, title: title);
      expect(two.events.values.single.calendarId, 'work');
      expect(second.events.single.calendarId, 'work');
    });

    test('„Oprește și șterge”: toate evenimentele Forma, și cele trecute', () async {
      final past = SyncedEvent(
        eventId: 'old',
        calendarId: 'personal',
        date: DateTime(2026, 12, 16),
        start: at(12, 16, 18),
        end: at(12, 16, 18, 45),
        title: title,
      );
      gateway.events['old'] = (calendarId: 'personal', spec: spec(12, 16), title: title);
      final (first, _) = await sync(enabled.copyWith(events: [past]), [spec(12, 18)]);
      expect(gateway.events, hasLength(2));
      final (stopped, status) = await CalendarSyncer(gateway).stop(first);
      expect((status, stopped.settings.enabled, stopped.events.length, gateway.events.length), (
        CalendarSyncStatus.off,
        false,
        0,
        0,
      ));
    });

    test('oprire fără acces: id-urile rămân, ca evenimentele să fie șterse altă dată', () async {
      final (first, _) = await sync(enabled, [spec(12, 18)]);
      gateway.accessState = CalendarAccess.denied;
      final (stopped, status) = await CalendarSyncer(gateway).stop(first);
      expect(status, CalendarSyncStatus.noAccess);
      expect(stopped.settings.enabled, isFalse);
      expect(stopped.events, first.events);
    });
  });

  group('CalendarStoreCodec', () {
    test('dus-întors', () {
      final store = CalendarStore(
        settings: const CalendarSettings(enabled: true, calendarId: 'c-1', startMinutes: 7 * 60 + 30, suggestFreeDays: true),
        events: [
          SyncedEvent(eventId: 'e1', calendarId: 'c-1', date: friday, start: at(12, 18, 7, 30), end: at(12, 18, 8, 15), title: title),
        ],
      );
      expect(CalendarStoreCodec.decode(CalendarStoreCodec.encode(store)), store);
      expect(CalendarStoreCodec.decode(CalendarStoreCodec.encode(CalendarStore.initial)), CalendarStore.initial);
    });

    test('ora în afara intervalului e refuzată', () {
      final json = CalendarStoreCodec.encode(CalendarStore.initial)..['startMinutes'] = 23 * 60;
      expect(() => CalendarStoreCodec.decode(json), throwsA(isA<StoreFormatException>()));
    });

    test('salvat pe disc', () async {
      final dir = await Directory.systemTemp.createTemp('forma_calendar_');
      addTearDown(() => dir.delete(recursive: true));
      final repository = JsonCalendarStoreRepository(
        JsonDocumentStore(directory: dir, name: 'calendar', schemaVersion: CalendarStoreCodec.schemaVersion),
      );
      await repository.save(enabled);
      expect(await repository.load(), enabled);
      await repository.clear();
      expect(await repository.load(), isNull);
    });
  });

  group('CalendarController', () {
    late InMemoryCalendarGateway gateway;
    late InMemoryCalendarStoreRepository repository;

    ProviderContainer container({DateTime? now, CalendarStore? initial}) {
      gateway = InMemoryCalendarGateway();
      repository = InMemoryCalendarStoreRepository(initial);
      final c = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now ?? at(12, 18, 9)),
          planRepositoryProvider.overrideWithValue(InMemoryPlanRepository()),
          initialSavedPlanProvider.overrideWithValue(designSavedPlan()),
          calendarGatewayProvider.overrideWithValue(gateway),
          calendarStoreRepositoryProvider.overrideWithValue(repository),
          initialCalendarStoreProvider.overrideWithValue(initial),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('accesul se cere, apoi sincronizarea pune 4 săptămâni de antrenamente', () async {
      final c = container();
      final controller = c.read(calendarProvider.notifier);
      expect(await controller.writableCalendars(), isEmpty); // fără acces
      expect(await controller.requestAccess(), CalendarAccess.granted);
      final calendars = await controller.writableCalendars();
      expect(await controller.enable(calendars.single.id), CalendarSyncStatus.synced);
      expect(gateway.events, hasLength(10));
      expect(c.read(calendarProvider).status, CalendarSyncStatus.synced);
      expect((await repository.load())!.events, hasLength(10));
    });

    test('ora schimbată mută toate evenimentele viitoare', () async {
      final c = container();
      final controller = c.read(calendarProvider.notifier);
      await controller.requestAccess();
      await controller.enable('personal');
      await controller.later();
      expect(gateway.events.values.map((e) => e.spec.start.hour * 60 + e.spec.start.minute).toSet(), {18 * 60 + 30});
      expect(gateway.events, hasLength(10));
    });

    test('Sari peste și Mută ajung singure în calendar', () async {
      final c = container();
      c.listen(calendarAutoSyncProvider, (_, _) {});
      final controller = c.read(calendarProvider.notifier);
      await controller.requestAccess();
      await controller.enable('personal');
      final week = c.read(currentWeekScheduleProvider)!;
      await c.read(scheduleChangesProvider.notifier).move(week.slotOn(friday)!, DateTime(2026, 12, 19));
      await controller.sync(); // așteaptă și sincronizarea pornită automat
      final dates = gateway.events.values.map((e) => e.spec.date).toSet();
      expect(dates.contains(DateTime(2026, 12, 19)), isTrue);
      expect(dates.contains(friday), isFalse);
      expect(gateway.events, hasLength(10));
    });

    test('titlul urmează limba aplicației', () async {
      final c = container();
      final controller = c.read(calendarProvider.notifier);
      await controller.requestAccess();
      await controller.enable('personal');
      c.read(localeProvider.notifier).set(AppLocales.en);
      await controller.sync();
      expect(gateway.events.values.map((e) => e.title).toSet(), {'Forma · Workout'});
    });

    test('„Resetează datele”: evenimentele se șterg și setările revin la început', () async {
      final c = container();
      final controller = c.read(calendarProvider.notifier);
      await controller.requestAccess();
      await controller.enable('personal');
      await controller.setSuggestFreeDays(true);
      await controller.reset();
      expect(gateway.events, isEmpty);
      expect(c.read(calendarProvider).store, CalendarStore.initial);
      expect(await repository.load(), isNull);
    });

    test('orele ocupate doar cu „Sugerează zile libere”, fără evenimentele Forma', () async {
      final c = container();
      final controller = c.read(calendarProvider.notifier);
      await controller.requestAccess();
      await controller.enable('personal');
      gateway.otherEvents.add(TimeRange(at(12, 20, 17, 30), at(12, 20, 19)));
      expect(await controller.availabilityThisWeek(), isNull);
      await controller.setSuggestFreeDays(true);
      final days = (await controller.availabilityThisWeek())!;
      expect(days.keys, [friday, DateTime(2026, 12, 19), DateTime(2026, 12, 20)]);
      expect(days[friday]!.freeAtWorkoutTime, isTrue); // evenimentul Forma de vineri nu contează
      expect(days[DateTime(2026, 12, 20)]!.freeAtWorkoutTime, isFalse);
    });
  });
}
