import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Cele 5 taburi principale.
enum AppTab { today, plan, progress, community, profile }

/// Bara de navigare (TabBar.dc.html): fundal `bg`, contur sus `line`, padding 6 8,
/// activ = pastilă `volt` 52×30 sub iconiță + etichetă 700; inactiv = `ink3` 500.
/// Înălțime 60 + inset-ul sistemului de jos (SafeArea); cu textul mărit mult din setările
/// telefonului, bara crește cât să încapă eticheta.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.current, required this.onSelected});

  final AppTab current;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final items = <(AppTab, AppIconData, String)>[
      (AppTab.today, AppIcons.home, l10n.tabToday),
      (AppTab.plan, AppIcons.calendar, l10n.tabPlan),
      (AppTab.progress, AppIcons.trendingUp, l10n.tabProgress),
      (AppTab.community, AppIcons.message, l10n.tabCommunity),
      (AppTab.profile, AppIcons.user, l10n.tabProfile),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.tabBarLabel,
      child: Container(
        decoration: BoxDecoration(
          color: p.background,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s8, AppSpacing.s6, AppSpacing.s8, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tabBar - AppSpacing.s6 - 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (tab, icon, label) in items)
                    Expanded(
                      child: _TabItem(
                        icon: icon,
                        label: label,
                        active: tab == current,
                        onTap: () => onSelected(tab),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final AppIconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? AppColors.ink : p.text3;
    return Pressable(
      onTap: onTap,
      selected: active,
      semanticLabel: label,
      excludeChildSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppColors.volt : AppColors.transparent,
              borderRadius: AppRadii.circular(AppRadii.pill),
            ),
            child: AppIcon(icon, size: 22, color: active ? AppColors.ink : color),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tabLabel
                .withWeight(active ? 700 : 500)
                .withColor(active ? p.text : p.text3),
          ),
        ],
      ),
    );
  }
}
