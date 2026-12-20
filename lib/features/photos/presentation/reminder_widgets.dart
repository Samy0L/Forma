import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/notification_permission.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../today/presentation/today_l10n.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../domain/photo_schedule.dart';
import 'photo_reminder_sync.dart';

/// Cardul reminderului din Comparator.dc.html: „Următoarele poze: duminică, 3 ianuarie / Îți
/// amintim dimineața, la 4 săptămâni”, cu „…” pentru „Setări reminder”. Cu notificările oprite,
/// sub card apare butonul care le pornește (sau duce în Setări).
class ReminderCard extends ConsumerWidget {
  const ReminderCard({super.key, required this.onSettings});

  final VoidCallback onSettings;

  /// Înălțimea din design (crește doar dacă textul nu încape pe un rând).
  static const double height = 64;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final plan = ref.watch(savedPlanProvider);
    final next = ref.watch(nextPhotoDayProvider);
    if (plan == null || next == null) return const SizedBox.shrink();
    final access = ref.watch(notificationAccessProvider).value;
    // Până se află răspunsul, cardul arată reminderul pornit (fără să clipească „oprite”).
    final blocked = plan.photoReminder && access != null && access != NotificationAccess.granted;
    final active = plan.photoReminder && !blocked;
    final subtitle = !plan.photoReminder
        ? l10n.comparatorReminderOff
        : (blocked ? l10n.comparatorNotificationsOff : l10n.comparatorReminderOn(plan.photoInterval.weeks));

    final card = Container(
      constraints: const BoxConstraints(minHeight: height),
      // În dreapta 12: butonul de 40 are zona de atingere de 44, deci apare la 14 de margine.
      padding: const EdgeInsets.fromLTRB(AppSpacing.s14, AppSpacing.s8, AppSpacing.s12, AppSpacing.s8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          ReminderBell(active: active),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.comparatorNextPhotos(photoDayLabel(l10n, next)),
                    style: AppTypography.bodyStrong.withColor(p.text),
                  ),
                  Text(subtitle, style: AppTypography.inter(size: 13).withColor(p.text2)),
                ],
              ),
            ),
          ),
          AppIconButton(
            icon: AppIcons.more,
            semanticLabel: l10n.actionReminderSettings,
            variant: AppIconButtonVariant.ghost,
            size: 40,
            iconStrokeWidth: 2,
            onPressed: onSettings,
          ),
        ],
      ),
    );
    if (!blocked) return card;

    final notifier = ref.read(notificationAccessProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        const SizedBox(height: AppSpacing.s8),
        access == NotificationAccess.askable
            ? SecondaryButton(
                label: l10n.comparatorNotificationsAllow,
                variant: SecondaryButtonVariant.subtle,
                onPressed: () => unawaited(notifier.request()),
              )
            : SecondaryButton(
                label: l10n.comparatorNotificationsSettings,
                variant: SecondaryButtonVariant.subtle,
                onPressed: () => unawaited(notifier.openSettings()),
              ),
      ],
    );
  }
}

/// Pătratul cu clopoțel din cardul reminderului: `volt` cu reminderul pornit, altfel `track`.
class ReminderBell extends StatelessWidget {
  const ReminderBell({super.key, this.active = true});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppColors.volt : p.track,
        borderRadius: AppRadii.circular(AppRadii.innerLarge),
      ),
      child: AppIcon(AppIcons.bell, size: 20, color: active ? AppColors.ink : p.text, strokeWidth: 1.9),
    );
  }
}

/// Ce a ales utilizatorul în „Setări reminder”, de făcut după ce se închide foaia.
enum ReminderSheetAction { deletePhotos }

/// „Setări reminder”: reminderul pornit / oprit, „La fiecare 2 săptămâni”, ziua pozelor,
/// „Doar pe acest telefon” și „Șterge toate pozele” (dacă există poze). Schimbările se salvează
/// în plan pe loc.
Future<ReminderSheetAction?> showReminderSettings(BuildContext context, {required bool hasPhotos}) =>
    showAppBottomSheet<ReminderSheetAction>(
      context: context,
      builder: (context) => ReminderSettingsSheet(hasPhotos: hasPhotos),
    );

class ReminderSettingsSheet extends ConsumerWidget {
  const ReminderSettingsSheet({super.key, required this.hasPhotos});

  final bool hasPhotos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final plan = ref.watch(savedPlanProvider);
    if (plan == null) return const SizedBox.shrink();
    final plans = ref.read(savedPlanProvider.notifier);
    final access = ref.read(notificationAccessProvider.notifier);
    final day =
        ref.watch(photoScheduleInputsProvider)?.day ??
        PhotoSchedule.dayOf(chosen: plan.photoDay, startedOn: plan.startedOn);
    final dayName = day.label(l10n);

    Future<void> setReminder(bool value) async {
      await plans.setPhotoSettings(photoReminder: value);
      // Utilizatorul tocmai a pornit reminderul: rândul spune la ce folosesc notificările.
      if (value) await access.requestIfAskable();
    }

    Future<void> pickDay() async {
      final picked = await showPhotoDayPicker(context, day);
      if (picked != null) await plans.setPhotoSettings(photoDay: picked);
    }

    return AppBottomSheet(
      title: l10n.actionReminderSettings,
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchRow(
                title: l10n.photosReminderTitle,
                subtitle: l10n.reminderSchedule(dayName, plan.photoInterval.weeks),
                value: plan.photoReminder,
                onChanged: (value) => unawaited(setReminder(value)),
                divider: true,
              ),
              SwitchRow(
                title: l10n.reminderEveryTwoWeeks,
                subtitle: l10n.reminderEveryTwoWeeksDetail,
                value: plan.photoInterval == PhotoInterval.twoWeeks,
                onChanged: (value) => unawaited(
                  plans.setPhotoSettings(photoInterval: value ? PhotoInterval.twoWeeks : PhotoInterval.fourWeeks),
                ),
                divider: true,
              ),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.s6, bottom: AppSpacing.s12),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(l10n.reminderDayTitle, style: AppTypography.bodyStrong.withColor(p.text)),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        SizedBox(
                          width: 150,
                          child: SelectButton(
                            label: dayName,
                            semanticLabel: l10n.reminderDayChange(dayName),
                            onPressed: () => unawaited(pickDay()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(l10n.reminderDayHint, style: AppTypography.inter(size: 13).withColor(p.text3)),
                  ],
                ),
              ),
              SwitchRow(
                title: l10n.photosLocalOnlyTitle,
                subtitle: l10n.photosLocalOnlySubtitle,
                value: plan.photosLocalOnly,
                onChanged: (value) => unawaited(plans.setPhotoSettings(photosLocalOnly: value)),
              ),
              if (hasPhotos) ...[
                const SizedBox(height: AppSpacing.s12),
                ListCard(
                  children: [
                    ListRow(
                      title: l10n.reminderDeletePhotos,
                      subtitle: l10n.reminderDeletePhotosDetail,
                      trailing: AppIcon(AppIcons.chevronRight, size: 18, color: p.text, strokeWidth: 2),
                      onTap: () => Navigator.of(context).pop(ReminderSheetAction.deletePhotos),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Alegerea zilei pozelor, de luni la duminică (ca lista sesiunilor din Comparator).
Future<Weekday?> showPhotoDayPicker(BuildContext context, Weekday current) => showAppBottomSheet<Weekday>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.reminderDayTitle,
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s16),
          child: ListCard(
            children: [
              for (final day in Weekday.values)
                ListRow(
                  title: day.label(l10n),
                  height: 52,
                  selected: day == current,
                  trailing: day == current
                      ? AppIcon(AppIcons.check, size: 18, color: context.palette.text, strokeWidth: 2.2)
                      : null,
                  onTap: () => Navigator.of(context).pop(day),
                ),
            ],
          ),
        ),
      ),
    );
  },
);

/// Confirmarea pentru „Șterge toate pozele”. `true` = utilizatorul a confirmat. Ștergerea e
/// ireversibilă, deci butonul principal e „Renunță”, iar „Șterge pozele” e textul roșu de sub el.
Future<bool> confirmDeletePhotos(BuildContext context) async =>
    await showAppBottomSheet<bool>(context: context, builder: (context) => const DeletePhotosSheet()) ?? false;

class DeletePhotosSheet extends StatelessWidget {
  const DeletePhotosSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.deletePhotosTitle,
      subtitle: l10n.deletePhotosBody,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton.centered(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(
            label: l10n.deletePhotosConfirm,
            destructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
      child: const SizedBox.shrink(),
    );
  }
}

/// Explicația dinaintea dialogului de notificări al sistemului (DESIGN.md §6), o dată, după
/// „Salvează și începe”. `true` = „Permite notificările”.
Future<bool> showNotificationExplainer(BuildContext context, PhotoInterval interval) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) => NotificationExplainerSheet(interval: interval),
    ) ??
    false;

class NotificationExplainerSheet extends StatelessWidget {
  const NotificationExplainerSheet({super.key, required this.interval});

  final PhotoInterval interval;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return AppBottomSheet(
      title: l10n.notificationsExplainTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(label: l10n.notificationsExplainAllow, onPressed: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.notificationsExplainLater, onPressed: () => Navigator.of(context).pop(false)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(child: ReminderBell()),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(l10n.notificationsExplainBody(interval.weeks), style: AppTypography.body.withColor(p.text2)),
            ),
          ],
        ),
      ),
    );
  }
}
