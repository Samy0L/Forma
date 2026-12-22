import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/debug_tools.dart';
import '../../../app/router.dart';
import '../../../core/device/notification_permission.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_providers.dart';
import '../../calendar/presentation/calendar_controller.dart';
import '../../community/presentation/community_providers.dart';
import '../../community/presentation/community_sheets.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../photos/presentation/photo_reminder_sync.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';

/// Temporar: Profil vine la pasul 6. Are deja „Am greșit anul nașterii” (Comunitate) și, cu server,
/// intrările spre cont.
class TabPlaceholderScreen extends ConsumerWidget {
  const TabPlaceholderScreen({super.key, required this.tab});

  final AppTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = switch (tab) {
      AppTab.today => l10n.tabToday,
      AppTab.plan => l10n.tabPlan,
      AppTab.progress => l10n.tabProgress,
      AppTab.community => l10n.tabCommunity,
      AppTab.profile => l10n.tabProfile,
    };
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      // Doar în build-urile de test: notificarea pozelor pe loc și refacerea onboarding-ului fără
      // ștergerea datelor din Setări.
      footer: kDebugMode && tab == AppTab.profile && ref.watch(debugToolsEnabledProvider)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SecondaryButton(
                  label: l10n.debugSendPhotoNotification,
                  variant: SecondaryButtonVariant.subtle,
                  onPressed: () => unawaited(sendPhotoNotificationNow(ref, l10n)),
                ),
                const SizedBox(height: AppSpacing.s8),
                SecondaryButton(
                  label: l10n.debugResetData,
                  variant: SecondaryButtonVariant.subtle,
                  onPressed: () => resetAppData(context, ref),
                ),
              ],
            )
          : null,
      children: [
        BrandLogo(name: l10n.appTitle),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(title: title, lead: l10n.tabPlaceholderBody),
        if (tab == AppTab.profile && ref.watch(accountsAvailableProvider)) ...[
          const SizedBox(height: AppSpacing.s24),
          _AccountEntries(),
        ],
        if (tab == AppTab.profile && ref.watch(communitySettingsProvider.select((s) => s.canCorrectAge))) ...[
          const SizedBox(height: AppSpacing.s24),
          ListCard(
            children: [
              ListRow(
                title: l10n.communityCorrectAge,
                trailing: AppIcon(AppIcons.chevronRight, size: 18, color: context.palette.text3),
                onTap: () => unawaited(_correctAge(context, ref)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Fără cont: „Creează-ți contul” și „Intră în cont”. Cu cont: emailul și „Deconectează-te”.
class _AccountEntries extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(accountUserProvider).value;
    final chevron = AppIcon(AppIcons.chevronRight, size: 18, color: context.palette.text3);
    if (user == null) {
      return ListCard(
        children: [
          ListRow(
            title: l10n.profileAccountCreate,
            trailing: chevron,
            onTap: () => context.push(AppRoutes.accountSignUp),
          ),
          ListRow(
            title: l10n.profileAccountSignIn,
            trailing: chevron,
            onTap: () => context.push(AppRoutes.accountSignIn),
          ),
        ],
      );
    }
    return ListCard(
      children: [
        ListRow(title: l10n.profileAccountEmail(user.email)),
        ListRow(
          title: l10n.profileSignOut,
          onTap: () => unawaited(ref.read(accountRepositoryProvider)?.signOut().catchError((Object _) {})),
        ),
      ],
    );
  }
}

/// Arată notificarea pozelor acum, cu textele din [l10n]. Dacă permisiunea încă se poate cere,
/// apare întâi dialogul sistemului; dacă a fost refuzată, se deschid Setările aplicației.
Future<void> sendPhotoNotificationNow(WidgetRef ref, AppLocalizations l10n) async {
  final access = ref.read(notificationAccessProvider.notifier);
  try {
    await access.requestIfAskable();
    final current = await ref.read(notificationAccessProvider.future);
    if (current == NotificationAccess.blocked) {
      await access.openSettings();
      return;
    }
    await ref.read(reminderNotificationsProvider).showNow(reminderTexts(l10n));
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'forma',
        context: ErrorDescription('notificarea pozelor de test'),
      ),
    );
  }
}

/// Oprește calendarul (și șterge evenimentele Forma din el), șterge planul salvat, programul săptămânii, istoricul, pozele (și cheia lor), setările Comunității și răspunsurile din onboarding,
/// apoi revine la Bun venit.
Future<void> resetAppData(BuildContext context, WidgetRef ref) async {
  await ref.read(calendarProvider.notifier).reset();
  await ref.read(savedPlanProvider.notifier).clear();
  await ref.read(scheduleChangesProvider.notifier).clear();
  await ref.read(workoutHistoryProvider.notifier).clear();
  await ref.read(photoLibraryProvider.notifier).deleteAll();
  await ref.read(communitySettingsProvider.notifier).reset();
  ref.invalidate(onboardingProvider);
  if (context.mounted) context.go(AppRoutes.welcome);
}

/// „Am greșit anul nașterii”, cu confirmare; apoi Comunitatea cere din nou anul.
Future<void> _correctAge(BuildContext context, WidgetRef ref) async {
  if (!await showCorrectAgeConfirm(context)) return;
  await ref.read(communitySettingsProvider.notifier).correctAge();
  if (context.mounted) context.go(AppRoutes.community);
}
