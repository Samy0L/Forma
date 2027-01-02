import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'nutrition_controller.dart';
import 'nutrition_delete_sheet.dart';
import 'nutrition_l10n.dart';

/// Profil › Nutriție: prima dată, configurarea; apoi foaia cu comutatorul.
void openNutritionFromProfile(BuildContext context, WidgetRef ref) {
  if (ref.read(nutritionSettingsProvider) == null) {
    unawaited(context.push(AppRoutes.nutritionData));
  } else {
    unawaited(showAppBottomSheet<void>(context: context, builder: (context) => const NutritionSettingsSheet()));
  }
}

/// Comutatorul care oprește și ascunde tot, apoi datele și jurnalul (doar cu nutriția pornită) și
/// ștergerea lor (și cu nutriția oprită: datele sunt tot acolo).
class NutritionSettingsSheet extends ConsumerWidget {
  const NutritionSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final enabled = ref.watch(nutritionEnabledProvider);
    final target = ref.watch(nutritionTargetProvider);
    final router = GoRouter.of(context);
    final chevron = AppIcon(AppIcons.chevronRight, size: 16, color: p.text3);

    void open(String route) {
      Navigator.of(context).pop();
      unawaited(router.push(route));
    }

    Future<void> delete() async {
      final navigator = Navigator.of(context);
      if (await showNutritionDelete(context) && context.mounted) navigator.pop();
    }

    return AppBottomSheet(
      title: l10n.profileNutrition,
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s12),
              SwitchRow(
                title: l10n.nutritionSwitchTitle,
                subtitle: l10n.nutritionSwitchSubtitle,
                value: enabled,
                onChanged: (value) => unawaited(ref.read(nutritionSettingsProvider.notifier).setEnabled(value)),
              ),
              if (enabled) ...[
                const SizedBox(height: AppSpacing.s14),
                ListCard(
                  children: [
                    ListRow(
                      title: l10n.nutritionSettingsData,
                      subtitle: target == null ? null : l10n.profileNutritionTarget(grouped(target.kcal)),
                      trailing: chevron,
                      onTap: () {
                        ref.read(nutritionDraftProvider.notifier).set(null);
                        open(AppRoutes.nutritionData);
                      },
                    ),
                    ListRow(
                      title: l10n.nutritionJournalTitle,
                      trailing: chevron,
                      onTap: () => open(AppRoutes.nutritionJournal),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.s8),
              GhostLink(label: l10n.nutritionDelete, destructive: true, onPressed: () => unawaited(delete())),
            ],
          ),
        ),
      ),
    );
  }
}
