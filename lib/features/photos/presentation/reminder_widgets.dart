import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/notification_permission.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/monthly_reminder.dart';

/// Cardul reminderului din Comparator.dc.html: „Următoarele poze: 1 ianuarie / Îți amintim la
/// 09:00, aceeași lumină”, cu „…” pentru „Setări reminder”. Cu notificările oprite, sub card
/// apare butonul care le pornește (sau duce în Setări).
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
    if (plan == null) return const SizedBox.shrink();
    final today = dateOnly(ref.watch(clockProvider)());
    final access = ref.watch(notificationAccessProvider).value;
    // Până se află răspunsul, cardul arată reminderul pornit (fără să clipească „oprite”).
    final blocked = plan.monthlyReminder && access != null && access != NotificationAccess.granted;
    final active = plan.monthlyReminder && !blocked;
    // Spațiu nedespărțitor: „1 ianuarie” trece întreg pe rândul următor (ecran îngust).
    final nextDay = dayAndMonth(l10n, MonthlyReminder.nextPhotoDay(today)).replaceAll(' ', '\u00A0');
    final subtitle = !plan.monthlyReminder
        ? l10n.comparatorReminderOff
        : (blocked ? l10n.comparatorNotificationsOff : l10n.comparatorReminderOn(plan.reminderTime.format()));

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
                    l10n.comparatorNextPhotos(nextDay),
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

/// „Setări reminder”: reminderul pornit / oprit, ora, „Doar pe acest telefon” și „Șterge toate
/// pozele” (dacă există poze). Schimbările se salvează în plan pe loc.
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
    final time = plan.reminderTime;
    final on = plan.monthlyReminder;

    /// Pasul se aplică orei din plan de la momentul atingerii (două atingeri rapide = două pași).
    VoidCallback? step(ReminderTime? Function(ReminderTime time) next) => !on || next(time) == null
        ? null
        : () {
            final target = next(ref.read(savedPlanProvider)?.reminderTime ?? time);
            if (target != null) unawaited(plans.setPhotoSettings(reminderTime: target));
          };

    Future<void> setReminder(bool value) async {
      await plans.setPhotoSettings(monthlyReminder: value);
      // Utilizatorul tocmai a pornit reminderul: rândul spune la ce folosesc notificările.
      if (value) await access.requestIfAskable();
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
                subtitle: l10n.reminderOnDay(time.format()),
                value: on,
                onChanged: (value) => unawaited(setReminder(value)),
                divider: true,
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.reminderTimeTitle, style: AppTypography.bodyStrong.withColor(p.text)),
                          Text(l10n.reminderTimeSubtitle, style: AppTypography.inter(size: 13).withColor(p.text3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    SizedBox(
                      width: 140,
                      child: AppStepper.inline(
                        valueText: time.format(),
                        decrementLabel: l10n.reminderEarlier,
                        incrementLabel: l10n.reminderLater,
                        onDecrement: step((time) => time.earlier),
                        onIncrement: step((time) => time.later),
                      ),
                    ),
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

/// Confirmarea pentru „Șterge toate pozele”. `true` = utilizatorul a confirmat.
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
          PrimaryButton.centered(label: l10n.deletePhotosConfirm, onPressed: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.actionCancel, onPressed: () => Navigator.of(context).pop(false)),
        ],
      ),
      child: const SizedBox.shrink(),
    );
  }
}

/// Explicația dinaintea dialogului de notificări al sistemului (DESIGN.md §6), o dată, după
/// „Salvează și începe”. `true` = „Permite notificările”.
Future<bool> showNotificationExplainer(BuildContext context, ReminderTime time) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) => NotificationExplainerSheet(time: time),
    ) ??
    false;

class NotificationExplainerSheet extends StatelessWidget {
  const NotificationExplainerSheet({super.key, required this.time});

  final ReminderTime time;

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
              child: Text(l10n.notificationsExplainBody(time.format()), style: AppTypography.body.withColor(p.text2)),
            ),
          ],
        ),
      ),
    );
  }
}
