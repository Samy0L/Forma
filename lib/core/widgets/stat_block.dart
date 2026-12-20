import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

enum StatBlockSize {
  /// Archivo 20/800 + caption 12 (cardul din Plan).
  small,

  /// Archivo 34/850 + caption 13 (Progres, Azi).
  large,
}

/// Cifră Archivo mare + caption.
class StatBlock extends StatelessWidget {
  const StatBlock({
    super.key,
    required this.value,
    required this.caption,
    this.size = StatBlockSize.large,
    this.suffix,
    this.suffixMuted = false,
    this.label,
  });

  /// Ex. „6”, „45 min”, „Începător”.
  final String value;
  final String caption;
  final StatBlockSize size;

  /// Ex. „ săpt.” (18, aceeași culoare) sau „ / 12” ([suffixMuted]: 20, `ink3`).
  final String? suffix;
  final bool suffixMuted;

  /// Etichetă deasupra cifrei (cardurile din Azi: „Antrenamente”).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final large = size == StatBlockSize.large;
    // Cifra mică (cardul din Plan) n-are `line-height` în design: înălțimea „normală” a rândului.
    final valueStyle = (large
        ? AppTypography.numberL
        : AppTypography.numberM.copyWith(height: AppTypography.archivoNormalHeight)).withColor(p.text);
    // Legendele n-au `line-height` în design (Azi, Plan, Progres): înălțimea „normală” a rândului.
    final captionStyle = AppTypography.inter(
      size: large ? 13 : 12,
    ).copyWith(height: AppTypography.interNormalHeight).withColor(large ? p.text2 : p.text3);
    final valueText = Text.rich(
      TextSpan(
        text: value,
        children: [
          if (suffix != null)
            TextSpan(
              text: suffix,
              style: suffixMuted ? TextStyle(fontSize: 20, color: p.text3) : const TextStyle(fontSize: 18),
            ),
        ],
      ),
      maxLines: 1,
      style: valueStyle,
    );
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: AppTypography.inter(size: 13).copyWith(height: AppTypography.interNormalHeight).withColor(p.text2),
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
          // Pe coloanele înguste (ecrane de 320) cifra se micșorează în loc să iasă din coloană.
          FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: valueText),
          SizedBox(height: large ? AppSpacing.s4 : 0),
          Text(caption, style: captionStyle),
        ],
      ),
    );
  }
}

/// Banda de statistici din Progres: linie `ink` de 1.5 sus, `line` jos, coloane egale
/// despărțite de linii `line` (padding 12 sus/jos; 14 la stânga, de la a doua coloană).
///
/// Conținutul coloanelor stă jos: dacă o cifră s-a micșorat ca să încapă, legendele rămân
/// pe aceeași linie.
class StatStrip extends StatelessWidget {
  const StatStrip({super.key, required this.children});

  /// De obicei [StatBlock]-uri.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: p.text, width: 1.5),
          bottom: BorderSide(color: p.line),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++)
              Expanded(
                child: Container(
                  padding: EdgeInsetsDirectional.fromSTEB(i == 0 ? 0 : AppSpacing.s14, AppSpacing.s12, 0, AppSpacing.s12),
                  decoration: i == 0
                      ? null
                      : BoxDecoration(border: BorderDirectional(start: BorderSide(color: p.line))),
                  child: Align(alignment: AlignmentDirectional.bottomStart, child: children[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card alb cu contur `line` și rază 16 (padding implicit 14).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s14),
    this.radius = AppRadii.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(radius),
        border: Border.all(color: p.line),
      ),
      child: child,
    );
  }
}

/// Cardul închis (`ink`) din Plan / Azi: rază 20–22; conținutul primește paleta închisă,
/// deci butoanele devin `volt` și textele `onDark`.
class AppHeroCard extends StatelessWidget {
  const AppHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s20),
    this.radius = AppRadii.heroLarge,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(radius)),
      child: AppPaletteScope.dark(child: child),
    );
  }
}
