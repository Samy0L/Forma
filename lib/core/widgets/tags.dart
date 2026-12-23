import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';

/// Mărimile tag-urilor din design (înălțime, padding, rază, text).
enum AppTagSize {
  /// 18 · rază 5 · 11/700 — „MENTOR”.
  xs(18, 6, AppRadii.badge, 11, 700),

  /// 20 · rază 5 · 11/700 — „CEA MAI APROPIATĂ”.
  sm(20, 7, AppRadii.badge, 11, 700),

  /// 22 · rază 6 · 12/600 — „FORȚĂ” (card plan).
  md(22, 8, AppRadii.tag, 12, 600),

  /// 24 · rază 6 · 12/700 — „+5 kg” (recorduri), index în player.
  lg(24, 8, AppRadii.tag, 12, 700),

  /// 26 · rază 6 · 12/700 — „Gantere reglabile · 2–24 kg” (Bun venit).
  xl(26, 10, AppRadii.tag, 12, 700),

  /// 28 · rază 7 · 13/700 — aparatul detectat peste cameră (Scanare).
  detection(28, 10, AppRadii.tagLarge, 13, 700);

  const AppTagSize(this.height, this.padding, this.radius, this.fontSize, this.weight);

  final double height;
  final double padding;
  final double radius;
  final double fontSize;
  final double weight;
}

enum AppTagVariant {
  /// `volt` cu text `ink`.
  volt,

  /// Contur 1 px în culoarea textului („MENTOR”).
  outlined,

  /// Pe scena playerului: #1C1D21 cu contur #2E3035, 11/700, ls 0.06em.
  stage,

  /// Fundal `ink`, text `bg`, 11/700, ls 0.04em („ÎN VERIFICARE” din CerereTrimisa).
  ink,
}

/// Etichetă mică, neinteractivă (rază 5–6).
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    this.variant = AppTagVariant.volt,
    this.size = AppTagSize.lg,
    this.detail,
  });

  final String label;
  final AppTagVariant variant;
  final AppTagSize size;

  /// Text adăugat cu greutate 500 (ex. „· 2–24 kg”).
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color? bg, Color? border, Color fg) = switch (variant) {
      AppTagVariant.volt => (AppColors.volt, null, AppColors.ink),
      AppTagVariant.outlined => (null, p.text, p.text),
      AppTagVariant.stage => (AppColors.darkSurface, AppColors.darkLineMid, AppColors.onDark),
      AppTagVariant.ink => (AppColors.ink, null, AppColors.onDark),
    };
    final style = switch (variant) {
      AppTagVariant.stage => AppTypography.inter(size: 11, weight: 700, letterSpacingEm: 0.06),
      AppTagVariant.ink => AppTypography.inter(size: 11, weight: 700, letterSpacingEm: 0.04),
      _ => AppTypography.inter(size: size.fontSize, weight: size.weight),
    };
    return Container(
      height: size.height,
      padding: EdgeInsets.symmetric(horizontal: size.padding),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.circular(size.radius),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: style.withColor(fg)),
          if (detail != null) ...[
            const SizedBox(width: AppSpacing.s6),
            Text(detail!, style: style.withWeight(500).withColor(fg)),
          ],
        ],
      ),
    );
  }
}

/// Mărimile pastilelor neselectabile.
enum AppPillSize {
  /// 24 · padding 9 · 12/600 — „Opțional”.
  xs(24, 9, 12, 12),

  /// 30 · padding 10 · 12/600, iconiță 13 — „Privat”.
  sm(30, 10, 12, 13),

  /// 32 · padding 12 · 13/600, iconiță 14 — „RO · EN”, „Cum se face”.
  md(32, 12, 13, 14),

  /// 34 · padding 12 · 13/600, iconiță 16 — „4 săpt. la rând”.
  lg(34, 12, 13, 16);

  const AppPillSize(this.height, this.padding, this.fontSize, this.iconSize);

  final double height;
  final double padding;
  final double fontSize;
  final double iconSize;
}

enum AppPillVariant {
  /// Fundal `ink`, text `bg`, iconiță `volt` („4 săpt. la rând”, „Privat”).
  filled,

  /// Contur 1 px în culoarea textului („Opțional”).
  outlined,

  /// Contur subtil: #D8D4CB pe deschis („RO · EN”), #33353B pe închis („Cum se face”).
  outlinedSoft,
}

/// Pastilă (rază 999) cu text și iconiță opțională. Neinteractivă; pentru acțiuni,
/// învelește-o în `Pressable` (o face [AppChip] pentru opțiuni selectabile).
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.variant = AppPillVariant.outlinedSoft,
    this.size = AppPillSize.md,
  });

  final String label;
  final AppIconData? icon;
  final AppPillVariant variant;
  final AppPillSize size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color? bg, Color? border, Color fg, Color iconColor) = switch (variant) {
      AppPillVariant.filled =>
        p.isDark
            ? (p.surface, null, p.text, AppColors.volt)
            : (AppColors.ink, null, AppColors.onDark, AppColors.volt),
      AppPillVariant.outlined => (null, p.text, p.text, p.text),
      AppPillVariant.outlinedSoft =>
        (null, p.isDark ? p.chipLine : AppColors.progressTrack, p.text, p.text),
    };
    return Container(
      height: size.height,
      padding: EdgeInsets.symmetric(horizontal: size.padding),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.circular(AppRadii.pill),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: size.iconSize, color: iconColor),
            const SizedBox(width: AppSpacing.s6),
          ],
          Text(
            label,
            style: AppTypography.inter(size: size.fontSize, weight: 600).withColor(fg),
          ),
        ],
      ),
    );
  }
}
