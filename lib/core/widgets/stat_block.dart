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
    final valueStyle = (large ? AppTypography.numberL : AppTypography.numberM).withColor(p.text);
    final captionStyle = AppTypography.inter(size: large ? 13 : 12).withColor(large ? p.text2 : p.text3);
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(label!, style: AppTypography.inter(size: 13).withColor(p.text2)),
            const SizedBox(height: AppSpacing.s4),
          ],
          Text.rich(
            TextSpan(
              text: value,
              children: [
                if (suffix != null)
                  TextSpan(
                    text: suffix,
                    style: suffixMuted
                        ? TextStyle(fontSize: 20, color: p.text3)
                        : const TextStyle(fontSize: 18),
                  ),
              ],
            ),
            maxLines: 1,
            style: valueStyle,
          ),
          SizedBox(height: large ? AppSpacing.s4 : 0),
          Text(caption, style: captionStyle),
        ],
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
