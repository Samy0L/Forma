import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Stilurile butoanelor doar cu iconiță din design.
enum AppIconButtonVariant {
  /// Fundal `surface`, contur `lineStrong` (Înapoi, Generează alt plan; Ghidat pe închis).
  outlined,

  /// Fundal `ink` cu iconiță `volt` (Comunitate „Trimite”); pe închis `volt` cu `ink`.
  filled,

  /// Fundal `track`, fără contur (Înlocuire „Închide”).
  soft,

  /// Transparent cu contur `line` (calendar: luna anterioară / următoare).
  ghostOutlined,

  /// Transparent, fără contur (Comparator „Setări reminder”).
  ghost,

  /// Peste cameră: rgba(14,15,17,0.7) cu contur #2E3035 (Scanare).
  glass,

  /// Tava de jos a camerei: #1E1F23 cu contur #33353B (Scanare „Alege din galerie”).
  tile,
}

enum AppIconButtonShape { rounded, circle }

/// Buton doar cu iconiță. [semanticLabel] e obligatoriu (CLAUDE.md).
///
/// Apăsat: variantele deschise (`outlined`, `ghostOutlined`, `ghost`) trec la fundalul
/// `pressedFill`; cele pline (`filled`, `soft`, `glass`) la opacitate 85%.
/// Sub 44 px, zona de atingere rămâne 44×44 și ocupă loc în layout.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = AppIconButtonVariant.outlined,
    this.shape = AppIconButtonShape.rounded,
    this.size = AppSizes.control,
    this.iconSize = 18,
    this.iconStrokeWidth,
    this.touchZoneAlignment = Alignment.center,
  });

  final AppIconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final AppIconButtonShape shape;

  /// 44 implicit; 32/36/40 pentru butoanele mici (zona de atingere rămâne 44).
  final double size;
  final double iconSize;
  final double? iconStrokeWidth;

  /// Unde crește zona de atingere de 48 (vezi [MinTouchTarget.zoneAlignment]).
  final Alignment touchZoneAlignment;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color bg, Color? border, Color fg) = switch (variant) {
      AppIconButtonVariant.outlined => (p.surface, p.lineStrong, p.text),
      AppIconButtonVariant.filled =>
        p.isDark
            ? (AppColors.volt, null, AppColors.ink)
            : (AppColors.ink, null, AppColors.volt),
      AppIconButtonVariant.soft => (p.track, null, p.text),
      AppIconButtonVariant.ghostOutlined => (AppColors.transparent, p.line, p.text),
      AppIconButtonVariant.ghost => (AppColors.transparent, null, p.text),
      AppIconButtonVariant.glass => (AppColors.darkGlass, AppColors.darkLineMid, AppColors.onDark),
      AppIconButtonVariant.tile => (AppColors.scanTile, AppColors.darkLineStrong, AppColors.onDark),
    };
    final radius = shape == AppIconButtonShape.circle
        ? AppRadii.pill
        : (size >= AppSizes.control ? AppRadii.control : AppRadii.innerLarge);

    final highlight = switch (variant) {
      AppIconButtonVariant.outlined ||
      AppIconButtonVariant.ghostOutlined ||
      AppIconButtonVariant.ghost => true,
      AppIconButtonVariant.filled ||
      AppIconButtonVariant.soft ||
      AppIconButtonVariant.glass ||
      AppIconButtonVariant.tile => false,
    };

    return Pressable.builder(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      touchZoneAlignment: touchZoneAlignment,
      feedback: highlight ? PressFeedback.none : PressFeedback.fade,
      builder: (context, pressed) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: highlight && pressed ? p.pressedFill : bg,
          borderRadius: AppRadii.circular(radius),
          border: border == null ? null : Border.all(color: border),
        ),
        child: AppIcon(icon, size: iconSize, color: fg, strokeWidth: iconStrokeWidth),
      ),
    );
  }
}

/// Butonul „Înapoi” din onboarding: 44×44, alb, contur `lineStrong`, chevron.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.semanticLabel});

  /// Implicit: `Navigator.maybePop`.
  final VoidCallback? onPressed;

  /// Implicit: „Înapoi”.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: AppIcons.chevronLeft,
      semanticLabel: semanticLabel ?? AppLocalizations.of(context).actionBack,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}
