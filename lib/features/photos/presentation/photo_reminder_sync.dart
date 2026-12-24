import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_provider.dart';
import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../data/reminder_notifications.dart';
import '../domain/photo_schedule.dart';
import 'photo_providers.dart';

/// Din ce se calculează data următoarelor poze (vezi [PhotoSchedule]). Un record, deci două
/// valori cu aceleași câmpuri sunt egale și nu reprogramează nimic.
typedef PhotoScheduleInputs = ({DateTime? lastSession, DateTime startedOn, PhotoInterval interval, Weekday day});

/// Intrările calendarului pozelor; `null` fără plan salvat sau cât timp pozele încă se citesc
/// (ziua ultimei sesiuni nu se știe încă). Dacă pozele nu pot fi citite, se numără de la start.
final photoScheduleInputsProvider = Provider<PhotoScheduleInputs?>((ref) {
  final plan = ref.watch(savedPlanProvider);
  if (plan == null) return null;
  final library = ref.watch(photoLibraryProvider);
  if (!library.hasValue && !library.hasError) return null;
  final days = ref.watch(photoSessionDaysProvider);
  final last = days.isEmpty ? null : days.last;
  return (
    lastSession: last,
    startedOn: plan.startedOn,
    interval: plan.photoInterval,
    day: PhotoSchedule.dayOf(chosen: plan.photoDay, lastSession: last, startedOn: plan.startedOn),
  );
});

/// Ziua următoarelor poze (cardul din Azi și din Comparator); `null` ca la [photoScheduleInputsProvider].
final nextPhotoDayProvider = Provider<DateTime?>((ref) {
  final inputs = ref.watch(photoScheduleInputsProvider);
  if (inputs == null) return null;
  ref.watch(currentDayProvider);
  return PhotoSchedule.nextDay(
    today: ref.watch(clockProvider)(),
    lastSession: inputs.lastSession,
    startedOn: inputs.startedOn,
    interval: inputs.interval,
    day: inputs.day,
  );
});

final reminderNotificationsProvider = Provider<ReminderNotifications>((ref) => LocalReminderNotifications());

/// Textele notificării în limba [l10n].
ReminderTexts reminderTexts(AppLocalizations l10n) => ReminderTexts(
  title: l10n.reminderNotificationTitle,
  body: l10n.reminderNotificationBody,
  channelName: l10n.reminderChannelName,
  channelDescription: l10n.reminderChannelDescription,
);

/// Programează reminderele pentru poze (sau le anulează). Cererile rulează pe rând, ca o anulare
/// și o programare să nu se amestece.
class PhotoReminderScheduler {
  PhotoReminderScheduler(this._notifications, this._clock);

  final ReminderNotifications _notifications;
  final Clock _clock;
  Future<void> _queue = Future.value();

  /// [inputs] `null` = fără reminder (fără plan sau reminder oprit).
  Future<void> apply(PhotoScheduleInputs? inputs, ReminderTexts texts) =>
      _queue = _queue.then((_) => _apply(inputs, texts));

  Future<void> _apply(PhotoScheduleInputs? inputs, ReminderTexts texts) async {
    try {
      if (inputs == null) {
        await _notifications.cancel();
      } else {
        final moments = PhotoSchedule.upcoming(
          _clock(),
          lastSession: inputs.lastSession,
          startedOn: inputs.startedOn,
          interval: inputs.interval,
          day: inputs.day,
        );
        await _notifications.replace(moments, texts);
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'forma',
          context: ErrorDescription('programarea reminderului pentru poze'),
        ),
      );
    }
  }
}

final photoReminderSchedulerProvider = Provider<PhotoReminderScheduler>(
  (ref) => PhotoReminderScheduler(ref.watch(reminderNotificationsProvider), ref.watch(clockProvider)),
);

/// Ține reminderele la zi: la pornirea aplicației, la o sesiune foto nouă și la orice schimbare a
/// reminderului, a intervalului, a zilei sau a limbii. Fără plan salvat nu e niciun reminder.
/// Cât timp pozele încă se citesc, rămân reminderele programate înainte.
final photoReminderSyncProvider = Provider<void>((ref) {
  final enabled = ref.watch(savedPlanProvider.select((plan) => plan?.photoReminder ?? false));
  final inputs = ref.watch(photoScheduleInputsProvider);
  if (enabled && inputs == null) return;
  final texts = reminderTexts(lookupAppLocalizations(ref.watch(localeProvider)));
  unawaited(ref.watch(photoReminderSchedulerProvider).apply(enabled ? inputs : null, texts));
});
