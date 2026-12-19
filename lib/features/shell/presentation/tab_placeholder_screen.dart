import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/debug_tools.dart';
import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';

/// Temporar: Comunitate vine în Etapa 4; Profil nu are încă design.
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
      // Doar în build-urile de test: refacerea onboarding-ului fără ștergerea datelor din Setări.
      footer: kDebugMode && tab == AppTab.profile && ref.watch(debugToolsEnabledProvider)
          ? SecondaryButton(
              label: l10n.debugResetData,
              variant: SecondaryButtonVariant.subtle,
              onPressed: () => resetAppData(context, ref),
            )
          : null,
      children: [
        BrandLogo(name: l10n.appTitle),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(title: title, lead: l10n.tabPlaceholderBody),
      ],
    );
  }
}

/// Șterge planul salvat, istoricul, pozele (și cheia lor) și răspunsurile din onboarding,
/// apoi revine la Bun venit.
Future<void> resetAppData(BuildContext context, WidgetRef ref) async {
  await ref.read(savedPlanProvider.notifier).clear();
  await ref.read(workoutHistoryProvider.notifier).clear();
  await ref.read(photoLibraryProvider.notifier).deleteAll();
  ref.invalidate(onboardingProvider);
  if (context.mounted) context.go(AppRoutes.welcome);
}
