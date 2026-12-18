import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'saved_plan_controller.dart';

/// Temporar: ecranul Azi vine în pasul 3 al Etapei 3.
class TodayPlaceholderScreen extends ConsumerWidget {
  const TodayPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedPlanProvider);
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        BrandLogo(name: l10n.appTitle),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(
          title: l10n.tabToday,
          lead: saved == null ? l10n.todayPlaceholderBody : '${l10n.todayPlanSaved} ${l10n.todayPlaceholderBody}',
        ),
      ],
    );
  }
}
