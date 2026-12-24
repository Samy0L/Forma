import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../domain/progress_summary.dart';
import 'progress_l10n.dart';

/// Calendarul lunar din Progres (Progres.dc.html): „Calendar” cu săgețile, zilele Lu…Du,
/// grila lunii și legenda. Atingerea unei zile făcute deschide antrenamentul ei.
///
/// În design, cardul are padding 14, celulele 38 × lățimea coloanei și 4 px între ele.
/// Fiecare zi trebuie să aibă o zonă de atingere de 44 × 44 fără suprapuneri, așa că rândurile
/// sunt la 44 px (6 între celule, nu 4 ca în design). Zona cuprinde celula și jumătate din spațiile
/// din jur (benzi de 44 pe rânduri și coloane egale de ~46), care ies puțin peste marginea grilei:
/// padding-ul din jurul grilei e mai mic cu jumătatea de spațiu, ca celulele să stea pe loc.
///
/// Pe ecranele înguste, coloanele ar avea sub 44: grila se lățește spre marginile cardului
/// (padding mai mic), iar sub [minWidth] cardul trebuie să fie mai lat (vezi [marginFor]).
class ProgressCalendar extends StatelessWidget {
  const ProgressCalendar({super.key, required this.summary, required this.onMonthChanged, required this.onOpenWorkout});

  final ProgressSummary summary;
  final ValueChanged<DateTime> onMonthChanged;

  /// Id-ul antrenamentului din ziua atinsă.
  final ValueChanged<String> onOpenWorkout;

  static const double _padding = AppSpacing.s14;
  static const double _cellHeight = 38;

  /// Între coloane, ca în design (benzile de ~46 depășesc oricum 44).
  static const double _columnGap = AppSpacing.s4;

  /// Între rânduri: rândul are 48, zona de atingere (în design 4, deci rânduri de 42).
  static const double _rowGap = AppSizes.touchZone - _cellHeight;

  /// Lățimea minimă a cardului: 7 coloane de 44 și conturul.
  static const double minWidth = DateTime.daysPerWeek * AppSizes.minTouchTarget + 2;

  /// Marginea cardului pe un ecran lat de [screenWidth]: 20, ca restul ecranului, sau mai puțin
  /// pe ecranele foarte înguste (sub ~350), ca toate coloanele să aibă 44.
  static double marginFor(double screenWidth) =>
      ((screenWidth - minWidth) / 2).clamp(0, AppSpacing.pageTabs).toDouble();

  /// Lățimea cardului de la care coloanele au 48, zona de atingere întreagă.
  static const double _fullWidth = DateTime.daysPerWeek * AppSizes.touchZone + 2;

  /// Padding-ul orizontal al grilei într-un card lat de [width]: ca în design (14, minus jumătatea
  /// de spațiu dintre coloane), sau mai puțin, ca benzile coloanelor să aibă 48; pe ecranele înguste
  /// rămân cel puțin 44.
  static double _gridPadding(double width) =>
      ((width - _fullWidth) / 2).clamp(0, _padding - _columnGap / 2).toDouble();

  /// Săgețile au 36 în design, dar zona lor de atingere are 44: ies cu 4 px în padding.
  static const double _arrowInset = (AppSizes.minTouchTarget - 36) / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final cells = summary.cells;
    return LayoutBuilder(
      builder: (context, constraints) => _card(context, l10n, p, cells, _gridPadding(constraints.maxWidth)),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n, AppPalette p, List<CalendarDay?> cells, double grid) {
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.cardLarge),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(_padding, _padding - _arrowInset, _padding - _arrowInset, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(l10n.progressCalendar, style: AppTypography.bodyStrong.withColor(p.text)),
                  ),
                ),
                _MonthArrows(
                  onPrevious: summary.hasPrevious ? () => onMonthChanged(summary.previousMonth) : null,
                  onNext: summary.hasNext ? () => onMonthChanged(summary.nextMonth) : null,
                ),
              ],
            ),
          ),
          // 10 sub antet în design; 4 din ei sunt deja sub săgeți, în zona lor de atingere.
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(grid, 10 - _arrowInset, grid, 0),
            child: ExcludeSemantics(
              child: _Columns(
                children: [
                  for (final day in Weekday.values)
                    Text(
                      day.short(l10n),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: AppTypography.microStrong
                          .copyWith(height: AppTypography.interNormalHeight)
                          .withColor(p.text3),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(grid, AppSpacing.s6 - _rowGap / 2, grid, 0),
            child: Column(
              children: [
                for (var row = 0; row < cells.length; row += DateTime.daysPerWeek)
                  SizedBox(
                    height: _cellHeight + _rowGap,
                    child: _Columns(
                      fill: true,
                      children: [
                        for (final day in cells.sublist(row, row + DateTime.daysPerWeek))
                          day == null
                              ? const SizedBox.shrink()
                              : _DayCell(day: day, onTap: day.done ? () => onOpenWorkout(day.workoutId!) : null),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(_padding, 10 - _rowGap / 2, _padding, _padding),
            child: _Legend(),
          ),
        ],
      ),
    );
  }
}

/// Șapte coloane egale (Lu … Du). Cu [fill], copiii iau toată înălțimea rândului.
class _Columns extends StatelessWidget {
  const _Columns({required this.children, this.fill = false});

  final List<Widget> children;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: fill ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}

/// Luna anterioară / următoare: 36 × 36, cu zone de atingere de 44 una lângă alta, deci la 8 px
/// (în design 4, dar atunci zonele s-ar suprapune). Dincolo de limitele navigării, săgeata e estompată.
class _MonthArrows extends StatelessWidget {
  const _MonthArrows({required this.onPrevious, required this.onNext});

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  static const double _size = 36;
  static const double _target = AppSizes.minTouchTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Zonele de 44 stau una lângă alta; cea de 48 a fiecărei săgeți crește spre exterior
    // (spre titlu, respectiv spre marginea cardului), ca să nu se suprapună.
    Widget arrow(AppIconData icon, String label, VoidCallback? onPressed, Alignment zone) => AppIconButton(
      icon: icon,
      semanticLabel: label,
      variant: AppIconButtonVariant.ghostOutlined,
      size: _size,
      iconSize: 16,
      touchZoneAlignment: zone,
      onPressed: onPressed,
    );
    return SizedBox(
      width: _target * 2,
      height: _target,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            child: arrow(AppIcons.chevronLeft, l10n.actionPreviousMonth, onPrevious, Alignment.centerRight),
          ),
          PositionedDirectional(
            start: _target,
            top: 0,
            child: arrow(AppIcons.chevronRight, l10n.actionNextMonth, onNext, Alignment.centerLeft),
          ),
        ],
      ),
    );
  }
}

/// O zi: făcută (`ink`), azi (`volt` cu contur `ink`), planificată (contur punctat) sau
/// simplă (zilele de după azi în `ink3`).
class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.onTap});

  final CalendarDay day;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final done = day.done;
    final today = day.isToday;
    final color = done ? p.background : (day.isFuture && !day.planned ? p.text3 : p.text);
    final number = Center(
      child: Text(
        '${day.date.day}',
        maxLines: 1,
        style: AppTypography.numberCalendar.withWeight(done || today ? 800 : 500).withColor(color),
      ),
    );
    final radius = AppRadii.inner;
    final Widget cell = day.planned && !done
        ? DashedBox(color: AppColors.plannedDash, radius: radius, child: number)
        : Container(
            decoration: BoxDecoration(
              color: done ? p.text : (today ? AppColors.volt : null),
              borderRadius: AppRadii.circular(radius),
              border: today ? Border.all(color: p.text, width: 1.5) : null,
            ),
            child: number,
          );
    final label = calendarDayLabel(l10n, day);
    final padded = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ProgressCalendar._columnGap / 2,
        vertical: ProgressCalendar._rowGap / 2,
      ),
      child: cell,
    );
    if (onTap == null) {
      return Semantics(container: true, label: label, excludeSemantics: true, child: padded);
    }
    // Zona: rândul întreg (48) și coloana întreagă (48 pe ecranele obișnuite, cel puțin 44 pe cele
    // înguste), fără să intre în zilele vecine.
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      excludeChildSemantics: true,
      touchZone: const Size(0, AppSizes.touchZone),
      child: padded,
    );
  }
}

/// „Făcut · Planificat · Azi”: pătrățele de 10 cu rază 3, text 12 `ink2`, la 16 px.
class _Legend extends StatelessWidget {
  const _Legend();

  static const double _swatch = 10;
  static const double _radius = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.s16,
        runSpacing: AppSpacing.s6,
        children: [
          _LegendItem(
            label: l10n.progressLegendDone,
            swatch: Container(
              width: _swatch,
              height: _swatch,
              decoration: BoxDecoration(color: p.text, borderRadius: AppRadii.circular(_radius)),
            ),
          ),
          _LegendItem(
            label: l10n.progressLegendPlanned,
            swatch: const DashedBox(
              color: AppColors.plannedDash,
              radius: _radius,
              child: SizedBox.square(dimension: _swatch),
            ),
          ),
          _LegendItem(
            label: l10n.progressLegendToday,
            swatch: Container(
              width: _swatch,
              height: _swatch,
              decoration: BoxDecoration(
                color: AppColors.volt,
                borderRadius: AppRadii.circular(_radius),
                border: Border.all(color: p.text, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.label, required this.swatch});

  final String label;
  final Widget swatch;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: AppSpacing.s6),
        Text(
          label,
          style: AppTypography.micro.copyWith(height: AppTypography.interNormalHeight).withColor(context.palette.text2),
        ),
      ],
    );
  }
}
