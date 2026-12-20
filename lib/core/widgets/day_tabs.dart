import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'pressable.dart';

/// O zi din [DayTabs]: „Luni” / „Corp întreg A”.
class DayTab {
  const DayTab({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

/// Taburile zilelor din Plan: 48 înălțime, rază 12, câte trei pe lățime, la 8 px.
/// Selectat: contur 2 px `ink`, fundal alb; altfel contur `lineStrong`, transparent.
/// Peste trei zile, rândul derulează orizontal.
class DayTabs extends StatelessWidget {
  const DayTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel,
  });

  final List<DayTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String? semanticLabel;

  static const int _perRow = 3;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = AppSpacing.s8;
          final width = (constraints.maxWidth - gap * (_perRow - 1)) / _perRow;
          final row = Row(
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                SizedBox(
                  width: width,
                  child: _DayTabButton(
                    tab: tabs[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
              ],
            ],
          );
          return tabs.length <= _perRow
              ? row
              : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
        },
      ),
    );
  }
}

class _DayTabButton extends StatelessWidget {
  const _DayTabButton({required this.tab, required this.selected, required this.onTap});

  final DayTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      selected: selected,
      // 48 în design; cu textul mărit din setările telefonului, fila crește.
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : (selected ? p.surface : null),
          borderRadius: AppRadii.circular(AppRadii.control),
          border: selected ? Border.all(color: p.text, width: 2) : Border.all(color: p.lineStrong),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tab.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // Plan.dc.html nu are `line-height` aici: înălțimea „normală” a rândului.
              style: AppTypography.inter(
                size: 14,
                weight: 700,
              ).copyWith(height: AppTypography.interNormalHeight).withColor(p.text),
            ),
            Text(
              tab.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.micro.copyWith(height: AppTypography.interNormalHeight).withColor(p.text2),
            ),
          ],
        ),
      ),
    );
  }
}
