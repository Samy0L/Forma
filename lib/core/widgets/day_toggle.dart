import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'pressable.dart';

/// O zi din [DayToggleRow]: 64 înălțime, rază 12, ziua deasupra punctului.
/// [compact] (Zile320.dc.html, ecranele sub 360 px): 52 înălțime, ziua și punctul pe același rând.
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
    this.compact = false,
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

  /// Pe 4 coloane (sub 360 px): 52 înălțime, ziua și punctul pe un rând.
  final bool compact;

  static const double _height = 64;
  static const double _compactHeight = 52;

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
    final label = Text(shortLabel, style: AppTypography.numberS.withColor(selected ? p.onSelectedFill : p.text));
    final dot = Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? p.selectedMark : AppColors.transparent),
    );
    return Container(
      // Cu textul mărit mult, ziua crește cât să încapă eticheta.
      constraints: BoxConstraints(minHeight: compact ? _compactHeight : _height),
      decoration: BoxDecoration(
        color: selected ? p.selectedFill : (pressed ? p.pressedFill : p.surface),
        borderRadius: AppRadii.circular(AppRadii.control),
        border: selected
            ? Border.all(color: p.selectedFill, width: 2)
            : Border.all(color: p.lineStrong),
      ),
      // Centrat în înălțimea minimă, fără să crească după părinte.
      child: Align(
        heightFactor: 1,
        child: compact
            // Cu textul foarte mare, rândul se micșorează cât să încapă în coloană.
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [label, const SizedBox(width: AppSpacing.s6), dot],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [label, const SizedBox(height: AppSpacing.s4), dot],
              ),
      ),
    );
  }
}

/// Cele 7 zile ale săptămânii (Zile), cu spațiu 6 între ele.
///
/// Rândul e împărțit în 7 celule egale; golurile de 6 px sunt împărțite între zilele vecine
/// ca zonă de atingere invizibilă, așa că zilele apar exact ca în design, iar fiecare zonă
/// are lățimea rândului / 7 (≥ 44 de la 308 px în sus, adică pe orice telefon de minim 360).
///
/// Pe ecranele mai înguste de [compactBelow] (Zile320.dc.html, DESIGN-ajustari.md §5), zilele trec
/// pe 4 coloane (4 + 3), cu spațiu 8 între ele, ca fiecare să aibă cel puțin 48 × 48.
class DayToggleRow extends StatelessWidget {
  const DayToggleRow({super.key, required this.selected, required this.onChanged});

  /// Luni → duminică.
  final List<bool> selected;

  /// `null` = dezactivat.
  final void Function(int dayIndex, bool value)? onChanged;

  static const double _gap = AppSpacing.s6;

  /// Lățimea ecranului sub care zilele trec pe 4 coloane.
  static const double compactBelow = 360;
  static const int _compactColumns = 4;
  static const double _compactGap = AppSpacing.s8;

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
    DayToggle day(int i, {bool compact = false, EdgeInsets margin = EdgeInsets.zero}) => DayToggle(
      shortLabel: short[i],
      fullLabel: full[i],
      selected: selected[i],
      onChanged: onChanged == null ? null : (v) => onChanged!(i, v),
      margin: margin,
      compact: compact,
    );

    final Widget days;
    if (MediaQuery.sizeOf(context).width < compactBelow) {
      // 4 + 3, pe aceleași coloane; locul gol de la final rămâne gol.
      days = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var start = 0; start < 7; start += _compactColumns) ...[
            if (start > 0) const SizedBox(height: _compactGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = start; i < start + _compactColumns; i++) ...[
                  if (i > start) const SizedBox(width: _compactGap),
                  Expanded(child: i < 7 ? day(i, compact: true) : const SizedBox.shrink()),
                ],
              ],
            ),
          ],
        ],
      );
    } else {
      days = Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              // Ziua i începe la i·(lățime + 6): celula ei începe la i·rând/7.
              child: day(i, margin: EdgeInsets.only(left: _gap * i / 7, right: _gap * (6 - i) / 7)),
            ),
        ],
      );
    }
    return Semantics(container: true, label: l10n.daysGroupLabel, child: days);
  }
}
