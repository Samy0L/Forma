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
///
/// [unread]: taburile cu punct pentru noutăți, cu textul pentru cititorul de ecran (doar Comunitatea:
/// mesaje noi sau răspunsul la cererea de grup). Punctul nu e în
/// design (DESIGN-etapa5.md): 8 px `ink`, cu contur de 1,5 px `volt`, în colțul de sus al iconiței.
///
/// [badges]: punctul pentru moderatori (TabBar.dc.html, proprietatea `badge`; DESIGN-ajustari.md §4),
/// cu textul pentru cititorul de ecran: 10 px `muscle`, cu inel de 2 px în culoarea fundalului (lime
/// pe tabul activ), sus-dreapta în pastilă. Are întâietate față de [unread] pe același tab.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.current,
    required this.onSelected,
    this.unread = const {},
    this.badges = const {},
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelected;
  final Map<AppTab, String> unread;
  final Map<AppTab, String> badges;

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
                        unreadLabel: unread[tab],
                        badgeLabel: badges[tab],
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
    required this.unreadLabel,
    required this.badgeLabel,
    required this.onTap,
  });

  final AppIconData icon;
  final String label;
  final bool active;

  /// Cu punct: textul pentru cititorul de ecran (ex. „Comunitate, mesaje noi”).
  final String? unreadLabel;

  /// Cu punctul pentru moderatori: textul pentru cititorul de ecran („Comunitate, raportări noi de
  /// verificat”).
  final String? badgeLabel;
  final VoidCallback onTap;

  /// Punctul (8) și conturul lui (1,5 de fiecare parte).
  static const double _dot = 8;
  static const double _ring = 1.5;

  /// Punctul pentru moderatori (10) și inelul lui (2), la 1 de sus și 9 de dreapta pastilei.
  static const double _badge = 10;
  static const double _badgeRing = 2;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? AppColors.ink : p.text3;
    return Pressable(
      onTap: onTap,
      selected: active,
      semanticLabel: badgeLabel ?? unreadLabel ?? label,
      excludeChildSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.volt : AppColors.transparent,
                  borderRadius: AppRadii.circular(AppRadii.pill),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppIcon(icon, size: 22, color: active ? AppColors.ink : color),
                    if (unreadLabel != null && badgeLabel == null)
                      Positioned(
                        top: -_ring,
                        right: -_ring - 1,
                        child: Container(
                          key: const ValueKey('tab-unread-dot'),
                          width: _dot + 2 * _ring,
                          height: _dot + 2 * _ring,
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.volt, width: _ring),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (badgeLabel != null)
                Positioned(
                  top: 1,
                  right: 9,
                  child: Container(
                    key: const ValueKey('tab-moderation-dot'),
                    width: _badge + 2 * _badgeRing,
                    height: _badge + 2 * _badgeRing,
                    decoration: BoxDecoration(
                      color: AppColors.muscle,
                      shape: BoxShape.circle,
                      border: Border.all(color: active ? AppColors.volt : p.background, width: _badgeRing),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.tabLabel.withWeight(active ? 700 : 500).withColor(active ? p.text : p.text3),
          ),
        ],
      ),
    );
  }
}
