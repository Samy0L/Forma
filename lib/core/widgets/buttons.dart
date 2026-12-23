import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Înălțimile butonului primar din design.
enum PrimaryButtonSize {
  /// 56, text 16 — standard (DESIGN.md §1).
  regular(56, 16),

  /// 54, text 16 — CTA din cardul „Azi”.
  compact(54, 16),

  /// 58, text 17 — „Am terminat seria” (Ghidat).
  large(58, 17),

  /// 54, text 15 — „Începe seria” (Exercițiu), lângă „Înlocuiește”.
  paired(54, 15);

  const PrimaryButtonSize(this.height, this.fontSize);

  final double height;
  final double fontSize;
}

/// Butonul principal.
///
/// - Pe fundal deschis: `ink`, text `bg` (600), iconiță `volt`.
/// - Pe fundal închis (`AppPaletteScope.dark`): `volt`, text `ink` (700), iconiță `ink`.
///
/// Implicit textul e la stânga și săgeata la dreapta (Main, Chestionar…). [PrimaryButton.centered]
/// pune textul în centru, cu iconiță opțională în stânga (Comparator, cardul „Azi”, Ghidat).
///
/// Apăsat: opacitate 85% și scalare 0.98 timp de 100 ms. [haptic] adaugă o vibrație ușoară
/// („Am terminat seria”).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = AppIcons.arrowRight,
    this.iconStrokeWidth,
    this.size = PrimaryButtonSize.regular,
    this.haptic = false,
  }) : centered = false,
       compactLabel = null;

  const PrimaryButton.centered({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconStrokeWidth,
    this.size = PrimaryButtonSize.regular,
    this.haptic = false,
    this.compactLabel,
  }) : centered = true;

  final String label;
  final VoidCallback? onPressed;

  /// În dreapta (implicit) sau în stânga ([PrimaryButton.centered]).
  final AppIconData? icon;
  final double? iconStrokeWidth;
  final PrimaryButtonSize size;
  final bool centered;

  /// Vibrație ușoară la atingere.
  final bool haptic;

  /// Textul folosit când [label] nu încape pe un rând (ex. „Înlocuiește” în loc de
  /// „Înlocuiește cu împins la scripete, din picioare”). Implicit: [label] cu „…”.
  final String? compactLabel;

  @override
  Widget build(BuildContext context) {
    final dark = context.palette.isDark;
    final bg = dark ? AppColors.volt : AppColors.ink;
    final fg = dark ? AppColors.ink : AppColors.bg;
    final iconColor = dark ? AppColors.ink : AppColors.volt;
    final style = AppTypography.inter(size: size.fontSize, weight: dark ? 700 : 600).withColor(fg);
    Text textOf(String value) => Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    final compact = compactLabel;
    final Widget text = compact == null
        ? textOf(label)
        : LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: label, style: style),
                maxLines: 1,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final fits = !painter.didExceedMaxLines;
              painter.dispose();
              return Semantics(label: label, excludeSemantics: true, child: textOf(fits ? label : compact));
            },
          );
    final iconWidget = icon == null
        ? null
        : AppIcon(
            icon!,
            size: icon!.filled ? 18 : 20,
            color: iconColor,
            strokeWidth: iconStrokeWidth,
          );

    return Pressable(
      onTap: onPressed,
      feedback: PressFeedback.fadeScale,
      haptic: haptic,
      child: Container(
        height: size.height,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadii.circular(AppRadii.button)),
        child: centered
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (iconWidget != null) ...[iconWidget, const SizedBox(width: AppSpacing.s10)],
                  Flexible(child: text),
                ],
              )
            : Row(
                children: [
                  Expanded(child: text),
                  ?iconWidget,
                ],
              ),
      ),
    );
  }
}

/// Variantele butonului secundar.
enum SecondaryButtonVariant {
  /// Contur 1.5 px în culoarea textului, 54 înălțime, rază 14 (Exercițiu „Înlocuiește”).
  strong,

  /// Contur 1 px, 46 înălțime, rază 12 (Echipament „Încă o poză”, Ghidat „Sari peste”).
  subtle,
}

/// Buton secundar cu contur, transparent. Apăsat: fundal `palette.pressedFill`.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = SecondaryButtonVariant.strong,
    this.height,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final SecondaryButtonVariant variant;

  /// Acțiune ireversibilă (Profil „Șterge contul”): text [AppColors.danger]. Doar pe fundal deschis.
  final bool destructive;

  /// Implicit 54 ([SecondaryButtonVariant.strong]) sau 46 ([SecondaryButtonVariant.subtle]).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final strong = variant == SecondaryButtonVariant.strong;
    // Ghidat (închis) folosește #33353B pentru conturul butoanelor secundare.
    final borderColor = strong ? p.text : (p.isDark ? p.chipLine : p.lineStrong);
    return Pressable.builder(
      onTap: onPressed,
      builder: (context, pressed) => Container(
        height: height ?? (strong ? 54 : 46),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : null,
          borderRadius: AppRadii.circular(strong ? AppRadii.button : AppRadii.control),
          border: Border.all(color: borderColor, width: strong ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              AppIcon(icon!, size: 18, color: p.text),
              const SizedBox(width: AppSpacing.s8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.inter(
                  size: strong ? 15 : 14,
                  weight: 600,
                ).withColor(destructive ? AppColors.danger : p.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Buton mic într-un rând (Echipament „Confirmă”): 34 înălțime, padding 12, rază 9,
/// fundal `surface`, contur 1.5 px în culoarea textului, 13/700. Apăsat: fundal `pressedFill`.
/// Zona de atingere are 44 de înălțime (cu 5 px invizibili deasupra și dedesubt).
class CompactButton extends StatelessWidget {
  const CompactButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onPressed,
      builder: (context, pressed) => Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.inner),
          border: Border.all(color: p.text, width: 1.5),
        ),
        child: Text(label, style: AppTypography.inter(size: 13, weight: 700).withColor(p.text)),
      ),
    );
  }
}

/// Link fără fundal („Am deja cont”, „Sari peste, poate mai târziu”, „Vezi exercițiile”).
/// Apăsat: opacitate 85%.
class GhostLink extends StatelessWidget {
  const GhostLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Acțiune ireversibilă (ex. „Șterge pozele”): text [AppColors.danger]. Doar pe fundal deschis.
  final bool destructive;

  /// Text 14 (cardul „Azi”); altfel 15. Ambele au 44 de înălțime: în design varianta
  /// compactă are 40, dar zona de atingere nu coboară sub 44.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      child: SizedBox(
        height: AppSizes.minTouchTarget,
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              size: compact ? 14 : 15,
              weight: 600,
            ).withColor(destructive ? AppColors.danger : context.palette.text),
          ),
        ),
      ),
    );
  }
}

/// Acțiune text cu iconiță în stânga (Chestionar „+ Accidentări sau dureri? Adaugă”):
/// iconiță 16 la 8 px, text 14/600. Vizual are 22 de înălțime, zona de atingere 44.
/// Apăsat: opacitate 85%.
class InlineAction extends StatelessWidget {
  const InlineAction({super.key, required this.label, required this.onPressed, this.icon = AppIcons.plus});

  final String label;
  final VoidCallback? onPressed;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Pressable(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(icon, size: 16, color: p.text, strokeWidth: 2),
              const SizedBox(width: AppSpacing.s8),
              Flexible(child: Text(label, style: AppTypography.label.withColor(p.text))),
            ],
          ),
        ),
      ),
    );
  }
}
