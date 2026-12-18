import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/plan_repository.dart';
import '../domain/weekly_plan.dart';

/// Planul salvat, dacă există.
final savedPlanProvider = FutureProvider.autoDispose<WeeklyPlan?>((ref) => ref.watch(planRepositoryProvider).load());

/// Temporar: ecranul Azi vine în Etapa 3.
class TodayPlaceholderScreen extends ConsumerWidget {
  const TodayPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedPlanProvider).value;
    return ScreenLayout(
      footer: saved == null
          ? null
          : PrimaryButton(label: l10n.todaySeePlan, onPressed: () => context.push(AppRoutes.plan)),
      children: [
        Row(
          children: [
            if (context.canPop()) ...[const AppBackButton(), const SizedBox(width: AppSpacing.s14)],
            BrandLogo(name: l10n.appTitle),
          ],
        ),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(
          title: l10n.tabToday,
          lead: saved == null ? l10n.todayPlaceholderBody : '${l10n.todayPlanSaved} ${l10n.todayPlaceholderBody}',
        ),
      ],
    );
  }
}
