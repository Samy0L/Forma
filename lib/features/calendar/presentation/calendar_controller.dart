import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_provider.dart';
import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../data/calendar_gateway.dart';
import '../data/calendar_store_repository.dart';
import '../data/calendar_syncer.dart';
import '../domain/calendar_events.dart';
import '../domain/calendar_settings.dart';
import '../domain/calendar_store.dart';
import '../domain/free_days.dart';

/// Ce s-a citit din `calendar.json` la pornire.
final initialCalendarStoreProvider = Provider<CalendarStore?>((ref) => null);

/// Calendarul: ce știe Forma ([store]) și rezultatul ultimei sincronizări.
class CalendarState {
  const CalendarState({required this.store, this.status});

  final CalendarStore store;

  /// `null` până la prima sincronizare din sesiunea asta.
  final CalendarSyncStatus? status;

  CalendarSettings get settings => store.settings;
}

/// „Setări calendar” și sincronizarea. Ecranele vin la pasul 7.
///
/// Accesul la calendar se cere doar când utilizatorul pornește sincronizarea ([requestAccess],
/// după ecranul cu explicația). Sincronizările rulează pe rând.
class CalendarController extends Notifier<CalendarState> {
  Future<void> _queue = Future.value();

  @override
  CalendarState build() => CalendarState(store: ref.read(initialCalendarStoreProvider) ?? CalendarStore.initial);

  CalendarGateway get _gateway => ref.read(calendarGatewayProvider);

  Future<CalendarAccess> access() => _gateway.access();

  /// Dialogul sistemului (acces complet).
  Future<CalendarAccess> requestAccess() => _gateway.requestAccess();

  Future<void> openSettings() => _gateway.openSettings();

  /// Calendarele în care se poate scrie; goală fără acces.
  Future<List<DeviceCalendarInfo>> writableCalendars() async {
    if (await _gateway.access() != CalendarAccess.granted) return const [];
    try {
      return [for (final c in await _gateway.calendars()) if (!c.readOnly) c];
    } on CalendarUnavailable {
      return const [];
    }
  }

  /// Pornește sincronizarea în [calendarId] (după ce accesul a fost dat).
  Future<CalendarSyncStatus> enable(String calendarId) async {
    await _saveSettings(state.settings.copyWith(enabled: true, calendarId: calendarId));
    ref.read(telemetryProvider).track(TelemetryEvent.calendarSyncChanged(enabled: true));
    return sync();
  }

  /// Alt calendar: evenimentele se mută (se șterg din cel vechi și se creează în cel nou).
  Future<CalendarSyncStatus> chooseCalendar(String calendarId) async {
    await _saveSettings(state.settings.copyWith(calendarId: calendarId));
    return sync();
  }

  Future<CalendarSyncStatus> earlier() async {
    await _saveSettings(state.settings.earlier());
    return sync();
  }

  Future<CalendarSyncStatus> later() async {
    await _saveSettings(state.settings.later());
    return sync();
  }

  /// „Sugerează zile libere”.
  Future<void> setSuggestFreeDays(bool on) => _saveSettings(state.settings.copyWith(suggestFreeDays: on));

  /// Aduce calendarul la zi cu programul (de azi, 4 săptămâni).
  Future<CalendarSyncStatus> sync() => _enqueue(() async {
    final plan = ref.read(savedWeeklyPlanProvider);
    final now = ref.read(clockProvider)();
    final store = state.store;
    final desired = plan == null
        ? const <CalendarEventSpec>[]
        : CalendarPlanner.events(
            plan: plan,
            changes: ref.read(scheduleChangesProvider),
            today: now,
            startMinutes: store.settings.startMinutes,
          );
    final (next, status) = await CalendarSyncer(_gateway).sync(
      store: store,
      desired: desired,
      today: now,
      title: lookupAppLocalizations(ref.read(localeProvider)).calendarEventTitle,
    );
    await _persist(next, status);
    return status;
  });

  /// „Oprește și șterge evenimentele Forma”.
  Future<CalendarSyncStatus> stop() => _enqueue(() async {
    final (next, status) = await CalendarSyncer(_gateway).stop(state.store);
    await _persist(next, status);
    ref.read(telemetryProvider).track(TelemetryEvent.calendarSyncChanged(enabled: false));
    return status;
  });

  /// „Resetează datele”: oprește sincronizarea, șterge evenimentele Forma și revine la setările
  /// inițiale. Id-urile evenimentelor care n-au putut fi șterse (fără acces) rămân ținute minte.
  Future<void> reset() => _enqueue(() async {
    final (stopped, _) = await CalendarSyncer(_gateway).stop(state.store);
    final next = CalendarStore(events: stopped.events);
    state = CalendarState(store: next);
    final repository = ref.read(calendarStoreRepositoryProvider);
    if (next.events.isEmpty) {
      await repository.clear();
    } else {
      await repository.save(next);
    }
    return CalendarSyncStatus.off;
  });

  /// Orele ocupate din zilele rămase ale săptămânii, pentru „Mută pe altă zi”; `null` dacă
  /// „Sugerează zile libere” e oprit sau calendarul nu poate fi citit.
  Future<Map<DateTime, DayAvailability>?> availabilityThisWeek() async {
    final settings = state.settings;
    final plan = ref.read(savedWeeklyPlanProvider);
    if (!settings.suggestFreeDays || plan == null) return null;
    final today = dateOnly(ref.read(clockProvider)());
    final end = WeekSchedule.addDays(WeekSchedule.mondayOf(today), 7);
    try {
      if (await _gateway.access() != CalendarAccess.granted) return null;
      final busy = await _gateway.busy(today, end, ownEventIds: {for (final e in state.store.events) e.eventId});
      return {
        for (var d = today; d.isBefore(end); d = WeekSchedule.addDays(d, 1))
          d: DayAvailability.of(
            date: d,
            busy: busy,
            startMinutes: settings.startMinutes,
            duration: Duration(minutes: plan.input.sessionLength.minutes),
          ),
      };
    } on CalendarUnavailable {
      return null;
    }
  }

  Future<CalendarSyncStatus> _enqueue(Future<CalendarSyncStatus> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result.catchError((Object error, StackTrace stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('calendarul')),
      );
      state = CalendarState(store: state.store, status: CalendarSyncStatus.failed);
      return CalendarSyncStatus.failed;
    });
  }

  Future<void> _saveSettings(CalendarSettings settings) => _persist(state.store.copyWith(settings: settings), state.status);

  Future<void> _persist(CalendarStore store, CalendarSyncStatus? status) async {
    state = CalendarState(store: store, status: status);
    try {
      await ref.read(calendarStoreRepositoryProvider).save(store);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'forma',
          context: ErrorDescription('salvarea setărilor de calendar'),
        ),
      );
    }
  }
}

final calendarProvider = NotifierProvider<CalendarController, CalendarState>(CalendarController.new);

/// Ține calendarul la zi: la pornire și la orice schimbare a planului, a programului (Mută,
/// Sari peste) sau a limbii (titlul). Setările își fac singure sincronizarea.
final calendarAutoSyncProvider = Provider<void>((ref) {
  ref.watch(savedWeeklyPlanProvider);
  ref.watch(scheduleChangesProvider);
  ref.watch(localeProvider);
  if (!ref.read(calendarProvider).settings.enabled) return;
  unawaited(ref.read(calendarProvider.notifier).sync());
});
