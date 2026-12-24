import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'pressable.dart';

/// O zi din [DayToggleRow]: 64 înălțime, rază 12.
/// Activă = fundal `ink` + punct `volt`; inactivă = alb, contur `lineStrong`.
/// Apăsată: inactivă → fundal `pressedFill`; activă → opacitate 85%.
class DayToggle extends StatelessWidget {
  const DayToggle({
    super.key,
    required this.shortLabel,
    required this.fullLabel,
    required this.selected,
    required this.onChanged,
    this.margin = EdgeInsets.zero,
  });

  /// „Lu”.
  final String shortLabel;

  /// „Luni” — eticheta accesibilă.
  final String fullLabel;
  final bool selected;
  final ValueChanged<bool>? onChanged;

  /// Spațiu invizibil în jurul zilei care face parte din zona ei de atingere
  /// ([DayToggleRow] împarte astfel golurile dintre zile).
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onChanged == null ? null : () => onChanged!(!selected),
      toggled: selected,
      semanticLabel: fullLabel,
      excludeChildSemantics: true,
      // Zilele stau una lângă alta: zona e cât coloana (48 pe ecranul din design, mai puțin pe
      // ecranele înguste), fără să intre în ziua vecină.
      touchZone: const Size(0, AppSizes.touchZone),
      feedback: selected ? PressFeedback.fade : PressFeedback.none,
      builder: (context, pressed) => Padding(padding: margin, child: _buildDay(p, pressed)),
    );
  }

  Widget _buildDay(AppPalette p, bool pressed) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: selected ? p.selectedFill : (pressed ? p.pressedFill : p.surface),
        borderRadius: AppRadii.circular(AppRadii.control),
        border: selected
            ? Border.all(color: p.selectedFill, width: 2)
            : Border.all(color: p.lineStrong),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            shortLabel,
            style: AppTypography.numberS.withColor(selected ? p.onSelectedFill : p.text),
          ),
          const SizedBox(height: AppSpacing.s4),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? p.selectedMark : AppColors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cele 7 zile ale săptămânii (Zile), cu spațiu 6 între ele.
///
/// Rândul e împărțit în 7 celule egale; golurile de 6 px sunt împărțite între zilele vecine
/// ca zonă de atingere invizibilă, așa că zilele apar exact ca în design, iar fiecare zonă
/// are lățimea rândului / 7 (≥ 44 de la 308 px în sus, adică pe orice telefon de minim 360).
class DayToggleRow extends StatelessWidget {
  const DayToggleRow({super.key, required this.selected, required this.onChanged});

  /// Luni → duminică.
  final List<bool> selected;

  /// `null` = dezactivat.
  final void Function(int dayIndex, bool value)? onChanged;

  static const double _gap = AppSpacing.s6;

  @override
  Widget build(BuildContext context) {
    assert(selected.length == 7, 'DayToggleRow are nevoie de 7 zile.');
    final l10n = AppLocalizations.of(context);
    final short = [
      l10n.dayShortMon,
      l10n.dayShortTue,
      l10n.dayShortWed,
      l10n.dayShortThu,
      l10n.dayShortFri,
      l10n.dayShortSat,
      l10n.dayShortSun,
    ];
    final full = [
      l10n.dayMon,
      l10n.dayTue,
      l10n.dayWed,
      l10n.dayThu,
      l10n.dayFri,
      l10n.daySat,
      l10n.daySun,
    ];
    return Semantics(
      container: true,
      label: l10n.daysGroupLabel,
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: DayToggle(
                shortLabel: short[i],
                fullLabel: full[i],
                selected: selected[i],
                onChanged: onChanged == null ? null : (v) => onChanged!(i, v),
                // Ziua i începe la i·(lățime + 6): celula ei începe la i·rând/7.
                margin: EdgeInsets.only(left: _gap * i / 7, right: _gap * (6 - i) / 7),
              ),
            ),
        ],
      ),
    );
  }
}
