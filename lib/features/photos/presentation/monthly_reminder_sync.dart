import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_provider.dart';
import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../data/reminder_notifications.dart';
import '../domain/monthly_reminder.dart';

final reminderNotificationsProvider = Provider<ReminderNotifications>((ref) => LocalReminderNotifications());

/// Textele notificării în limba [l10n].
ReminderTexts reminderTexts(AppLocalizations l10n) => ReminderTexts(
  title: l10n.reminderNotificationTitle,
  body: l10n.reminderNotificationBody,
  channelName: l10n.reminderChannelName,
  channelDescription: l10n.reminderChannelDescription,
);

/// Programează reminderele lunare (sau le anulează). Cererile rulează pe rând, ca o anulare
/// și o programare să nu se amestece.
class MonthlyReminderScheduler {
  MonthlyReminderScheduler(this._notifications, this._clock);

  final ReminderNotifications _notifications;
  final Clock _clock;
  Future<void> _queue = Future.value();

  /// [time] `null` = fără reminder (fără plan sau reminder oprit).
  Future<void> apply(ReminderTime? time, ReminderTexts texts) => _queue = _queue.then((_) => _apply(time, texts));

  Future<void> _apply(ReminderTime? time, ReminderTexts texts) async {
    try {
      if (time == null) {
        await _notifications.cancel();
      } else {
        await _notifications.replace(MonthlyReminder.upcoming(_clock(), time), texts);
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'forma',
          context: ErrorDescription('programarea reminderului lunar'),
        ),
      );
    }
  }
}

final monthlyReminderSchedulerProvider = Provider<MonthlyReminderScheduler>(
  (ref) => MonthlyReminderScheduler(ref.watch(reminderNotificationsProvider), ref.watch(clockProvider)),
);

/// Ține reminderele la zi: la pornirea aplicației (următoarele 12 luni de acum) și la orice
/// schimbare a reminderului, a orei sau a limbii. Fără plan salvat nu e niciun reminder.
final monthlyReminderSyncProvider = Provider<void>((ref) {
  final time = ref.watch(
    savedPlanProvider.select((plan) => plan != null && plan.monthlyReminder ? plan.reminderTime : null),
  );
  final texts = reminderTexts(lookupAppLocalizations(ref.watch(localeProvider)));
  unawaited(ref.watch(monthlyReminderSchedulerProvider).apply(time, texts));
});
